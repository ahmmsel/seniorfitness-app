import 'dart:async';

import 'package:app/blocs/tracking/tracking_state.dart';
import 'package:app/data/models/tracking_session.dart';
import 'package:app/data/services/tracking_service.dart';

export 'package:app/data/models/tracking_session.dart' show SessionType;
import 'package:app/data/services/route_tracking_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pedometer/pedometer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stop_watch_timer/stop_watch_timer.dart';

class LocationServiceDisabledException implements Exception {
  final String message;
  LocationServiceDisabledException(this.message);

  @override
  String toString() => message;
}

class TrackingCubit extends Cubit<TrackingState> {
  TrackingCubit()
    : _stopWatchTimer = StopWatchTimer(mode: StopWatchMode.countUp),
      super(
        TrackingState(
          stopWatchTimer: StopWatchTimer(mode: StopWatchMode.countUp),
        ),
      ) {
    final initialTimer = state.stopWatchTimer;
    emit(state.copyWith(stopWatchTimer: _stopWatchTimer));
    initialTimer.dispose();
  }

  final TrackingService _service = TrackingService();
  final RouteTrackingService _routeService = RouteTrackingService();
  final StopWatchTimer _stopWatchTimer;

  Position? _lastPosition;
  int? _initialStepCount;
  int _manualSteps = 0;
  bool _isPedometerActive = false;
  int _stepsAtLastDistanceUpdate = 0;
  double _strideLengthMeters = 0.78;

  // Accuracy-weighted distance tracking
  static const double _minAccuracyThreshold =
      25.0; // Reject readings above 25m accuracy
  static const double _highAccuracyThreshold = 10.0; // High accuracy readings

  /// Get default stride length based on session type
  double _getDefaultStrideLength(SessionType type) {
    return type == SessionType.running ? 1.1 : 0.72;
  }

  StreamSubscription<StepCount>? _stepCountStream;
  StreamSubscription<Position>? _positionStream;
  StreamSubscription<int>? _timerSubscription;
  Timer? _liveSyncTimer;
  bool _isLiveSyncInFlight = false;
  double _lastSyncedDistance = 0;
  int _lastSyncedSteps = 0;
  int _lastSyncedElapsed = 0;
  DateTime? _lastCacheAt;

  static const Duration _progressSyncInterval = Duration(seconds: 15);
  static const Duration _localCacheInterval = Duration(seconds: 5);
  static const String _prefsSessionId = 'active_session_id';
  static const String _prefsDistance = 'active_distance';
  static const String _prefsSteps = 'active_steps';
  static const String _prefsElapsed = 'active_elapsed';
  static const String _prefsStride = 'active_stride';
  static const String _prefsLatitude = 'active_latitude';
  static const String _prefsLongitude = 'active_longitude';
  static const String _prefsPositionAt = 'active_position_at';

  /// Start tracking session.
  /// [type] specifies whether this is a walking or running session
  Future<void> startTracking({SessionType type = SessionType.walking}) async {
    emit(state.copyWith(isStarting: true, errorMessage: null));
    try {
      await _requestPermissions();

      // Initialize tracking state BEFORE API call so timer starts immediately
      _strideLengthMeters = _getDefaultStrideLength(type);
      _resetLocalTrackingState();
      _stopWatchTimer.onResetTimer();
      _initializeTimer();
      _stopWatchTimer.onStartTimer();
      _startStepCounter();
      _startLocationTracking();
      _startLiveSyncTimer();

      // Start route tracking
      await _routeService.startRouteTracking();

      // API call happens after timer starts - session creation is async
      final session = await _service.startSession(type: type);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefsSessionId, session.id);

      emit(
        state.copyWith(
          currentSession: session,
          isTracking: true,
          isStarting: false,
          steps: 0,
          distance: 0,
          elapsedSeconds: 0,
          errorMessage: null,
          stopWatchTimer: _stopWatchTimer,
          lastLatitude: null,
          lastLongitude: null,
          lastPositionAt: null,
          instantSpeedKmh: 0,
          routePoints: [],
        ),
      );

      await _cacheProgressLocally(force: true);
      await _pushLiveProgress(force: true);
    } on LocationServiceDisabledException catch (error) {
      emit(state.copyWith(isStarting: false, errorMessage: error.message));
      rethrow;
    } catch (error) {
      emit(state.copyWith(isStarting: false, errorMessage: error.toString()));
      rethrow;
    }
  }

  /// Stop the active session and flush progress.
  Future<TrackingSession> stopTracking() async {
    if (state.currentSession == null) {
      throw Exception('No active session');
    }

    try {
      _stopWatchTimer.onStopTimer();
      _stopLiveSyncTimer();
      await _stepCountStream?.cancel();
      await _positionStream?.cancel();
      await _timerSubscription?.cancel();
      await _pushLiveProgress(force: true);

      // Stop route tracking and get the collected route
      await _routeService.stopRouteTracking();
      final route = _routeService.getRoute();

      final finishedSession = await _service.finishSession(
        sessionId: state.currentSession!.id,
        distance: state.distance,
        timeSeconds: state.elapsedSeconds,
        steps: state.steps,
        bpm: state.heartRate,
        pace: state.pace,
        calories: state.calories,
        route: route, // Send route data to backend
      );

      final prefs = await SharedPreferences.getInstance();
      await _clearCachedProgress(prefs);

      emit(
        state.copyWith(
          currentSession: finishedSession,
          isTracking: false,
          errorMessage: null,
        ),
      );

      return finishedSession;
    } catch (error) {
      emit(state.copyWith(errorMessage: error.toString()));
      rethrow;
    } finally {
      _resetLocalTrackingState();
    }
  }

  /// Resume an active session after an app restart.
  Future<void> resumeTrackingIfActive() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionId = prefs.getInt(_prefsSessionId);
    if (sessionId == null) return;

    try {
      final session = await _service.fetchSession(sessionId);
      final cachedDistance = prefs.getDouble(_prefsDistance);
      final cachedSteps = prefs.getInt(_prefsSteps);
      final cachedElapsed = prefs.getInt(_prefsElapsed);
      final cachedStride = prefs.getDouble(_prefsStride);
      final cachedLat = prefs.getDouble(_prefsLatitude);
      final cachedLng = prefs.getDouble(_prefsLongitude);
      final cachedPositionAt = prefs.getString(_prefsPositionAt);

      final distance = cachedDistance ?? session.distance ?? 0;
      final steps = cachedSteps ?? session.steps ?? 0;
      final elapsed = cachedElapsed ?? session.timeSeconds ?? 0;

      _manualSteps = steps;
      _stepsAtLastDistanceUpdate = steps;
      _strideLengthMeters = cachedStride ?? 0.78;
      _initialStepCount = null;
      _isPedometerActive = false;
      _lastPosition = null;
      _lastSyncedDistance = 0;
      _lastSyncedSteps = 0;
      _lastSyncedElapsed = 0;

      _stopWatchTimer.onResetTimer();
      _initializeTimer();
      if (elapsed > 0) {
        _stopWatchTimer.setPresetTime(mSec: elapsed * 1000);
      }
      _stopWatchTimer.onStartTimer();

      _startStepCounter();
      _startLocationTracking();
      _startLiveSyncTimer();

      emit(
        state.copyWith(
          currentSession: session,
          isTracking: true,
          steps: steps,
          distance: distance.toDouble(),
          elapsedSeconds: elapsed,
          stopWatchTimer: _stopWatchTimer,
          lastLatitude: cachedLat,
          lastLongitude: cachedLng,
          lastPositionAt: cachedPositionAt != null
              ? DateTime.tryParse(cachedPositionAt)
              : null,
          instantSpeedKmh: 0,
          errorMessage: null,
        ),
      );

      await _pushLiveProgress(force: true);
    } catch (error) {
      debugPrint('Unable to resume tracking: $error');
      await _clearCachedProgress(prefs);
    }
  }

  void _startStepCounter() {
    _stepCountStream = Pedometer.stepCountStream.listen(
      (StepCount event) {
        _isPedometerActive = true;

        if (_initialStepCount == null) {
          _initialStepCount = event.steps;
          if (_manualSteps > 0 && state.steps != _manualSteps) {
            emit(state.copyWith(steps: _manualSteps));
          }
          return;
        }

        final deltaSteps = event.steps - _initialStepCount!;
        final pedometerSteps = deltaSteps > 0 ? deltaSteps : 0;

        if (pedometerSteps > _manualSteps) {
          _manualSteps = pedometerSteps;
        }

        if (state.steps != _manualSteps) {
          emit(state.copyWith(steps: _manualSteps));
          unawaited(_cacheProgressLocally());
        }

        _stepsAtLastDistanceUpdate = _manualSteps;
      },
      onError: (error) {
        debugPrint('Step counter error: $error');
        _isPedometerActive = false;
        _initialStepCount = null;
      },
    );
  }

  void _startLocationTracking() {
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.best, // Use best accuracy for precise tracking
      distanceFilter: 5, // More frequent updates for better accuracy
    );

    _positionStream =
        Geolocator.getPositionStream(locationSettings: locationSettings).listen(
          (Position position) {
            // Filter out low-accuracy readings
            if (position.accuracy > _minAccuracyThreshold) {
              debugPrint(
                'Skipping low-accuracy reading: ${position.accuracy}m',
              );
              return;
            }

            if (_lastPosition != null) {
              final distanceInMeters = Geolocator.distanceBetween(
                _lastPosition!.latitude,
                _lastPosition!.longitude,
                position.latitude,
                position.longitude,
              );

              // Apply accuracy-weighted distance calculation
              // High accuracy readings contribute more to distance
              final accuracyWeight = position.accuracy < _highAccuracyThreshold
                  ? 1.0
                  : _highAccuracyThreshold / position.accuracy;
              final weightedDistance = distanceInMeters * accuracyWeight;

              if (weightedDistance > 3) {
                // Lower threshold with accuracy filtering
                final newDistance = state.distance + (distanceInMeters / 1000);
                var updatedSteps = state.steps;

                if (!_isPedometerActive || state.steps == 0) {
                  final additionalSteps =
                      (distanceInMeters / _strideLengthMeters).round();
                  if (additionalSteps > 0) {
                    _manualSteps += additionalSteps;
                    updatedSteps = _manualSteps;
                  }
                } else {
                  final deltaSteps = _manualSteps - _stepsAtLastDistanceUpdate;
                  if (deltaSteps > 0) {
                    final candidateStride = distanceInMeters / deltaSteps;
                    if (candidateStride > 0.4 && candidateStride < 1.5) {
                      _strideLengthMeters =
                          (_strideLengthMeters * 0.6) + (candidateStride * 0.4);
                    }
                  }
                  updatedSteps = _manualSteps;
                }

                final now = position.timestamp;
                final previous = _lastPosition!.timestamp;
                double instantSpeedKmh = 0;
                final seconds = now.difference(previous).inMilliseconds / 1000;
                if (seconds > 0) {
                  instantSpeedKmh = (distanceInMeters / seconds) * 3.6;
                }

                emit(
                  state.copyWith(
                    distance: newDistance,
                    steps: updatedSteps,
                    lastLatitude: position.latitude,
                    lastLongitude: position.longitude,
                    lastPositionAt: now,
                    instantSpeedKmh: instantSpeedKmh,
                  ),
                );
                _lastPosition = position;
                _stepsAtLastDistanceUpdate = updatedSteps;
                unawaited(_cacheProgressLocally());
              }
            } else {
              _lastPosition = position;
              emit(
                state.copyWith(
                  lastLatitude: position.latitude,
                  lastLongitude: position.longitude,
                  lastPositionAt: position.timestamp,
                  instantSpeedKmh: 0,
                ),
              );
              unawaited(_cacheProgressLocally());
            }
          },
          onError: (error) {
            debugPrint('Location error: $error');
          },
        );
  }

  void _initializeTimer() {
    _timerSubscription?.cancel();
    _timerSubscription = _stopWatchTimer.rawTime.listen((value) {
      if (state.isTracking) {
        emit(state.copyWith(elapsedSeconds: value ~/ 1000));
        unawaited(_cacheProgressLocally());
      }
    });
  }

  void _resetLocalTrackingState() {
    _lastPosition = null;
    _initialStepCount = null;
    _manualSteps = 0;
    _isPedometerActive = false;
    _stepsAtLastDistanceUpdate = 0;
    _lastSyncedDistance = 0;
    _lastSyncedSteps = 0;
    _lastSyncedElapsed = 0;
    _lastCacheAt = null;
    _routeService.clearRoute(); // Clear route points
  }

  void _startLiveSyncTimer() {
    _liveSyncTimer?.cancel();
    _liveSyncTimer = Timer.periodic(_progressSyncInterval, (_) {
      _pushLiveProgress();
      _updateRoutePoints(); // Update route points for map display
    });
  }

  void _stopLiveSyncTimer() {
    _liveSyncTimer?.cancel();
    _liveSyncTimer = null;
  }

  Future<void> _pushLiveProgress({bool force = false}) async {
    final session = state.currentSession;
    if (session == null || !state.isTracking) return;

    final distance = state.distance;
    final steps = state.steps;
    final elapsed = state.elapsedSeconds;
    final hasChanges =
        force ||
        distance != _lastSyncedDistance ||
        steps != _lastSyncedSteps ||
        elapsed != _lastSyncedElapsed;

    if (!hasChanges || _isLiveSyncInFlight) {
      return;
    }

    _isLiveSyncInFlight = true;
    try {
      await _service.syncProgress(
        sessionId: session.id,
        distance: distance,
        steps: steps,
        elapsedSeconds: elapsed,
        pace: state.pace,
        calories: state.calories,
        latitude: state.lastLatitude,
        longitude: state.lastLongitude,
      );
      _lastSyncedDistance = distance;
      _lastSyncedSteps = steps;
      _lastSyncedElapsed = elapsed;
      await _cacheProgressLocally();
    } catch (error) {
      debugPrint('Live sync failed: $error');
    } finally {
      _isLiveSyncInFlight = false;
    }
  }

  Future<void> _cacheProgressLocally({bool force = false}) async {
    final now = DateTime.now();
    if (!force &&
        _lastCacheAt != null &&
        now.difference(_lastCacheAt!) < _localCacheInterval) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_prefsDistance, state.distance);
    await prefs.setInt(_prefsSteps, state.steps);
    await prefs.setInt(_prefsElapsed, state.elapsedSeconds);
    await prefs.setDouble(_prefsStride, _strideLengthMeters);
    if (state.lastLatitude != null && state.lastLongitude != null) {
      await prefs.setDouble(_prefsLatitude, state.lastLatitude!);
      await prefs.setDouble(_prefsLongitude, state.lastLongitude!);
      final timestamp = (state.lastPositionAt ?? DateTime.now())
          .toIso8601String();
      await prefs.setString(_prefsPositionAt, timestamp);
    }

    _lastCacheAt = now;
  }

  Future<void> _clearCachedProgress(SharedPreferences prefs) async {
    await prefs.remove(_prefsSessionId);
    await prefs.remove(_prefsDistance);
    await prefs.remove(_prefsSteps);
    await prefs.remove(_prefsElapsed);
    await prefs.remove(_prefsStride);
    await prefs.remove(_prefsLatitude);
    await prefs.remove(_prefsLongitude);
    await prefs.remove(_prefsPositionAt);
  }

  Future<void> _requestPermissions() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw LocationServiceDisabledException(
        'خدمات الموقع معطلة. يرجى تفعيل خدمات الموقع من إعدادات الجهاز.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('تم رفض أذونات الموقع');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'تم رفض أذونات الموقع بشكل دائم. يرجى تفعيلها من إعدادات التطبيق.',
      );
    }
  }

  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  /// Update route points from route tracking service
  void _updateRoutePoints() {
    if (!state.isTracking) return;

    final currentPoints = _routeService.currentRoutePoints;
    if (currentPoints.length != state.routePoints.length) {
      emit(state.copyWith(routePoints: List.from(currentPoints)));
    }
  }

  @override
  Future<void> close() {
    _stopLiveSyncTimer();
    _stopWatchTimer.dispose();
    _stepCountStream?.cancel();
    _positionStream?.cancel();
    _timerSubscription?.cancel();
    _routeService.dispose(); // Clean up route service
    return super.close();
  }
}

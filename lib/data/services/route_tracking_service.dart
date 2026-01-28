import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:app/data/models/route_model.dart';

/// Service for collecting GPS points during a tracking session
class RouteTrackingService {
  final List<LatLng> _routePoints = [];
  StreamSubscription<Position>? _positionStream;
  Position? _lastPosition;
  DateTime? _lastPositionTime;

  // Position smoothing buffer (moving average)
  final List<Position> _positionBuffer = [];
  static const int _smoothingBufferSize = 3;

  // Tracking quality configuration
  static const double _minDistanceBetweenPoints =
      8.0; // Minimum distance (meters)
  static const double _maxSpeedMs =
      15.0; // Maximum reasonable speed (m/s) ~54 km/h
  static const double _minAccuracy =
      25.0; // Tighter accuracy threshold (meters)
  static const int _minTimeBetweenPointsMs =
      1000; // Minimum time between points (1 second)

  /// Start collecting GPS route points with high accuracy
  Future<void> startRouteTracking() async {
    _routePoints.clear();
    _positionBuffer.clear();
    _lastPosition = null;
    _lastPositionTime = null;

    // Get initial position with best accuracy
    try {
      final initialPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: 3,
        ),
      );

      if (_isValidPosition(initialPosition)) {
        _addPoint(initialPosition);
      }
    } catch (e) {
      // Silently continue - will get position from stream
    }

    // Start listening to position updates with high accuracy
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 3, // Update every 3 meters for smoother tracking
      ),
    ).listen(_processPosition);
  }

  /// Validate position quality
  bool _isValidPosition(Position position) {
    // Skip positions with poor accuracy
    if (position.accuracy > _minAccuracy) {
      return false;
    }
    return true;
  }

  /// Apply moving average smoothing to reduce GPS jitter
  Position _getSmoothedPosition(Position newPosition) {
    _positionBuffer.add(newPosition);
    if (_positionBuffer.length > _smoothingBufferSize) {
      _positionBuffer.removeAt(0);
    }

    if (_positionBuffer.length == 1) {
      return newPosition;
    }

    // Calculate weighted average (newer positions get more weight)
    double totalLat = 0;
    double totalLng = 0;
    double totalWeight = 0;

    for (int i = 0; i < _positionBuffer.length; i++) {
      // Weight increases with index (newer = higher weight)
      final weight = (i + 1).toDouble();
      totalLat += _positionBuffer[i].latitude * weight;
      totalLng += _positionBuffer[i].longitude * weight;
      totalWeight += weight;
    }

    return Position(
      latitude: totalLat / totalWeight,
      longitude: totalLng / totalWeight,
      timestamp: newPosition.timestamp,
      accuracy: newPosition.accuracy,
      altitude: newPosition.altitude,
      altitudeAccuracy: newPosition.altitudeAccuracy,
      heading: newPosition.heading,
      headingAccuracy: newPosition.headingAccuracy,
      speed: newPosition.speed,
      speedAccuracy: newPosition.speedAccuracy,
    );
  }

  /// Process incoming position and filter outliers
  void _processPosition(Position position) {
    // Skip positions with poor accuracy
    if (!_isValidPosition(position)) {
      return;
    }

    // Apply position smoothing
    final smoothedPosition = _getSmoothedPosition(position);
    final now = DateTime.now();

    // Check minimum time between points
    if (_lastPositionTime != null) {
      final timeDiffMs = now.difference(_lastPositionTime!).inMilliseconds;
      if (timeDiffMs < _minTimeBetweenPointsMs) {
        return;
      }
    }

    // Filter based on distance and speed
    if (_lastPosition != null) {
      final distance = Geolocator.distanceBetween(
        _lastPosition!.latitude,
        _lastPosition!.longitude,
        smoothedPosition.latitude,
        smoothedPosition.longitude,
      );

      // Skip if too close
      if (distance < _minDistanceBetweenPoints) {
        return;
      }

      // Calculate speed and filter outliers (GPS jumps)
      if (_lastPositionTime != null) {
        final timeDiffSeconds =
            now.difference(_lastPositionTime!).inMilliseconds / 1000.0;
        if (timeDiffSeconds > 0) {
          final speed = distance / timeDiffSeconds;

          // Skip if speed is unrealistically high (GPS jump/error)
          if (speed > _maxSpeedMs) {
            return;
          }
        }
      }
    }

    _addPoint(smoothedPosition);
    _lastPositionTime = now;
  }

  /// Add a position to the route
  void _addPoint(Position position) {
    _routePoints.add(LatLng(position.latitude, position.longitude));
    _lastPosition = position;
  }

  /// Stop collecting GPS points
  Future<void> stopRouteTracking() async {
    await _positionStream?.cancel();
    _positionStream = null;
  }

  /// Get the collected route
  RouteModel? getRoute() {
    if (_routePoints.length < 2) {
      return null; // Route needs at least 2 points to be valid
    }
    return RouteModel.fromLatLngList(_routePoints);
  }

  /// Get current route points (for live display)
  List<LatLng> get currentRoutePoints => List.unmodifiable(_routePoints);

  /// Check if route has any points
  bool get hasRoutePoints => _routePoints.isNotEmpty;

  /// Get number of route points collected
  int get routePointCount => _routePoints.length;

  /// Get last known position
  Position? get lastPosition => _lastPosition;

  /// Get current tracking accuracy
  double? get currentAccuracy => _lastPosition?.accuracy;

  /// Clear all route points
  void clearRoute() {
    _routePoints.clear();
    _positionBuffer.clear();
    _lastPosition = null;
    _lastPositionTime = null;
  }

  /// Dispose the service
  void dispose() {
    _positionStream?.cancel();
    _routePoints.clear();
    _positionBuffer.clear();
    _lastPosition = null;
    _lastPositionTime = null;
  }
}

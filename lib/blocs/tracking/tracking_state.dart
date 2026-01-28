import 'package:equatable/equatable.dart';
import 'package:app/data/models/tracking_session.dart';
import 'package:stop_watch_timer/stop_watch_timer.dart';
import 'package:latlong2/latlong.dart';

class TrackingState extends Equatable {
  final TrackingSession? currentSession;
  final bool isTracking;
  final bool isStarting;
  final int steps;
  final double distance;
  final int? heartRate;
  final int elapsedSeconds;
  final StopWatchTimer stopWatchTimer;
  final String? errorMessage;
  final double? lastLatitude;
  final double? lastLongitude;
  final DateTime? lastPositionAt;
  final double instantSpeedKmh;
  final List<LatLng> routePoints; // Live route points for map display

  const TrackingState({
    this.currentSession,
    this.isTracking = false,
    this.isStarting = false,
    this.steps = 0,
    this.distance = 0.0,
    this.heartRate,
    this.elapsedSeconds = 0,
    required this.stopWatchTimer,
    this.errorMessage,
    this.lastLatitude,
    this.lastLongitude,
    this.lastPositionAt,
    this.instantSpeedKmh = 0,
    this.routePoints = const [],
  });

  double get pace {
    if (distance == 0 || elapsedSeconds == 0) return 0.0;
    return (elapsedSeconds / 60) / distance; // minutes per km
  }

  double get speedKmh {
    if (elapsedSeconds == 0) return 0.0;
    final hours = elapsedSeconds / 3600;
    if (hours == 0) return 0.0;
    return distance / hours;
  }

  int get calories {
    final hours = elapsedSeconds / 3600;
    if (hours <= 0) return 0;

    final speed = speedKmh;
    double met;
    if (speed < 3) {
      met = 2.5; // very light walk
    } else if (speed < 5) {
      met = 3.5; // normal walking
    } else if (speed < 6.5) {
      met = 5.0; // brisk walking
    } else if (speed < 8.5) {
      met = 7.0; // light jog
    } else if (speed < 10.5) {
      met = 9.8; // running
    } else if (speed < 12.5) {
      met = 11.5; // fast run
    } else {
      met = 13.5; // intense run
    }

    const weightKg = 70; // Default average weight
    return (met * weightKg * hours).round();
  }

  TrackingState copyWith({
    TrackingSession? currentSession,
    bool? isTracking,
    bool? isStarting,
    int? steps,
    double? distance,
    int? heartRate,
    int? elapsedSeconds,
    StopWatchTimer? stopWatchTimer,
    String? errorMessage,
    double? lastLatitude,
    double? lastLongitude,
    DateTime? lastPositionAt,
    double? instantSpeedKmh,
    List<LatLng>? routePoints,
  }) {
    return TrackingState(
      currentSession: currentSession ?? this.currentSession,
      isTracking: isTracking ?? this.isTracking,
      isStarting: isStarting ?? this.isStarting,
      steps: steps ?? this.steps,
      distance: distance ?? this.distance,
      heartRate: heartRate ?? this.heartRate,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      stopWatchTimer: stopWatchTimer ?? this.stopWatchTimer,
      errorMessage: errorMessage,
      lastLatitude: lastLatitude ?? this.lastLatitude,
      lastLongitude: lastLongitude ?? this.lastLongitude,
      lastPositionAt: lastPositionAt ?? this.lastPositionAt,
      instantSpeedKmh: instantSpeedKmh ?? this.instantSpeedKmh,
      routePoints: routePoints ?? this.routePoints,
    );
  }

  @override
  List<Object?> get props => [
    currentSession,
    isTracking,
    isStarting,
    steps,
    distance,
    heartRate,
    elapsedSeconds,
    stopWatchTimer,
    errorMessage,
    lastLatitude,
    lastLongitude,
    lastPositionAt,
    instantSpeedKmh,
    routePoints,
  ];
}

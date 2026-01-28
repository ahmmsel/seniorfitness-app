import 'package:app/data/models/route_model.dart';

/// Session type enum for walking/running
enum SessionType {
  walking,
  running;

  String get displayName {
    switch (this) {
      case SessionType.walking:
        return 'مشي';
      case SessionType.running:
        return 'جري';
    }
  }

  String get apiValue {
    switch (this) {
      case SessionType.walking:
        return 'walking';
      case SessionType.running:
        return 'running';
    }
  }

  static SessionType fromString(String? value) {
    switch (value) {
      case 'running':
        return SessionType.running;
      case 'walking':
      default:
        return SessionType.walking;
    }
  }
}

class TrackingSession {
  final int id;
  final SessionType type; // walking or running
  final String status; // ongoing, finished
  final DateTime startedAt;
  final DateTime? finishedAt;
  final double? distance; // in kilometers
  final int? timeSeconds;
  final int? steps;
  final int? bpm; // heart rate
  final double? pace; // minutes per km
  final int? calories;
  final bool routeAvailable; // Indicates if route data exists
  final RouteModel? route; // Optional GPS route

  TrackingSession({
    required this.id,
    this.type = SessionType.walking,
    required this.status,
    required this.startedAt,
    this.finishedAt,
    this.distance,
    this.timeSeconds,
    this.steps,
    this.bpm,
    this.pace,
    this.calories,
    this.routeAvailable = false,
    this.route,
  });

  factory TrackingSession.fromJson(Map<String, dynamic> json) {
    return TrackingSession(
      id: json['id'] as int,
      type: SessionType.fromString(json['type'] as String?),
      status: json['status'] as String,
      startedAt: DateTime.parse(json['started_at'] as String),
      finishedAt: json['finished_at'] != null
          ? DateTime.parse(json['finished_at'] as String)
          : null,
      distance: json['distance'] != null
          ? (json['distance'] as num).toDouble()
          : null,
      timeSeconds: json['time_seconds'] as int?,
      steps: json['steps'] as int?,
      bpm: json['bpm'] as int?,
      pace: json['pace'] != null ? (json['pace'] as num).toDouble() : null,
      calories: json['calories'] as int?,
      routeAvailable: json['route_available'] as bool? ?? false,
      route: json['route'] != null
          ? RouteModel.fromJson(json['route'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.apiValue,
      'status': status,
      'started_at': startedAt.toIso8601String(),
      if (finishedAt != null) 'finished_at': finishedAt!.toIso8601String(),
      if (distance != null) 'distance': distance,
      if (timeSeconds != null) 'time_seconds': timeSeconds,
      'route_available': routeAvailable,
      if (route != null) 'route': route!.toJson(),
      if (steps != null) 'steps': steps,
      if (bpm != null) 'bpm': bpm,
      if (pace != null) 'pace': pace,
      if (calories != null) 'calories': calories,
    };
  }

  String get formattedDuration {
    if (timeSeconds == null) return '--:--:--';
    final hours = timeSeconds! ~/ 3600;
    final minutes = (timeSeconds! % 3600) ~/ 60;
    final seconds = timeSeconds! % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get formattedDistance {
    if (distance == null) return '0.0';
    return distance!.toStringAsFixed(2);
  }

  String get formattedPace {
    if (pace == null) return '--:--';
    final paceMinutes = pace!.floor();
    final paceSeconds = ((pace! - paceMinutes) * 60).round();
    return '$paceMinutes:${paceSeconds.toString().padLeft(2, '0')} min/km';
  }
}

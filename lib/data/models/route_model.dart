import 'package:latlong2/latlong.dart';

/// Represents a GPS route following GeoJSON LineString format
class RouteModel {
  final String type;
  final List<List<double>> coordinates; // [longitude, latitude]

  const RouteModel({this.type = 'LineString', required this.coordinates});

  /// Create from list of LatLng points
  factory RouteModel.fromLatLngList(List<LatLng> points) {
    return RouteModel(
      coordinates: points
          .map((point) => [point.longitude, point.latitude])
          .toList(),
    );
  }

  /// Convert to LatLng points for map display
  List<LatLng> toLatLngList() {
    return coordinates.map((coord) => LatLng(coord[1], coord[0])).toList();
  }

  factory RouteModel.fromJson(Map<String, dynamic> json) {
    return RouteModel(
      type: json['type'] as String? ?? 'LineString',
      coordinates: (json['coordinates'] as List)
          .map(
            (coord) =>
                (coord as List).map((e) => (e as num).toDouble()).toList(),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'type': type, 'coordinates': coordinates};
  }

  /// Check if route is valid
  bool get isValid => coordinates.length >= 2;

  /// Get total number of points in route
  int get pointCount => coordinates.length;

  /// Check if route is empty
  bool get isEmpty => coordinates.isEmpty;

  @override
  String toString() => 'RouteModel($type, ${coordinates.length} points)';
}

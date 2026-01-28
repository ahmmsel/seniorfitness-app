import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:app/core/constants/app_colors.dart';

/// Reusable map widget for displaying GPS routes
class RouteMapWidget extends StatefulWidget {
  final List<LatLng> routePoints;
  final LatLng? currentPosition;
  final bool showCurrentPosition;
  final bool enableInteraction;
  final double initialZoom;
  final EdgeInsets padding;
  final double? height;
  final bool showZoomControls;
  final bool showCenterButton;
  final VoidCallback? onTap;

  const RouteMapWidget({
    super.key,
    required this.routePoints,
    this.currentPosition,
    this.showCurrentPosition = true,
    this.enableInteraction = true,
    this.initialZoom = 15.0,
    this.padding = EdgeInsets.zero,
    this.height,
    this.showZoomControls = true,
    this.showCenterButton = true,
    this.onTap,
  });

  @override
  State<RouteMapWidget> createState() => _RouteMapWidgetState();
}

class _RouteMapWidgetState extends State<RouteMapWidget> {
  late MapController _mapController;
  double _currentZoom = 15.0;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _currentZoom = widget.initialZoom;
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(RouteMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Center map on current position when it updates
    if (widget.currentPosition != null &&
        widget.currentPosition != oldWidget.currentPosition) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _mapController.move(widget.currentPosition!, _currentZoom);
        }
      });
    }
  }

  LatLng _getCenter() {
    if (widget.currentPosition != null) {
      return widget.currentPosition!;
    }

    if (widget.routePoints.isEmpty) {
      return const LatLng(24.7136, 46.6753); // Default: Riyadh
    }

    // Calculate center of route
    double sumLat = 0;
    double sumLng = 0;
    for (var point in widget.routePoints) {
      sumLat += point.latitude;
      sumLng += point.longitude;
    }
    return LatLng(
      sumLat / widget.routePoints.length,
      sumLng / widget.routePoints.length,
    );
  }

  void _zoomIn() {
    setState(() {
      _currentZoom = (_currentZoom + 1).clamp(5.0, 18.0);
    });
    _mapController.move(_mapController.camera.center, _currentZoom);
  }

  void _zoomOut() {
    setState(() {
      _currentZoom = (_currentZoom - 1).clamp(5.0, 18.0);
    });
    _mapController.move(_mapController.camera.center, _currentZoom);
  }

  void _centerOnPosition() {
    final center = widget.currentPosition ?? _getCenter();
    _mapController.move(center, _currentZoom);
  }

  void _fitRoute() {
    if (widget.routePoints.length < 2) return;

    double minLat = widget.routePoints.first.latitude;
    double maxLat = widget.routePoints.first.latitude;
    double minLng = widget.routePoints.first.longitude;
    double maxLng = widget.routePoints.first.longitude;

    for (var point in widget.routePoints) {
      minLat = point.latitude < minLat ? point.latitude : minLat;
      maxLat = point.latitude > maxLat ? point.latitude : maxLat;
      minLng = point.longitude < minLng ? point.longitude : minLng;
      maxLng = point.longitude > maxLng ? point.longitude : maxLng;
    }

    final bounds = LatLngBounds(LatLng(minLat, minLng), LatLng(maxLat, maxLng));

    _mapController.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(50)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mapWidget = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _getCenter(),
              initialZoom: widget.initialZoom,
              minZoom: 5.0,
              maxZoom: 18.0,
              onTap: widget.onTap != null ? (_, __) => widget.onTap!() : null,
              interactionOptions: InteractionOptions(
                flags: widget.enableInteraction
                    ? InteractiveFlag.all
                    : InteractiveFlag.none,
              ),
            ),
            children: [
              // Tile layer (map background)
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.suniorfit.app',
              ),

              // Route polyline
              if (widget.routePoints.length >= 2)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: widget.routePoints,
                      strokeWidth: 5.0,
                      color: AppColors.primary,
                      borderStrokeWidth: 2.0,
                      borderColor: Colors.white,
                    ),
                  ],
                ),

              // Start marker
              if (widget.routePoints.isNotEmpty)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: widget.routePoints.first,
                      width: 36,
                      height: 36,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(40),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.play_arrow,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),

              // Current position marker (moving)
              if (widget.showCurrentPosition && widget.currentPosition != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: widget.currentPosition!,
                      width: 44,
                      height: 44,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue.withAlpha(50),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.blue, width: 2),
                        ),
                        child: Center(
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withAlpha(100),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

              // End marker (only if not tracking)
              if (!widget.showCurrentPosition && widget.routePoints.length >= 2)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: widget.routePoints.last,
                      width: 36,
                      height: 36,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(40),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.flag,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),

          // Map controls
          if (widget.enableInteraction && widget.showZoomControls)
            Positioned(
              right: 12,
              top: 12,
              child: Column(
                children: [
                  _buildControlButton(icon: Icons.add, onTap: _zoomIn),
                  const SizedBox(height: 8),
                  _buildControlButton(icon: Icons.remove, onTap: _zoomOut),
                  if (widget.showCenterButton) ...[
                    const SizedBox(height: 8),
                    _buildControlButton(
                      icon: Icons.my_location,
                      onTap: _centerOnPosition,
                    ),
                  ],
                  if (widget.routePoints.length >= 2) ...[
                    const SizedBox(height: 8),
                    _buildControlButton(
                      icon: Icons.fit_screen,
                      onTap: _fitRoute,
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );

    if (widget.height != null) {
      return Padding(
        padding: widget.padding,
        child: SizedBox(height: widget.height, child: mapWidget),
      );
    }

    return Padding(padding: widget.padding, child: mapWidget);
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(8),
      color: Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: Colors.grey.shade700),
        ),
      ),
    );
  }
}

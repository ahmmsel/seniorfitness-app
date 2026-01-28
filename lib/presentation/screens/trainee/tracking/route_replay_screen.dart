import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/data/models/tracking_session.dart';
import 'package:app/data/services/tracking_service.dart';
import 'package:app/presentation/widgets/route_map_widget.dart';

/// Screen for viewing a completed session with route replay
class RouteReplayScreen extends StatefulWidget {
  final TrackingSession session;

  const RouteReplayScreen({super.key, required this.session});

  @override
  State<RouteReplayScreen> createState() => _RouteReplayScreenState();
}

class _RouteReplayScreenState extends State<RouteReplayScreen> {
  final TrackingService _service = TrackingService();
  bool _isLoading = false;
  List<LatLng> _routePoints = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRoute();
  }

  Future<void> _loadRoute() async {
    // Check if route is already loaded in session
    if (widget.session.route != null) {
      setState(() {
        _routePoints = widget.session.route!.toLatLngList();
      });
      return;
    }

    // Fetch route from API if available
    if (!widget.session.routeAvailable) {
      setState(() {
        _error = 'لا يتوفر مسار لهذا النشاط';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final route = await _service.fetchSessionRoute(widget.session.id);
      if (route != null && mounted) {
        setState(() {
          _routePoints = route.toLatLngList();
          _isLoading = false;
        });
      } else if (mounted) {
        setState(() {
          _error = 'فشل تحميل المسار';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'خطأ في تحميل المسار: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;
    final mapHeight = screenHeight * (isSmallScreen ? 0.45 : 0.55);

    return Scaffold(
      appBar: AppBar(
        title: const Text('عرض المسار'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Map Section
            SizedBox(
              height: mapHeight.clamp(250.0, 450.0),
              child: _buildMapSection(),
            ),

            // Session Details
            _buildDetailsSection(isSmallScreen),
          ],
        ),
      ),
    );
  }

  Widget _buildMapSection() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: AppSpacing.medium),
            Text('جاري تحميل المسار...'),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: AppSpacing.medium),
            Text(
              _error!,
              style: TextStyle(color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.medium),
            ElevatedButton.icon(
              onPressed: _loadRoute,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }

    if (_routePoints.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: AppSpacing.medium),
            Text(
              'لا يتوفر مسار لهذا النشاط',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return RouteMapWidget(
      routePoints: _routePoints,
      showCurrentPosition: false,
      enableInteraction: true,
      showZoomControls: true,
      showCenterButton: true,
      initialZoom: 14.0,
      padding: const EdgeInsets.all(AppSpacing.medium),
    );
  }

  Widget _buildDetailsSection(bool isSmallScreen) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Session Type & Date
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: widget.session.type == SessionType.running
                          ? Colors.orange.withAlpha(30)
                          : Colors.green.withAlpha(30),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.session.type == SessionType.running
                          ? Icons.directions_run
                          : Icons.directions_walk,
                      color: widget.session.type == SessionType.running
                          ? Colors.orange
                          : Colors.green,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.session.type.displayName,
                        style: const TextStyle(
                          fontSize: AppText.h3,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (widget.session.status == 'finished')
                        Text(
                          'مكتمل',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: AppText.small,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              if (widget.session.finishedAt != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${widget.session.finishedAt!.day}/${widget.session.finishedAt!.month}/${widget.session.finishedAt!.year}',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: AppText.small,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: AppSpacing.medium),

          // Compact Stats Row
          _buildCompactStatsRow(isSmallScreen),

          if (_routePoints.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.medium),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.route, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'نقاط المسار: ${_routePoints.length}',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: AppText.small,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.medium),
        ],
      ),
    );
  }

  Widget _buildCompactStatsRow(bool isSmallScreen) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildCompactStatItem(
            icon: Icons.straighten,
            value: widget.session.formattedDistance,
            unit: 'كم',
            color: Colors.blue,
            isSmallScreen: isSmallScreen,
          ),
          _buildStatDivider(),
          _buildCompactStatItem(
            icon: Icons.timer,
            value: widget.session.formattedDuration,
            unit: '',
            color: Colors.purple,
            isSmallScreen: isSmallScreen,
          ),
          if (widget.session.steps != null) ...[
            _buildStatDivider(),
            _buildCompactStatItem(
              icon: Icons.directions_walk,
              value: _formatNumber(widget.session.steps!),
              unit: 'خطوة',
              color: Colors.green,
              isSmallScreen: isSmallScreen,
            ),
          ],
          if (widget.session.calories != null) ...[
            _buildStatDivider(),
            _buildCompactStatItem(
              icon: Icons.local_fire_department,
              value: _formatNumber(widget.session.calories!),
              unit: 'سعرة',
              color: Colors.red,
              isSmallScreen: isSmallScreen,
            ),
          ],
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k';
    }
    return number.toString();
  }

  Widget _buildStatDivider() {
    return Container(height: 40, width: 1, color: Colors.grey.withAlpha(50));
  }

  Widget _buildCompactStatItem({
    required IconData icon,
    required String value,
    required String unit,
    required Color color,
    required bool isSmallScreen,
  }) {
    return Tooltip(
      message: unit.isNotEmpty ? unit : value,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withAlpha(30),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          if (unit.isNotEmpty && !isSmallScreen)
            Text(
              unit,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stop_watch_timer/stop_watch_timer.dart';
import 'package:latlong2/latlong.dart';
import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/blocs/tracking/tracking_cubit.dart';
import 'package:app/blocs/tracking/tracking_state.dart';
import 'package:app/presentation/screens/trainee/tracking/share_session_screen.dart';
import 'package:app/presentation/screens/trainee/tracking/community_feed_screen.dart';
import 'package:app/presentation/widgets/route_map_widget.dart';

class ActiveTrackingScreen extends StatelessWidget {
  const ActiveTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تتبع النشاط'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.black,
      ),
      body: BlocBuilder<TrackingCubit, TrackingState>(
        builder: (context, state) {
          if (state.isStarting) {
            return _buildLoadingScreen(context);
          }
          if (!state.isTracking) {
            return _buildStartScreen(context);
          }
          return _buildTrackingScreen(context, state);
        },
      ),
    );
  }

  Widget _buildStartScreen(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.medium),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: AppSpacing.large),
          const Text(
            'اختر نوع النشاط',
            style: TextStyle(fontSize: AppText.h1, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.small),
          const Text(
            'سنقوم بتتبع خطواتك، المسافة، والسعرات المحروقة',
            style: TextStyle(fontSize: AppText.body, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.large * 2),

          // Activity type selection cards
          Row(
            children: [
              // Walking card
              Expanded(
                child: _buildActivityCard(
                  context,
                  type: SessionType.walking,
                  icon: Icons.directions_walk,
                  title: 'مشي',
                  subtitle: 'نشاط خفيف',
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: AppSpacing.medium),
              // Running card
              Expanded(
                child: _buildActivityCard(
                  context,
                  type: SessionType.running,
                  icon: Icons.directions_run,
                  title: 'جري',
                  subtitle: 'نشاط مكثف',
                  color: Colors.orange,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.large * 2),

          // Modern community access tile (start screen)
          _buildCommunityTile(context),
        ],
      ),
    );
  }

  Widget _buildLoadingScreen(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 3,
          ),
          const SizedBox(height: AppSpacing.large),
          const Text(
            'جارٍ تجهيز التتبع...',
            style: TextStyle(fontSize: AppText.h2, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            'يرجى الانتظار بينما يتم تفعيل خدمات الموقع',
            style: TextStyle(
              fontSize: AppText.body,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(
    BuildContext context, {
    required SessionType type,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _startTrackingSession(context, type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 40, color: color),
              ),
              const SizedBox(height: AppSpacing.medium),
              Text(
                title,
                style: const TextStyle(
                  fontSize: AppText.h2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: AppText.small,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: AppSpacing.medium),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.play_arrow, size: 20, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'ابدأ',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startTrackingSession(
    BuildContext context,
    SessionType type,
  ) async {
    final cubit = context.read<TrackingCubit>();
    try {
      await cubit.startTracking(type: type);
    } catch (e) {
      if (context.mounted) {
        final isLocationServiceError = e.toString().contains(
          'خدمات الموقع معطلة',
        );

        if (isLocationServiceError) {
          await showDialog(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('خدمات الموقع معطلة'),
              content: const Text(
                'يرجى تفعيل خدمات الموقع من إعدادات الجهاز للمتابعة.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('إلغاء'),
                ),
                TextButton(
                  onPressed: () async {
                    Navigator.pop(dialogContext);
                    await cubit.openLocationSettings();
                  },
                  child: const Text('فتح الإعدادات'),
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('خطأ: ${e.toString()}')));
        }
      }
    }
  }

  Widget _buildCommunityTile(BuildContext context) {
    return Material(
      color: Theme.of(context).cardColor,
      elevation: 2,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CommunityFeedScreen()),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.12),
                ),
                child: const Icon(Icons.people, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'المجتمع',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'انضم وشارك إنجازاتك',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrackingScreen(BuildContext context, TrackingState state) {
    final currentPosition =
        state.lastLatitude != null && state.lastLongitude != null
        ? LatLng(state.lastLatitude!, state.lastLongitude!)
        : null;

    // Get screen dimensions for responsive design
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenHeight < 700;
    final mapHeight = screenHeight * (isSmallScreen ? 0.35 : 0.4);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.medium),
      child: Column(
        children: [
          // Live Map - Interactive and larger
          if (state.routePoints.isNotEmpty || currentPosition != null)
            SizedBox(
              height: mapHeight.clamp(200.0, 400.0),
              child: RouteMapWidget(
                routePoints: state.routePoints,
                currentPosition: currentPosition,
                showCurrentPosition: true,
                enableInteraction: true,
                showZoomControls: true,
                showCenterButton: true,
                initialZoom: 16.0,
              ),
            )
          else
            // Placeholder when no location yet
            Container(
              height: mapHeight.clamp(200.0, 400.0),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_searching,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'جاري البحث عن الموقع...',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: AppSpacing.medium),

          // Session type badge + Timer in one row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Session type indicator (compact)
              if (state.currentSession != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: state.currentSession!.type == SessionType.running
                        ? Colors.orange.withValues(alpha: 0.15)
                        : Colors.green.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        state.currentSession!.type == SessionType.running
                            ? Icons.directions_run
                            : Icons.directions_walk,
                        size: 18,
                        color: state.currentSession!.type == SessionType.running
                            ? Colors.orange
                            : Colors.green,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        state.currentSession!.type.displayName,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color:
                              state.currentSession!.type == SessionType.running
                              ? Colors.orange
                              : Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: AppSpacing.small),

          // Timer (compact for small screens)
          StreamBuilder<int>(
            stream: state.stopWatchTimer.rawTime,
            builder: (context, snapshot) {
              final value = snapshot.data ?? 0;
              final displayTime = StopWatchTimer.getDisplayTime(
                value,
                hours: true,
                minute: true,
                second: true,
                milliSecond: false,
              );
              return Text(
                displayTime,
                style: TextStyle(
                  fontSize: isSmallScreen ? 36 : 48,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              );
            },
          ),

          const SizedBox(height: AppSpacing.medium),

          // Stats Row - Compact horizontal layout with icons
          _buildCompactStatsRow(context, state, screenWidth),

          const SizedBox(height: AppSpacing.large),

          // Stop Button
          ElevatedButton(
            onPressed: () => _handleStopTracking(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.12,
                vertical: isSmallScreen ? 12 : 16,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.stop, size: isSmallScreen ? 24 : 32),
                const SizedBox(width: AppSpacing.small),
                Text(
                  'إيقاف',
                  style: TextStyle(
                    fontSize: isSmallScreen ? AppText.body : AppText.h3,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.medium),
        ],
      ),
    );
  }

  Future<void> _handleStopTracking(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إيقاف التتبع'),
        content: const Text('هل تريد إيقاف تتبع النشاط؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('إيقاف'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        final session = await context.read<TrackingCubit>().stopTracking();
        if (context.mounted) {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ShareSessionScreen(session: session),
            ),
          );
          // After sharing screen is closed, pop back to previous screen
          if (context.mounted) {
            Navigator.pop(context);
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('خطأ: ${e.toString()}')));
        }
      }
    }
  }

  Widget _buildCompactStatsRow(
    BuildContext context,
    TrackingState state,
    double screenWidth,
  ) {
    final isNarrow = screenWidth < 360;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildCompactStatItem(
            icon: Icons.straighten,
            value: state.distance.toStringAsFixed(2),
            unit: 'كم',
            color: Colors.blue,
            isNarrow: isNarrow,
          ),
          _buildStatDivider(),
          _buildCompactStatItem(
            icon: Icons.directions_walk,
            value: _formatNumber(state.steps),
            unit: 'خطوة',
            color: Colors.green,
            isNarrow: isNarrow,
          ),
          _buildStatDivider(),
          _buildCompactStatItem(
            icon: Icons.speed,
            value: state.pace > 0 ? state.pace.toStringAsFixed(1) : '--',
            unit: 'د/كم',
            color: Colors.orange,
            isNarrow: isNarrow,
          ),
          _buildStatDivider(),
          _buildCompactStatItem(
            icon: Icons.local_fire_department,
            value: _formatNumber(state.calories),
            unit: 'سعرة',
            color: Colors.red,
            isNarrow: isNarrow,
          ),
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
    required bool isNarrow,
  }) {
    return Tooltip(
      message: unit,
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
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          if (!isNarrow)
            Text(
              unit,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
        ],
      ),
    );
  }
}

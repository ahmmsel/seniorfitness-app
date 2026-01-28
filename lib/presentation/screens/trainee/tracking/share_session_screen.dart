import 'package:flutter/material.dart';
import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/data/models/tracking_session.dart';
import 'package:app/data/services/tracking_service.dart';

class ShareSessionScreen extends StatefulWidget {
  final TrackingSession session;

  const ShareSessionScreen({super.key, required this.session});

  @override
  State<ShareSessionScreen> createState() => _ShareSessionScreenState();
}

class _ShareSessionScreenState extends State<ShareSessionScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  final TrackingService _service = TrackingService();
  bool _isSharing = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _shareToCommunity() async {
    setState(() => _isSharing = true);

    try {
      await _service.shareToCommunity(
        widget.session.id,
        description: _descriptionController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('تم المشاركة بنجاح!')));
        Navigator.of(context).pop(); // Go back to previous screen
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('خطأ: ${e.toString()}')));
      }
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;
    final isRunning = widget.session.type == SessionType.running;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ملخص النشاط'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(
          isSmallScreen ? AppSpacing.small : AppSpacing.medium,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Success Icon with session type
            Container(
              width: isSmallScreen ? 70 : 90,
              height: isSmallScreen ? 70 : 90,
              margin: const EdgeInsets.symmetric(horizontal: 100),
              decoration: BoxDecoration(
                color: Colors.green.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                size: isSmallScreen ? 50 : 70,
                color: Colors.green,
              ),
            ),
            SizedBox(
              height: isSmallScreen ? AppSpacing.small : AppSpacing.medium,
            ),

            // Session type badge
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isRunning
                      ? Colors.orange.withAlpha(30)
                      : Colors.green.withAlpha(30),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isRunning ? Icons.directions_run : Icons.directions_walk,
                      size: 18,
                      color: isRunning ? Colors.orange : Colors.green,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      widget.session.type.displayName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isRunning ? Colors.orange : Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: isSmallScreen ? AppSpacing.small : AppSpacing.medium,
            ),

            Text(
              'أحسنت!',
              style: TextStyle(
                fontSize: isSmallScreen ? AppText.h2 : AppText.h1,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.tiny),
            const Text(
              'لقد أكملت نشاطك بنجاح',
              style: TextStyle(fontSize: AppText.body, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            SizedBox(
              height: isSmallScreen ? AppSpacing.medium : AppSpacing.large,
            ),

            // Compact Session Stats
            _buildCompactStatsCard(isSmallScreen),
            SizedBox(
              height: isSmallScreen ? AppSpacing.medium : AppSpacing.large,
            ),

            // Share Section
            const Text(
              'شارك إنجازك',
              style: TextStyle(
                fontSize: AppText.h3,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.tiny),
            const Text(
              'أضف وصفاً (اختياري)',
              style: TextStyle(fontSize: AppText.small, color: Colors.grey),
            ),
            const SizedBox(height: AppSpacing.small),
            TextField(
              controller: _descriptionController,
              maxLines: 2,
              maxLength: 1000,
              decoration: InputDecoration(
                hintText: 'مثال: جولة صباحية رائعة!',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.medium),

            // Share Button
            ElevatedButton.icon(
              onPressed: _isSharing ? null : _shareToCommunity,
              icon: _isSharing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.share, size: 20),
              label: Text(_isSharing ? 'جاري المشاركة...' : 'شارك في المجتمع'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.black,
                padding: EdgeInsets.symmetric(
                  vertical: isSmallScreen ? 12 : 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.tiny),

            // Skip Button
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('تخطي'),
            ),
            const SizedBox(height: AppSpacing.small),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactStatsCard(bool isSmallScreen) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(
          isSmallScreen ? AppSpacing.small : AppSpacing.medium,
        ),
        child: Column(
          children: [
            // First row: Distance, Duration, Steps
            Row(
              children: [
                Expanded(
                  child: _buildCompactStatItem(
                    Icons.straighten,
                    '${widget.session.formattedDistance} كم',
                    'المسافة',
                    Colors.blue,
                  ),
                ),
                _buildVerticalDivider(),
                Expanded(
                  child: _buildCompactStatItem(
                    Icons.timer,
                    widget.session.formattedDuration,
                    'المدة',
                    Colors.purple,
                  ),
                ),
                _buildVerticalDivider(),
                Expanded(
                  child: _buildCompactStatItem(
                    Icons.directions_walk,
                    '${widget.session.steps ?? 0}',
                    'الخطوات',
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Second row: Speed, Calories
            Row(
              children: [
                Expanded(
                  child: _buildCompactStatItem(
                    Icons.speed,
                    widget.session.formattedPace,
                    'السرعة',
                    Colors.orange,
                  ),
                ),
                _buildVerticalDivider(),
                Expanded(
                  child: _buildCompactStatItem(
                    Icons.local_fire_department,
                    '${widget.session.calories ?? 0}',
                    'السعرات',
                    Colors.red,
                  ),
                ),
                // Empty space for balance
                const Expanded(child: SizedBox()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(height: 40, width: 1, color: Colors.grey.withAlpha(30));
  }

  Widget _buildCompactStatItem(
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}

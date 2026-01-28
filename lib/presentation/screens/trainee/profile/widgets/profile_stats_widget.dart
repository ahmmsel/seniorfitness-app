import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/core/constants/app_colors.dart';
import 'package:app/data/models/profile_summary.dart';
import 'package:flutter/material.dart';

class ProfileStatsWidget extends StatelessWidget {
  final ProfileSummary summary;

  const ProfileStatsWidget({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _cardItem(
          Icons.fitness_center,
          'التمارين المكتملة',
          summary.totalExercisesFinished.toString(),
        ),
        const SizedBox(width: AppSpacing.medium),
        _cardItem(
          Icons.emoji_events,
          'الشارات',
          summary.totalBadges.toString(),
        ),
      ],
    );
  }

  Widget _cardItem(IconData icon, String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.medium),
        decoration: BoxDecoration(
          color: Colors.grey.shade900,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade700),
        ),
        child: Row(
          children: [
            Icon(icon, size: 28, color: AppColors.primary),
            const SizedBox(width: AppSpacing.small),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: AppSpacing.tiny),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: AppText.medium,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

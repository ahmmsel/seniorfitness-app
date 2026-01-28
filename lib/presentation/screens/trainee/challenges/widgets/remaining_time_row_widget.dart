import 'package:app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/data/models/challenge.dart';
import 'remaining_time_widget.dart';

class RemainingTimeRowWidget extends StatelessWidget {
  final RemainingTime remaining;
  final bool? hasEnded;

  const RemainingTimeRowWidget({
    required this.remaining,
    this.hasEnded,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Check if challenge has ended
    final isEnded =
        hasEnded ??
        (remaining.days <= 0 && remaining.hours <= 0 && remaining.minutes <= 0);

    if (isEnded) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.large,
          vertical: AppSpacing.medium,
        ),
        decoration: BoxDecoration(
          color: AppColors.primary,
          border: Border.all(color: AppColors.primary, width: 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, color: Colors.black, size: 28),
            const SizedBox(width: AppSpacing.medium),
            Text(
              'انتهى التحدي',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: RemainingTimeWidget(label: 'ايام', value: remaining.days),
        ),
        const SizedBox(width: AppSpacing.medium),
        Expanded(
          child: RemainingTimeWidget(label: 'ساعات', value: remaining.hours),
        ),
        const SizedBox(width: AppSpacing.medium),
        Expanded(
          child: RemainingTimeWidget(label: 'دقائق', value: remaining.minutes),
        ),
      ],
    );
  }
}

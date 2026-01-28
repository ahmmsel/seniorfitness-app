import 'package:app/core/constants/app_colors.dart';
import 'package:app/data/models/workout_progress.dart';
import 'package:flutter/material.dart';

class ProgressCardWidget extends StatelessWidget {
  final WorkoutProgress progress;

  const ProgressCardWidget({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: Colors.grey.shade900,
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'تقدم التمرين',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  progress.status == WorkoutStatus.completed
                      ? 'مكتمل'
                      : 'قيد التنفيذ',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: progress.status == WorkoutStatus.completed
                        ? Colors.greenAccent
                        : Colors.amberAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Main progress bar
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (progress.completionPercent.clamp(0, 100)) / 100.0,
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade800,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${progress.completionPercent}%',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),

            if (progress.startedAt != null) ...[
              const SizedBox(height: 8),
              Text(
                'بدأ في: ${progress.startedAt}',
                style: theme.textTheme.bodySmall,
              ),
            ],

            const SizedBox(height: 12),

            // Per-exercise progress
            Column(
              children: progress.exercises.map((ep) {
                final double pct = ep.requiredSets > 0
                    ? (ep.loggedSets / ep.requiredSets).clamp(0.0, 1.0)
                    : 0.0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ep.name, style: theme.textTheme.bodyMedium),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: pct,
                                minHeight: 6,
                                backgroundColor: Colors.grey.shade800,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${ep.loggedSets}/${ep.requiredSets}',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 6),
                          ep.completed
                              ? Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'مكتمل',
                                    style: TextStyle(color: Colors.black),
                                  ),
                                )
                              : Text(
                                  'باقي: ${ep.remainingSets}',
                                  style: theme.textTheme.bodySmall,
                                ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

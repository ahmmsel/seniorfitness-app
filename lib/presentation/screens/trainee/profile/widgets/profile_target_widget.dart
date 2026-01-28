import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/data/models/profile_summary.dart';
import 'package:flutter/material.dart';

class ProfileTargetWidget extends StatelessWidget {
  final Target? target;

  const ProfileTargetWidget({super.key, required this.target});

  @override
  Widget build(BuildContext context) {
    if (target == null) {
      return const SizedBox.shrink();
    }

    return Card(
      color: Colors.grey.shade900,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'هدف اليوم',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.small),
            // Calories and TDEE
            Row(
              children: [
                _statItem(
                  Icons.whatshot,
                  Colors.deepOrange,
                  'سعرات',
                  '${target!.targetCalories ?? '-'}',
                ),
                const SizedBox(width: AppSpacing.small),
                if (target!.tdee != null)
                  _statItem(
                    Icons.trending_up,
                    Colors.amber,
                    'TDEE',
                    '${target!.tdee}',
                  ),
              ],
            ),
            if (target!.targetProtein != null ||
                target!.targetCarbs != null ||
                target!.targetFats != null) ...[
              const SizedBox(height: AppSpacing.small),
              // Macros row
              Row(
                children: [
                  if (target!.targetProtein != null)
                    _statItem(
                      Icons.egg,
                      Colors.red,
                      'بروتين (g)',
                      '${target!.targetProtein}',
                    ),
                  if (target!.targetCarbs != null) ...[
                    const SizedBox(width: AppSpacing.small),
                    _statItem(
                      Icons.rice_bowl,
                      Colors.orange,
                      'كاربوهيدرات (g)',
                      '${target!.targetCarbs}',
                    ),
                  ],
                  if (target!.targetFats != null) ...[
                    const SizedBox(width: AppSpacing.small),
                    _statItem(
                      Icons.opacity,
                      Colors.yellow,
                      'دهون (g)',
                      '${target!.targetFats}',
                    ),
                  ],
                ],
              ),
            ],
            if (target!.targetSteps != null ||
                target!.targetWaterLiters != null) ...[
              const SizedBox(height: AppSpacing.small),
              // Steps and water row
              Row(
                children: [
                  if (target!.targetSteps != null)
                    _statItem(
                      Icons.directions_run,
                      Colors.green,
                      'خطوات',
                      '${target!.targetSteps}',
                    ),
                  if (target!.targetWaterLiters != null) ...[
                    const SizedBox(width: AppSpacing.small),
                    _statItem(
                      Icons.water_drop,
                      Colors.blue,
                      'ماء (لتر)',
                      '${target!.targetWaterLiters}',
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statItem(IconData icon, Color color, String label, String value) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 34, color: color),
          const SizedBox(width: AppSpacing.small),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.white70)),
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
          ),
        ],
      ),
    );
  }
}

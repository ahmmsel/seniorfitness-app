import 'package:flutter/material.dart';
import 'package:app/data/models/challenge.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/presentation/screens/trainee/challenges/widgets/day_card_widget.dart';

class ProgressTabWidget extends StatelessWidget {
  final Challenge challenge;
  final List<int> completedDays;
  final DateTime startDate;
  final bool isSubmitting;
  final Function(int) onMarkCompleted;

  const ProgressTabWidget({
    super.key,
    required this.challenge,
    required this.completedDays,
    required this.startDate,
    required this.isSubmitting,
    required this.onMarkCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final currentDayIndex = today.difference(startDate).inDays;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.medium),
      child: ListView.separated(
        separatorBuilder: (_, __) => const SizedBox(height: 0),
        itemCount: challenge.durationDays,
        itemBuilder: (context, index) {
          final dayNumber = index + 1;
          final isCompleted = completedDays.contains(dayNumber);
          final isToday = index == currentDayIndex;
          final isFuture = index > currentDayIndex;

          return DayCardWidget(
            dayNumber: dayNumber,
            isCompleted: isCompleted,
            isToday: isToday,
            isFuture: isFuture,
            isSubmitting: isSubmitting,
            colorScheme: colorScheme,
            onTap: isToday && !isCompleted
                ? () => onMarkCompleted(index)
                : null,
          );
        },
      ),
    );
  }
}

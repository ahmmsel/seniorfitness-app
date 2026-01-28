import 'package:app/core/constants/app_colors.dart';
import 'package:app/data/models/exercise.dart';
import 'package:flutter/material.dart';

typedef LogCallback = Future<void> Function();

class ExerciseInfoWidget extends StatelessWidget {
  final Exercise exercise;
  final TextEditingController repsController;
  final TextEditingController weightController;
  final bool isStarted;
  final bool isLogging;
  final int remainingSets;
  final bool isCompleted;
  final LogCallback onLog;

  const ExerciseInfoWidget({
    super.key,
    required this.exercise,
    required this.repsController,
    required this.weightController,
    required this.isStarted,
    required this.isLogging,
    required this.remainingSets,
    required this.isCompleted,
    required this.onLog,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image on top
        SizedBox(
          height: 140,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              color: Colors.grey.shade800,
              child: Image.network(
                exercise.imageUrl,
                fit: BoxFit.contain,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.image_not_supported),
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Content column
        Text(
          exercise.name,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          exercise.instructions,
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade500,
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),

        // Sets & Reps badges
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'المجموعات: ${exercise.pivot.sets}',
                style: const TextStyle(color: Colors.black),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('التكرارات: ${exercise.pivot.reps}'),
            ),
          ],
        ),

        const SizedBox(height: 8),

        if (isStarted) ...[
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: repsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'تكرارات',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: weightController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'الوزن (كغ)',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              isLogging
                  ? const SizedBox(
                      width: 36,
                      height: 36,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : ElevatedButton(
                      onPressed: (!isCompleted && remainingSets > 0)
                          ? onLog
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.black,
                      ),
                      child: const Text('سجل'),
                    ),
            ],
          ),
          const SizedBox(height: 6),
        ],

        Text(
          'باقي مجموعات: $remainingSets',
          style: theme.textTheme.bodySmall?.copyWith(
            color: remainingSets > 0 ? Colors.white : Colors.grey,
          ),
        ),
      ],
    );
  }
}

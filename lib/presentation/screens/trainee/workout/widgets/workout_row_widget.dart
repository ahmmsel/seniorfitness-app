import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/data/models/trainee_plan.dart';
import 'package:app/presentation/screens/trainee/workout/workout_details_screen.dart';
import 'package:flutter/material.dart';

class WorkoutRowWidget extends StatelessWidget {
  final TraineePlanItem item;

  const WorkoutRowWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          if (item.slug != null && item.slug!.isNotEmpty) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => WorkoutDetailsScreen(workout: item.slug!),
              ),
            );
            return;
          }

          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => WorkoutDetailsScreen(workout: item.id.toString()),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image section (stacked vertically in a column)
              if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    item.imageUrl!,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.fitness_center,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                ),

              const SizedBox(height: AppSpacing.small),

              // Title and description
              Text(
                item.name,
                style: const TextStyle(
                  fontSize: AppText.h3,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (item.description != null && item.description!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.tiny),
                  child: Text(
                    item.description!,
                    style: const TextStyle(fontSize: AppText.body),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

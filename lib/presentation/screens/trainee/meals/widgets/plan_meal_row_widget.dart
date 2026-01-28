import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/data/models/trainee_plan.dart';
import 'package:app/presentation/screens/trainee/meals/widgets/meal_details_widget.dart';
import 'package:flutter/material.dart';

class PlanMealRowWidget extends StatelessWidget {
  final TraineePlanItem item;

  const PlanMealRowWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MealDetailsWidget(mealId: item.id.toString()),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.medium),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                    ? Image.network(
                        item.imageUrl!,
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.restaurant,
                          size: 48,
                          color: Colors.white,
                        ),
                      ),
              ),

              const SizedBox(width: AppSpacing.large),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: AppText.h3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.small),
                    if (item.description != null &&
                        item.description!.isNotEmpty)
                      Text(
                        item.description!,
                        style: const TextStyle(fontSize: AppText.body),
                      ),
                    const SizedBox(height: AppSpacing.small),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                MealDetailsWidget(mealId: item.id.toString()),
                          ),
                        );
                      },
                      child: const Text('عرض الوجبة'),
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
}

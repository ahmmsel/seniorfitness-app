// Removed stray markdown fence
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/data/models/trainee_plan.dart';
import 'package:app/presentation/screens/trainee/workout/workout_details_screen.dart';
import 'package:app/presentation/screens/trainee/meals/widgets/meal_details_widget.dart';

class TraineePlanCard extends StatelessWidget {
  const TraineePlanCard({super.key, required this.plan, this.onTap});

  final TraineePlan plan;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final coachName = plan.coach?.name;
    final purchasedAt = plan.purchasedAt;
    final pivot = plan.pivot;

    final purchaseLabel = purchasedAt != null
        ? DateFormat('yyyy/MM/dd – HH:mm').format(purchasedAt)
        : 'غير متوفر';

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (plan.type != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.small,
                        vertical: AppSpacing.tiny,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        plan.type!,
                        style: TextStyle(
                          fontSize: AppText.caption,
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const Spacer(),
                  Icon(Icons.schedule, color: colorScheme.primary, size: 18),
                  const SizedBox(width: AppSpacing.tiny),
                  Text(
                    purchaseLabel,
                    style: TextStyle(
                      fontSize: AppText.small,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.small),
              Text(
                plan.title.isEmpty ? 'خطة بدون عنوان' : plan.title,
                style: TextStyle(
                  fontSize: AppText.h3,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.small),
              if (plan.description != null && plan.description!.isNotEmpty)
                Text(
                  plan.description!,
                  style: TextStyle(
                    fontSize: AppText.body,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              if (coachName != null && coachName.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.medium),
                _InfoRow(icon: Icons.person, label: 'المدرب', value: coachName),
              ],
              if (pivot?.tapChargeId != null &&
                  pivot!.tapChargeId!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.small),
                _InfoRow(
                  icon: Icons.receipt_long,
                  label: 'رقم العملية',
                  value: pivot.tapChargeId!,
                ),
              ],
              if (pivot?.itemsAsMap != null &&
                  pivot!.itemsAsMap!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.small),
                _PivotItemsList(items: pivot.itemsAsMap!),
              ] else if (pivot?.itemsAsList != null &&
                  pivot!.itemsAsList!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.small),
                _PivotItemsList(
                  items: {
                    for (var i = 0; i < pivot.itemsAsList!.length; i++)
                      'عنصر ${i + 1}': pivot.itemsAsList![i],
                  },
                ),
              ],
              if (plan.workouts.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.medium),
                _ItemsSection(
                  title: 'التمارين',
                  items: plan.workouts,
                  isWorkout: true,
                ),
              ],
              if (plan.meals.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.medium),
                _ItemsSection(title: 'الوجبات', items: plan.meals),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemsSection extends StatelessWidget {
  const _ItemsSection({
    required this.title,
    required this.items,
    this.isWorkout = false,
  });

  final String title;
  final List<TraineePlanItem> items;
  final bool isWorkout;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: AppText.body,
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        Wrap(
          spacing: AppSpacing.small,
          runSpacing: AppSpacing.small,
          children: items
              .map(
                (item) => ActionChip(
                  avatar: item.imageUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(
                            item.imageUrl!,
                            width: 28,
                            height: 28,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const SizedBox.shrink(),
                          ),
                        )
                      : null,
                  label: Text(item.name),
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  onPressed: () {
                    if (isWorkout) {
                      if (item.slug != null && item.slug!.isNotEmpty) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                WorkoutDetailsScreen(workout: item.slug!),
                          ),
                        );
                        return;
                      }
                    }

                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            MealDetailsWidget(mealId: item.id.toString()),
                      ),
                    );
                  },
                ),
              )
              .toList(growable: false),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: colorScheme.primary),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: AppText.caption,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: AppText.body,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PivotItemsList extends StatelessWidget {
  const _PivotItemsList({required this.items});

  final Map<String, dynamic> items;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    String mapLabel(String key) {
      final k = key.toLowerCase();
      if (k == 'full_package' || k == 'full-package' || k.contains('full')) {
        return 'الباقة الكاملة';
      }
      if (k == 'workout' || k.contains('workout')) return 'التمرين';
      if (k == 'meal' || k.contains('meal')) return 'الوجبة';
      if (k == 'nutrition' ||
          k == 'nutrion' ||
          k.contains('nutrition') ||
          k.contains('nutr')) {
        return 'التغذية';
      }
      return key;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'تفاصيل الشراء',
          style: TextStyle(
            fontSize: AppText.body,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        ...items.entries.map((entry) {
          final value = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.tiny),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${mapLabel(entry.key)}: ',
                  style: TextStyle(
                    fontSize: AppText.caption,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Expanded(
                  child: Text(
                    value is List || value is Map
                        ? value.toString()
                        : value?.toString() ?? '',
                    style: TextStyle(
                      fontSize: AppText.caption,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

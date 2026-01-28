import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/data/models/trainee_plan.dart';
import 'package:app/data/services/trainee_plan_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:app/presentation/screens/trainee/meals/widgets/plan_meal_row_widget.dart';
import 'package:app/presentation/screens/trainee/workout/widgets/workout_row_widget.dart';

class TraineePlanDetailScreen extends StatefulWidget {
  const TraineePlanDetailScreen({
    super.key,
    required this.planId,
    this.initialPlan,
  });

  final int planId;
  final TraineePlan? initialPlan;

  @override
  State<TraineePlanDetailScreen> createState() =>
      _TraineePlanDetailScreenState();
}

class _TraineePlanDetailScreenState extends State<TraineePlanDetailScreen> {
  final TraineePlanService _service = TraineePlanService();
  TraineePlan? _plan;
  String? _error;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _plan = widget.initialPlan;
    if (_plan == null) {
      _isLoading = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPlan(silent: _plan != null);
    });
  }

  Future<void> _loadPlan({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final plan = await _service.fetchPlan(widget.planId.toString());
      if (!mounted) return;
      setState(() {
        _plan = plan;
        _isLoading = false;
      });
    } on TraineePlanApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'تعذر تحميل تفاصيل الخطة: $error';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          (_plan == null || (_plan!.title.isEmpty))
              ? 'تفاصيل الخطة'
              : _plan!.title,
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Builder(
          builder: (context) {
            if (_isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (_error != null) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.medium),
                child: _PlanErrorState(message: _error!, onRetry: _loadPlan),
              );
            }

            final plan = _plan;
            if (plan == null) {
              return Center(
                child: Text(
                  'لا توجد بيانات للخطة',
                  style: TextStyle(
                    fontSize: AppText.body,
                    color: colorScheme.onSurface,
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.medium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Optional header image
                  if (plan.imageUrl != null && plan.imageUrl!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.medium),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          plan.imageUrl!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 160,
                          errorBuilder: (_, __, ___) => Container(
                            height: 160,
                            color: colorScheme.surfaceContainerHighest,
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.image_not_supported,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  _PlanHeader(plan: plan),
                  const SizedBox(height: AppSpacing.medium),
                  if (plan.description != null &&
                      plan.description!.isNotEmpty) ...[
                    _PlanSection(
                      title: 'الوصف',
                      child: Text(
                        plan.description!,
                        style: TextStyle(
                          fontSize: AppText.body,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.small),
                  ],
                  if (plan.coach != null) ...[
                    _PlanSection(
                      title: 'المدرب',
                      child: _CoachInfo(coach: plan.coach!),
                    ),
                    const SizedBox(height: AppSpacing.small),
                  ],
                  if (plan.pivot != null) ...[
                    _PlanSection(
                      title: 'تفاصيل الشراء',
                      child: _PivotInfo(pivot: plan.pivot!),
                    ),
                    const SizedBox(height: AppSpacing.small),
                  ],
                  if (plan.workouts.isNotEmpty) ...[
                    _PlanSection(
                      title: 'التمارين',
                      child: Column(
                        children: plan.workouts
                            .map((w) => WorkoutRowWidget(item: w))
                            .toList(growable: false),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.small),
                  ],
                  if (plan.meals.isNotEmpty) ...[
                    _PlanSection(
                      title: 'الوجبات',
                      child: Column(
                        children: plan.meals
                            .map((m) => PlanMealRowWidget(item: m))
                            .toList(growable: false),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PlanHeader extends StatelessWidget {
  const _PlanHeader({required this.plan});

  final TraineePlan plan;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final purchasedAt = plan.purchasedAt;
    final purchaseLabel = purchasedAt != null
        ? DateFormat('yyyy/MM/dd – HH:mm').format(purchasedAt)
        : 'غير متوفر';

    String mapTypeLabel(String? key) {
      if (key == null) return '';
      final k = key.toLowerCase();
      if (k == 'full_package' || k == 'full-package' || k.contains('full')) {
        return 'الباقة الكاملة';
      }
      if (k == 'workout' || k.contains('workout')) {
        return 'التمارين';
      }
      if (k == 'meal' || k.contains('meal')) {
        return 'الوجبات';
      }
      if (k == 'nutrition' ||
          k == 'nutrion' ||
          k.contains('nutrition') ||
          k.contains('nutr')) {
        return 'التغذية';
      }
      return key;
    }

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                  mapTypeLabel(plan.type),
                  style: TextStyle(
                    fontSize: AppText.caption,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            if (plan.type != null) const SizedBox(height: AppSpacing.small),
            Text(
              plan.title.isEmpty ? 'خطة بدون عنوان' : plan.title,
              style: TextStyle(
                fontSize: AppText.h2,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 18,
                  color: colorScheme.primary,
                ),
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
          ],
        ),
      ),
    );
  }
}

class _PlanSection extends StatelessWidget {
  const _PlanSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.medium),
      child: Column(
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
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.medium),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _CoachInfo extends StatelessWidget {
  const _CoachInfo({required this.coach});

  final TraineePlanCoach coach;

  @override
  Widget build(BuildContext context) {
    final name = coach.name?.trim();
    final displayName = (name == null || name.isEmpty)
        ? 'مدرب غير معروف'
        : name;

    String initials() {
      if (name == null || name.isEmpty) return 'م';
      final parts = name.split(RegExp(r"\s+"));
      if (parts.length == 1) return parts.first.characters.first.toUpperCase();
      final first = parts.first.characters.first;
      final last = parts.last.characters.first;
      return (first + last).toUpperCase();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            foregroundImage:
                (coach.imageUrl != null && coach.imageUrl!.isNotEmpty)
                ? NetworkImage(coach.imageUrl!)
                : null,
            child: (coach.imageUrl == null || coach.imageUrl!.isEmpty)
                ? Text(
                    initials(),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: AppSpacing.small),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: AppText.body,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (coach.id != null) ...[
                  const SizedBox(height: AppSpacing.tiny),
                  Text(
                    'رقم المدرب: ${coach.id}',
                    style: TextStyle(
                      fontSize: AppText.caption,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PivotInfo extends StatelessWidget {
  const _PivotInfo({required this.pivot});

  final TraineePlanPivot pivot;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final purchasedAt = pivot.purchasedAt;
    final purchaseLabel = purchasedAt != null
        ? DateFormat('yyyy/MM/dd – HH:mm').format(purchasedAt)
        : 'غير متوفر';

    String mapLabel(String key) {
      final k = key.toLowerCase();
      if (k == 'full_package' || k == 'full-package' || k.contains('full')) {
        return 'الباقة الكاملة';
      }
      if (k == 'workout' || k.contains('workout')) {
        return 'التمرين';
      }
      if (k == 'meal' || k.contains('meal')) {
        return 'الوجبة';
      }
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
        _PivotRow(
          icon: Icons.shopping_bag,
          label: 'تاريخ الشراء',
          value: purchaseLabel,
        ),
        if (pivot.tapChargeId != null && pivot.tapChargeId!.isNotEmpty)
          _PivotRow(
            icon: Icons.receipt,
            label: 'رقم العملية',
            value: pivot.tapChargeId!,
          ),
        if (pivot.itemsAsMap != null && pivot.itemsAsMap!.isNotEmpty)
          ...pivot.itemsAsMap!.entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(top: AppSpacing.tiny),
              child: _PivotRow(
                icon: Icons.list_alt,
                label: mapLabel(entry.key),
                value: entry.value is List || entry.value is Map
                    ? entry.value.toString()
                    : entry.value?.toString() ?? '',
              ),
            ),
          ),
        if (pivot.itemsAsList != null && pivot.itemsAsList!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.tiny),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: pivot.itemsAsList!
                  .asMap()
                  .entries
                  .map(
                    (entry) => _PivotRow(
                      icon: Icons.list_alt,
                      label: 'عنصر ${entry.key + 1}',
                      value: entry.value?.toString() ?? '',
                    ),
                  )
                  .toList(growable: false),
            ),
          ),
        if (pivot.items == null)
          Text(
            'لا توجد بيانات إضافية للشراء.',
            style: TextStyle(
              fontSize: AppText.caption,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _PivotRow extends StatelessWidget {
  const _PivotRow({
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

class _PlanErrorState extends StatelessWidget {
  const _PlanErrorState({required this.message, this.onRetry});

  final String message;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 64, color: colorScheme.error),
            const SizedBox(height: AppSpacing.medium),
            Text(
              message,
              style: TextStyle(
                fontSize: AppText.body,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.medium),
              FilledButton(
                onPressed: onRetry,
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// `_PlanErrorBanner` removed — not referenced. Use `_PlanErrorState` instead where needed.

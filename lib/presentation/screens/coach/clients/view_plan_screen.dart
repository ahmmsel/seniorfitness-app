import 'package:flutter/material.dart';
import 'package:app/data/services/plan_service.dart';
import 'package:app/data/models/coach_plan.dart';

/// A full-screen view that fetches and displays a single [CoachPlan].
class ViewPlanScreen extends StatefulWidget {
  final String planId;
  final String? clientName;

  const ViewPlanScreen({super.key, required this.planId, this.clientName});

  @override
  State<ViewPlanScreen> createState() => _ViewPlanScreenState();
}

class _ViewPlanScreenState extends State<ViewPlanScreen> {
  final PlanService _service = PlanService();
  late Future<CoachPlan> _planFuture;

  @override
  void initState() {
    super.initState();
    _planFuture = _service.fetchPlan(widget.planId);
  }

  Future<void> _refresh() async {
    setState(() {
      _planFuture = _service.fetchPlan(widget.planId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.clientName != null ? 'خطة ${widget.clientName}' : 'عرض الخطة',
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<CoachPlan>(
        future: _planFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _ErrorView(
              message: 'خطأ في تحميل الخطة: ${snapshot.error}',
              onRetry: _refresh,
            );
          }

          final plan = snapshot.data;
          if (plan == null) {
            return const Center(child: Text('لا توجد خطة للعرض'));
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Header card
                _SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _planTypeColor(plan.type, colorScheme),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _planTypeLabel(plan.type),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (plan.createdAt != null)
                            Text(
                              _formatDate(plan.createdAt!),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        plan.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (plan.description != null &&
                          plan.description!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          plan.description!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Workouts section
                if (plan.workouts.isNotEmpty || plan.workoutIds.isNotEmpty)
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.fitness_center,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'التمارين',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${plan.workouts.isNotEmpty ? plan.workouts.length : plan.workoutIds.length}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (plan.workouts.isNotEmpty)
                          ...plan.workouts.map(
                            (w) => _ItemTile(
                              icon: Icons.directions_run,
                              title: w.name,
                              subtitle: w.description,
                            ),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: plan.workoutIds
                                .map(
                                  (id) => Chip(
                                    avatar: const Icon(
                                      Icons.fitness_center,
                                      size: 18,
                                    ),
                                    label: Text('تمرين $id'),
                                  ),
                                )
                                .toList(),
                          ),
                      ],
                    ),
                  ),

                if (plan.workouts.isNotEmpty || plan.workoutIds.isNotEmpty)
                  const SizedBox(height: 16),

                // Meals section
                if (plan.meals.isNotEmpty || plan.mealIds.isNotEmpty)
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.restaurant_menu,
                              color: colorScheme.secondary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'الوجبات',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${plan.meals.isNotEmpty ? plan.meals.length : plan.mealIds.length}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.onSecondaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (plan.meals.isNotEmpty)
                          ...plan.meals.map(
                            (m) => _ItemTile(
                              icon: Icons.lunch_dining,
                              title: m.name,
                              subtitle: m.description,
                            ),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: plan.mealIds
                                .map(
                                  (id) => Chip(
                                    avatar: const Icon(
                                      Icons.restaurant,
                                      size: 18,
                                    ),
                                    label: Text('وجبة $id'),
                                  ),
                                )
                                .toList(),
                          ),
                      ],
                    ),
                  ),

                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Color _planTypeColor(String type, ColorScheme colorScheme) {
    switch (type) {
      case 'workout':
        return colorScheme.primary;
      case 'nutrition':
        return colorScheme.secondary;
      case 'full_package':
        return colorScheme.tertiary;
      default:
        return colorScheme.outline;
    }
  }

  String _planTypeLabel(String type) {
    switch (type) {
      case 'workout':
        return 'تمارين';
      case 'nutrition':
        return 'تغذية';
      case 'full_package':
        return 'باقة شاملة';
      default:
        return type;
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$year/$month/$day';
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ItemTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;

  const _ItemTile({required this.icon, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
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

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}

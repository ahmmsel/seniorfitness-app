import 'package:app/core/constants/app_spacing.dart';
import 'package:app/data/models/trainee_plan.dart';
import 'package:app/data/services/trainee_plan_service.dart';
import 'package:app/presentation/screens/trainee/plans/trainee_plan_detail_screen.dart';
import 'package:app/presentation/screens/trainee/plans/widgets/trainee_plan_card.dart';
import 'package:flutter/material.dart';

class TraineePlansScreen extends StatefulWidget {
  const TraineePlansScreen({super.key});

  @override
  State<TraineePlansScreen> createState() => _TraineePlansScreenState();
}

class _TraineePlansScreenState extends State<TraineePlansScreen> {
  late Future<List<TraineePlan>> _plansFuture;
  final TraineePlanService _service = TraineePlanService();

  @override
  void initState() {
    super.initState();
    _plansFuture = _service.fetchPlans();
  }

  Future<void> _refresh() async {
    try {
      final future = _service.fetchPlans();
      setState(() {
        _plansFuture = future;
      });
      await future;
    } on TraineePlanApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('حاول مرة أخرى لاحقا')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('خطط التدريب'), centerTitle: true),
      body: FutureBuilder<List<TraineePlan>>(
        future: _plansFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final error = snapshot.error;
            final message = error is TraineePlanApiException
                ? error.message
                : 'تعذر تحميل الخطط.';
            return _ErrorState(message: message, onRetry: _refresh);
          }

          final plans = snapshot.data ?? const [];
          if (plans.isEmpty) {
            return const _EmptyState();
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.medium),
              itemCount: plans.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.medium),
              itemBuilder: (context, index) {
                final plan = plans[index];
                return TraineePlanCard(
                  plan: plan,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TraineePlanDetailScreen(
                          planId: plan.id,
                          initialPlan: plan,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.assignment_turned_in,
              size: 64,
              color: colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.medium),
            Text(
              'لا توجد خطط متاحة حالياً.',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              'عند شراء خطة من أحد المدربين ستجدها هنا.',
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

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
              style: TextStyle(fontSize: 16, color: colorScheme.onSurface),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.medium),
            FilledButton(
              onPressed: onRetry,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}

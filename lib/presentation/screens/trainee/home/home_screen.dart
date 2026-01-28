import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/data/models/trainee_plan.dart';
import 'package:app/data/services/trainee_plan_service.dart';
import 'package:app/data/services/trainee_service.dart';
import 'package:app/presentation/screens/trainee/home/widgets/target_widget.dart';
import 'package:app/presentation/screens/trainee/meals/widgets/meals_widget.dart';
import 'package:app/presentation/screens/trainee/plans/trainee_plan_detail_screen.dart';
import 'package:app/presentation/screens/trainee/plans/trainee_plans_screen.dart';
import 'package:app/presentation/screens/trainee/tracking/active_tracking_screen.dart';
import 'package:app/presentation/screens/trainee/workout/workout_details_screen.dart';
import 'package:app/presentation/screens/trainee/workout/workout_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<Map<String, dynamic>> _fetchProfile;
  late Future<List<TraineePlan>> _plansFuture;
  late Future<Map<String, dynamic>?> _latestWorkoutFuture;
  final TraineePlanService _planService = TraineePlanService();
  final TraineeService _traineeService = TraineeService();

  @override
  void initState() {
    super.initState();
    _fetchProfile = TraineeService().fetchTraineeProfile();
    _plansFuture = _planService.fetchPlans();
    _latestWorkoutFuture = _traineeService.fetchLatestWorkoutLog();
  }

  Future<void> _refreshData() async {
    setState(() {
      _fetchProfile = TraineeService().fetchTraineeProfile();
      _plansFuture = _planService.fetchPlans();
      _latestWorkoutFuture = _traineeService.fetchLatestWorkoutLog();
    });
  }

  Future<void> _reloadPlans() async {
    try {
      final future = _planService.fetchPlans();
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

  TraineePlan? _latestPlanFrom(List<TraineePlan> plans) {
    if (plans.isEmpty) return null;
    final sorted = [...plans];
    sorted.sort((a, b) {
      final right = b.purchasedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final left = a.purchasedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return right.compareTo(left);
    });
    return sorted.first;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _fetchProfile,
      builder: (context, snapshot) {
        final profile = snapshot.data;

        if (profile == null ||
            snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final screenWidth = MediaQuery.of(context).size.width;
        final horizontalPadding = screenWidth < 360
            ? AppSpacing.small
            : AppSpacing.medium;
        final maxWidth = screenWidth > 800 ? 800.0 : double.infinity;

        return RefreshIndicator(
          onRefresh: _refreshData,
          child: Center(
            child: Container(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(horizontalPadding),
                child: Column(
                  children: <Widget>[
                    TargetWidget(data: profile['target']),
                    const SizedBox(height: AppSpacing.medium),

                    // Latest workout quick access (placed before plan)
                    FutureBuilder<Map<String, dynamic>?>(
                      future: _latestWorkoutFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const SizedBox.shrink();
                        }

                        if (snapshot.hasError) {
                          return Card(
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.medium),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'خطأ في جلب آخر تمرين',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.small),
                                  const Text('حاول مرة أخرى لاحقا'),
                                  const SizedBox(height: AppSpacing.small),
                                  Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: TextButton(
                                      onPressed: () {
                                        setState(() {
                                          _latestWorkoutFuture = _traineeService
                                              .fetchLatestWorkoutLog();
                                        });
                                      },
                                      child: const Text('إعادة المحاولة'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        final workoutLog = snapshot.data;
                        if (workoutLog == null) {
                          // No recent workout — don't show any debug information in production
                          return const SizedBox.shrink();
                        }

                        final name =
                            workoutLog['workout_name'] as String? ??
                            'تمرين جارٍ';
                        final percent =
                            (workoutLog['completion_percent'] is num)
                            ? (workoutLog['completion_percent'] as num)
                                  .toDouble()
                            : 0.0;
                        final startedAt = workoutLog['started_at'] as String?;
                        final slug = workoutLog['workout_slug'] as String?;
                        final workoutId =
                            (workoutLog['workout_id'] ?? workoutLog['id'])
                                ?.toString();
                        final exercises =
                            (workoutLog['exercises'] as List<dynamic>?)
                                ?.map((e) => e['name'] as String? ?? '')
                                .where((s) => s.isNotEmpty)
                                .toList() ??
                            <String>[];

                        void openWorkout() {
                          if (slug != null && slug.isNotEmpty) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => WorkoutDetailsScreen(
                                  workout: workoutLog['workout_slug'] as String,
                                ),
                              ),
                            );
                          } else if (workoutId != null &&
                              workoutId.isNotEmpty) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    WorkoutDetailsScreen(workout: slug!),
                              ),
                            );
                          } else {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const WorkoutScreen(),
                              ),
                            );
                          }
                        }

                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: openWorkout,
                          child: Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.medium),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.fitness_center,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                      const SizedBox(width: AppSpacing.small),
                                      Expanded(
                                        child: Text(
                                          name,
                                          style: TextStyle(
                                            fontSize: AppText.h3,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      if (startedAt != null)
                                        Text(
                                          startedAt,
                                          style: TextStyle(
                                            fontSize: AppText.small,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.small),
                                  LinearProgressIndicator(
                                    value: (percent / 100).clamp(0.0, 1.0),
                                  ),
                                  const SizedBox(height: AppSpacing.small),
                                  if (exercises.isNotEmpty) ...[
                                    Text(
                                      '${exercises.length} تمرينات · ${exercises.take(3).join(' • ')}',
                                      style: TextStyle(
                                        fontSize: AppText.body,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.small),
                                  ],
                                  Row(
                                    children: [
                                      Expanded(
                                        child: FilledButton(
                                          style: FilledButton.styleFrom(
                                            backgroundColor: AppColors.primary,
                                            foregroundColor: Colors.black,
                                          ),
                                          onPressed: openWorkout,
                                          child: const Text('متابعة التمرين'),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.small),
                                      IconButton(
                                        tooltip: 'تحديث',
                                        onPressed: () {
                                          setState(() {
                                            _latestWorkoutFuture =
                                                _traineeService
                                                    .fetchLatestWorkoutLog();
                                          });
                                        },
                                        icon: const Icon(Icons.refresh),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.medium),

                    // Latest plan preview
                    FutureBuilder<List<TraineePlan>>(
                      future: _plansFuture,
                      builder: (context, plansSnapshot) {
                        if (plansSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const _LatestPlanLoading();
                        }

                        if (plansSnapshot.hasError) {
                          final error = plansSnapshot.error;
                          final message = error is TraineePlanApiException
                              ? error.message
                              : 'تعذر تحميل آخر خطة.';
                          return _LatestPlanError(
                            message: message,
                            onRetry: _reloadPlans,
                          );
                        }

                        final plans = plansSnapshot.data ?? const [];
                        final latest = _latestPlanFrom(plans);
                        if (latest == null) {
                          return const SizedBox.shrink();
                        }

                        return _LatestPlanPreview(
                          plan: latest,
                          onViewAll: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const TraineePlansScreen(),
                              ),
                            );
                          },
                          onViewDetail: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => TraineePlanDetailScreen(
                                  planId: latest.id,
                                  initialPlan: latest,
                                ),
                              ),
                            );
                          },
                          onRefresh: _reloadPlans,
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.medium),

                    // Tracking Activity Card
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const ActiveTrackingScreen(),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.large),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primary.withValues(alpha: 0.8),
                                AppColors.primary,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.directions_run,
                                  size: 32,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.medium),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'تتبع نشاطك',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'ابدأ تسجيل المشي أو الجري',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.black.withValues(
                                          alpha: 0.8,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.black,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.medium),

                    MealsWidget(queryParameters: {'per_page': 4}),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LatestPlanLoading extends StatelessWidget {
  const _LatestPlanLoading();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 120,
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _LatestPlanError extends StatelessWidget {
  const _LatestPlanError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: colorScheme.error),
                const SizedBox(width: AppSpacing.small),
                Expanded(
                  child: Text(
                    message,
                    style: TextStyle(
                      fontSize: AppText.body,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.small),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: onRetry,
                child: const Text('إعادة المحاولة'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LatestPlanPreview extends StatelessWidget {
  const _LatestPlanPreview({
    required this.plan,
    required this.onViewAll,
    required this.onViewDetail,
    required this.onRefresh,
  });

  final TraineePlan plan;
  final VoidCallback onViewAll;
  final VoidCallback onViewDetail;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final purchasedAt = plan.purchasedAt;
    final purchaseLabel = purchasedAt != null
        ? DateFormat('yyyy/MM/dd').format(purchasedAt)
        : 'غير متوفر';
    final coach = plan.coach?.name ?? 'مدرب غير معروف';

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (plan.imageUrl != null && plan.imageUrl!.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      plan.imageUrl!,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, e, st) => Container(
                        width: 56,
                        height: 56,
                        color: colorScheme.surfaceContainer,
                        child: Icon(
                          Icons.assignment,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                ] else ...[
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.assignment, color: colorScheme.onSurface),
                  ),
                  const SizedBox(width: AppSpacing.small),
                ],

                Expanded(
                  child: Text(
                    plan.title.isEmpty ? 'خطة بدون عنوان' : plan.title,
                    style: TextStyle(
                      fontSize: AppText.h3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              plan.description?.isNotEmpty == true
                  ? plan.description!
                  : 'ابدأ خطتك التدريبية مع $coach.',
              style: TextStyle(
                fontSize: AppText.body,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            Row(
              children: [
                Icon(Icons.person, size: 18, color: colorScheme.primary),
                const SizedBox(width: AppSpacing.tiny),
                Text(coach, style: TextStyle(fontSize: AppText.small)),
                const Spacer(),
                Icon(
                  Icons.calendar_month,
                  size: 18,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.tiny),
                Text(purchaseLabel, style: TextStyle(fontSize: AppText.small)),
              ],
            ),
            const SizedBox(height: AppSpacing.medium),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: onViewDetail,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.black,
                    ),
                    child: const Text('عرض تفاصيل الخطة'),
                  ),
                ),
                const SizedBox(width: AppSpacing.small),
                IconButton(
                  tooltip: 'تحديث',
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

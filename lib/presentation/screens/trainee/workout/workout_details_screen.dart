import 'package:app/blocs/workout/workout_cubit.dart';
import 'package:app/blocs/workout/workout_state.dart';
import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/presentation/screens/trainee/workout/widgets/exercise_info_widget.dart';
import 'package:app/presentation/screens/trainee/workout/widgets/progress_card_widget.dart';
import 'package:app/presentation/screens/trainee/workout/widgets/completed_workout_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WorkoutDetailsScreen extends StatelessWidget {
  final String workout;

  const WorkoutDetailsScreen({super.key, required this.workout});

  Future<void> _handleStartPressed(
    BuildContext context,
    WorkoutCubit cubit,
    String slug,
  ) async {
    await cubit.startWorkout(slug);
  }

  Future<void> _handleLogPressed(
    BuildContext context,
    WorkoutCubit cubit,
    String slug,
    int exerciseId,
    int reps,
    double weight,
  ) async {
    await cubit.logExercise(slug, exerciseId, reps: reps, weight: weight);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider(
      create: (context) => WorkoutCubit()..fetchWorkout(workout),
      child: Scaffold(
        appBar: AppBar(title: const Text('تفاصيل التمرين')),
        body: BlocConsumer<WorkoutCubit, WorkoutState>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.black,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          state.errorMessage!,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  duration: const Duration(seconds: 4),
                  action: SnackBarAction(
                    label: 'حسناً',
                    onPressed: () {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    },
                  ),
                ),
              );
              context.read<WorkoutCubit>().clearError();
            }
          },
          builder: (context, state) {
            if (state.isLoading && state.workout == null) {
              return const Center(child: CircularProgressIndicator());
            }

            final workout = state.workout;
            final progress = state.progress;
            final isStarted = workout?.isStarted ?? false;
            final completedResponse = state.completedResponse;

            if (workout == null) {
              return const Center(child: Text('لم يتم العثور على التمرين'));
            }

            final Widget activeContent = LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = constraints.maxWidth;
                final isSmallScreen = screenWidth < 360;
                final maxWidth = screenWidth > 800 ? 800.0 : double.infinity;
                final imageHeight = isSmallScreen ? 180.0 : 220.0;
                final horizontalPadding = isSmallScreen
                    ? AppSpacing.small
                    : AppSpacing.medium;

                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(horizontalPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              workout.imageUrl,
                              height: imageHeight,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    height: imageHeight,
                                    width: double.infinity,
                                    color: Colors.grey.shade900,
                                    child: const Icon(
                                      Icons.broken_image,
                                      size: 50,
                                    ),
                                  ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          Text(
                            workout.name,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            workout.description,
                            style: theme.textTheme.bodyMedium,
                          ),

                          const SizedBox(height: 20),

                          if (!isStarted) ...[
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: state.isStarting
                                    ? null
                                    : () => _handleStartPressed(
                                        context,
                                        context.read<WorkoutCubit>(),
                                        workout.slug,
                                      ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.black,
                                  padding: EdgeInsets.symmetric(
                                    vertical: isSmallScreen ? 12 : 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: state.isStarting
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                Colors.black,
                                              ),
                                        ),
                                      )
                                    : const Text(
                                        "ابدأ التمرين",
                                        style: TextStyle(fontSize: 18),
                                      ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),

                          if (isStarted && progress != null) ...[
                            ProgressCardWidget(progress: progress),
                            const SizedBox(height: 14),
                          ],

                          Text(
                            "التمارين",
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 14),

                          ListView.builder(
                            itemCount: workout.exercises.length,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              final ex = workout.exercises[index];
                              final epProgress = progress?.exerciseById(ex.id);
                              final isCompleted =
                                  epProgress?.completed ?? false;
                              final remainingSets =
                                  epProgress?.remainingSets ?? ex.pivot.sets;

                              return _ExerciseCard(
                                key: ValueKey(ex.id),
                                exercise: ex,
                                workoutSlug: workout.slug,
                                isStarted: isStarted,
                                isLogging: state.loggingIds.contains(ex.id),
                                remainingSets: remainingSets,
                                isCompleted: isCompleted,
                                onLog: _handleLogPressed,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );

            if (completedResponse != null) {
              return DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: TabBar(
                        labelColor: AppColors.primary,
                        unselectedLabelColor: Colors.white,
                        tabs: const [
                          Tab(text: 'التمرين'),
                          Tab(text: 'المكتمل'),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          activeContent,
                          CompletedWorkoutWidget(
                            completedResponse: completedResponse,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            return activeContent;
          },
        ),
      ),
    );
  }
}

// Stateful widget for managing TextEditingControllers per exercise
class _ExerciseCard extends StatefulWidget {
  final dynamic exercise;
  final String workoutSlug;
  final bool isStarted;
  final bool isLogging;
  final int remainingSets;
  final bool isCompleted;
  final Future<void> Function(
    BuildContext,
    WorkoutCubit,
    String,
    int,
    int,
    double,
  )
  onLog;

  const _ExerciseCard({
    super.key,
    required this.exercise,
    required this.workoutSlug,
    required this.isStarted,
    required this.isLogging,
    required this.remainingSets,
    required this.isCompleted,
    required this.onLog,
  });

  @override
  State<_ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends State<_ExerciseCard> {
  late final TextEditingController _repsController;
  late final TextEditingController _weightController;

  @override
  void initState() {
    super.initState();
    _repsController = TextEditingController(
      text: widget.exercise.pivot.reps.toString(),
    );
    _weightController = TextEditingController(text: '0');
  }

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade700),
      ),
      child: ExerciseInfoWidget(
        exercise: widget.exercise,
        repsController: _repsController,
        weightController: _weightController,
        isStarted: widget.isStarted,
        isLogging: widget.isLogging,
        remainingSets: widget.remainingSets,
        isCompleted: widget.isCompleted,
        onLog: () async {
          final reps = int.tryParse(_repsController.text) ?? 0;
          final weight = double.tryParse(_weightController.text) ?? 0.0;
          await widget.onLog(
            context,
            context.read<WorkoutCubit>(),
            widget.workoutSlug,
            widget.exercise.id,
            reps,
            weight,
          );
        },
      ),
    );
  }
}

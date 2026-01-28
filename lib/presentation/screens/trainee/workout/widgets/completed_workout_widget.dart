import 'package:app/data/models/workout.dart';
import 'package:flutter/material.dart';

/// Widget that displays a completed-workout view with a modernized UI.
/// This widget assumes a parent widget provides the Scaffold and AppBar.
class CompletedWorkoutWidget extends StatelessWidget {
  final Workout? workout;
  final Map<String, dynamic>? completedResponse;

  const CompletedWorkoutWidget({
    super.key,
    this.workout,
    this.completedResponse,
  }) : assert(
         workout != null || completedResponse != null,
         'Either workout or completedResponse must be provided',
       );

  @override
  Widget build(BuildContext context) {
    // Determine if we are showing a list of completed sessions or a single workout detail
    final isSessionList = completedResponse != null;

    // Removed Scaffold and AppBar
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The title is kept here as a section header, but styled as a regular text element
          // since the AppBar title was removed.
          Text(
            isSessionList ? 'سجل التمارين المكتملة' : 'التمرين المكتمل',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              // Increased font size for section header
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 16),
          isSessionList
              ? _buildSessionListView(context, completedResponse!)
              : _buildSingleWorkoutDetail(context, workout!),
        ],
      ),
    );
  }

  /// Builds the view for a list of completed sessions.
  Widget _buildSessionListView(
    BuildContext context,
    Map<String, dynamic> response,
  ) {
    final theme = Theme.of(context);
    final List<dynamic> sessions =
        (response['workouts'] as List<dynamic>?) ?? [];

    if (sessions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 50.0),
          child: Column(
            children: [
              const Icon(
                Icons.fitness_center_rounded,
                size: 48,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              Text(
                'لا توجد تمرينات مكتملة',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.grey,
                  fontSize: 18, // Increased font size
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...sessions.map(
          (s) => _buildSessionCard(context, s as Map<String, dynamic>),
        ),
      ],
    );
  }

  /// Builds the view for a single, detailed completed workout.
  Widget _buildSingleWorkoutDetail(BuildContext context, Workout w) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Workout Name: Already large, keeping it as is.
        Text(
          w.name,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary, // Use accent color
          ),
        ),
        const SizedBox(height: 4),
        Text(
          w.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 16,
          ), // Increased font size
        ),
        const Divider(height: 32),

        Text(
          'تفاصيل التمارين',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 20, // Increased font size
          ),
        ),
        const SizedBox(height: 12),

        ...w.exercises.map((ex) {
          final sets = ex.pivot.sets;
          final reps = ex.pivot.reps;
          return Card(
            elevation: 2, // Modern card elevation
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade800, width: 0.5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // Exercise Image
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        ex.imageUrl,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.image_not_supported, size: 30),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Exercise Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ex.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 17, // Increased font size
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'المجموعات: $sets | التكرارات: $reps',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey[400],
                            fontSize: 14, // Increased font size
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Status Badge (kept same size for badge appearance)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade700,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'مكتمل',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  /// Builds a modern card for a single completed session in the list view.
  Widget _buildSessionCard(BuildContext context, Map<String, dynamic> s) {
    final theme = Theme.of(context);
    final String name = s['workout_name']?.toString() ?? 'تمرين';
    final String status = s['status']?.toString() ?? '';
    final String startedAtRaw = s['started_at']?.toString() ?? '';
    final String completedAtRaw = s['completed_at']?.toString() ?? '';
    final int setsLogged = (s['exercise_sets_logged'] is int)
        ? s['exercise_sets_logged'] as int
        : int.tryParse('${s['exercise_sets_logged']}') ?? 0;

    DateTime? startedAt;
    DateTime? completedAt;
    try {
      // Robust parsing for common date/time formats
      startedAt =
          DateTime.tryParse(startedAtRaw.replaceFirst(' ', 'T')) ??
          DateTime.tryParse(startedAtRaw);
      completedAt =
          DateTime.tryParse(completedAtRaw.replaceFirst(' ', 'T')) ??
          DateTime.tryParse(completedAtRaw);
    } catch (_) {
      // Parsing failed
    }

    String fmt(DateTime? dt) {
      if (dt == null) return '-';
      return '${dt.year}/${_two(dt.month)}/${_two(dt.day)} - ${_two(dt.hour)}:${_two(dt.minute)}'; // Modern date format
    }

    return Card(
      elevation: 4, // Slightly higher elevation for list items
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15), // More rounded corners
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            // Subtle gradient for a modern feel
            colors: [theme.cardColor, theme.cardColor.withAlpha(242)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Workout Name & Status Badge Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 22, // Increased font size for name
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade600,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'مكتمل',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),

              // Details Grid
              _buildDetailRow(
                context,
                'الحالة',
                status,
                color: Colors.greenAccent,
                icon: Icons.check_circle_outline,
                valueFontSize: 16, // Pass larger font size
              ),
              _buildDetailRow(
                context,
                'بدء',
                fmt(startedAt),
                icon: Icons.schedule_rounded,
                valueFontSize: 16, // Pass larger font size
              ),
              _buildDetailRow(
                context,
                'انتهى',
                fmt(completedAt),
                icon: Icons.check_circle_outline,
                valueFontSize: 16, // Pass larger font size
              ),
              _buildDetailRow(
                context,
                'مجموعات مسجلة',
                '$setsLogged',
                icon: Icons.repeat,
                valueFontSize: 16, // Pass larger font size
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Helper to build a clean detail row for session cards.
  Widget _buildDetailRow(
    BuildContext context,
    String label,
    String value, {
    IconData? icon,
    Color? color,
    double valueFontSize = 14, // New optional parameter for font size
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon ?? Icons.info_outline,
            size: 18,
            color: color ?? Colors.grey,
          ),
          const SizedBox(width: 8),
          Text(
            '$label:',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey[400],
              fontSize: 16, // Increased label font size
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: color ?? theme.textTheme.bodyMedium?.color,
                fontSize: valueFontSize, // Apply increased font size
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  String _two(int v) => v.toString().padLeft(2, '0');
}

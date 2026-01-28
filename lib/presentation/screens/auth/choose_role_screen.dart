import 'package:app/presentation/screens/coach/onboarding/coach_onboarding_screen.dart';
import 'package:app/presentation/screens/trainee/onboarding/goal_screen.dart';
import 'package:flutter/material.dart';

class ChooseRoleScreen extends StatelessWidget {
  const ChooseRoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('اختر دورك'),
        automaticallyImplyLeading: false,
        centerTitle: true,
        elevation: 0,
        // FIX: Use surface instead of deprecated background
        backgroundColor: colorScheme.surface,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Informative Header
                  Text(
                    'أهلاً بك، من فضلك حدد دورك للاستمرار:',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      // FIX: Use onSurface instead of deprecated onBackground
                      color: colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  // New Subheader for clarity and better spacing
                  Text(
                    'سيحدد هذا الخيار واجهة وتجربة استخدامك للتطبيق.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      // FIX: Use onSurface instead of deprecated onBackground
                      color: colorScheme.onSurface.withAlpha(
                        0x99,
                      ), // FIX: Replace withOpacity(0.6) with withAlpha(0x99)
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 32),

                  // Trainee Role Card
                  _RoleSelectionCard(
                    title: 'متدرب',
                    description:
                        'أبحث عن برامج تدريبية، تتبع تقدمي الشخصي، وأحقق أهدافي اللياقية.',
                    icon: Icons.fitness_center_rounded,
                    color: colorScheme.primary,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const GoalScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Trainer Role Card
                  _RoleSelectionCard(
                    title: 'مدرب',
                    description:
                        'أنشئ خطط تدريب، أتابع المتدربين، وأدير جدول أعمالي الاحترافي.',
                    icon: Icons.people_alt_rounded,
                    color: colorScheme.secondary,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CoachOnboardingScreen(),
                        ),
                      );
                    }, // FIX: Replaced print() with log()
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- Reusable Widget for Role Selection ---

class _RoleSelectionCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  // FIX: Removed 'super.key' to resolve 'unused_element_parameter' hint,
  // as it was not passed at the call site.
  const _RoleSelectionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: colorScheme.surface,
      elevation: 4,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          label: 'اختر دور $title',
          button: true,
          child: Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              // FIX: Replace withOpacity(0.3) with withAlpha(0x4D)
              border: Border.all(color: color.withAlpha(0x4D), width: 1.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    // FIX: Replace withOpacity(0.15) with withAlpha(0x26)
                    color: color.withAlpha(0x26),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 30, color: color),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.start,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 18,
                  color: colorScheme.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

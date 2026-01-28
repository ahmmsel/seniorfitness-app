import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/data/models/profile_summary.dart';
import 'package:app/data/services/trainee_service.dart';
import 'package:app/presentation/screens/auth/welcome_screen.dart';
import 'package:app/presentation/screens/trainee/profile/profile_edit_screen.dart';
import 'package:app/presentation/screens/trainee/profile/widgets/profile_header_widget.dart';
import 'package:app/presentation/screens/trainee/profile/widgets/profile_stats_widget.dart';
import 'package:app/presentation/screens/trainee/profile/widgets/profile_target_widget.dart';
import 'package:app/presentation/screens/trainee/profile/widgets/badge_widget.dart';
import 'package:app/blocs/auth/auth_bloc.dart';
import 'package:app/blocs/auth/auth_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TraineeService _traineeService = TraineeService();
  late Future<ProfileSummary> _fetchSummary;

  @override
  void initState() {
    super.initState();
    _fetchSummary = _traineeService.fetchProfileSummaryModel();
  }

  void _reloadSummary() {
    setState(() {
      _fetchSummary = _traineeService.fetchProfileSummaryModel();
    });
  }

  Future<void> _openEditor(ProfileSummary summary) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ProfileEditScreen(summary: summary)),
    );

    if (updated == true) {
      _reloadSummary();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم تحديث الملف الشخصي')));
    }
  }

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    final authBloc = context.read<AuthBloc>();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل تريد تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('لا'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('نعم'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      authBloc.add(const AuthLogoutRequested());
      if (!mounted) return;

      // Hard reset: clear navigation stack completely
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ProfileSummary>(
      future: _fetchSummary,
      builder: (context, snapshot) {
        final profileLoaded =
            snapshot.connectionState == ConnectionState.done &&
            snapshot.hasData;
        final summary = snapshot.data;

        return Scaffold(
          appBar: AppBar(
            title: const Text('الملف الشخصي'),
            centerTitle: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.black,
            actions: [
              IconButton(
                tooltip: 'تعديل الملف',
                icon: const Icon(Icons.edit, color: Colors.black),
                onPressed: profileLoaded && summary != null
                    ? () => _openEditor(summary)
                    : null,
              ),
              IconButton(
                tooltip: 'تسجيل الخروج',
                icon: const Icon(Icons.logout, color: Colors.black),
                onPressed: () => _logout(context),
              ),
            ],
          ),
          body: Builder(
            builder: (context) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: const Text('حاول مرة أخرى لاحقا'));
              }

              if (summary == null) {
                return const Center(
                  child: Text('لا توجد بيانات متاحة'),
                ); // fallback
              }

              return RefreshIndicator(
                onRefresh: () async {
                  setState(() {
                    _fetchSummary = _traineeService.fetchProfileSummaryModel();
                  });
                },
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final screenWidth = constraints.maxWidth;
                    final isSmallScreen = screenWidth < 360;
                    final maxWidth = screenWidth > 700
                        ? 700.0
                        : double.infinity;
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
                              ProfileHeaderWidget(summary: summary),
                              const SizedBox(height: AppSpacing.large),
                              ProfileStatsWidget(summary: summary),
                              const SizedBox(height: AppSpacing.large),
                              ProfileTargetWidget(target: summary.todayTarget),
                              const SizedBox(height: AppSpacing.large),
                              if (summary.badges.isNotEmpty) ...[
                                Text(
                                  'الشارات (${summary.totalBadges})',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: AppSpacing.small),
                                Wrap(
                                  spacing: AppSpacing.small,
                                  runSpacing: AppSpacing.small,
                                  children: summary.badges
                                      .map((badge) => BadgeWidget(badge: badge))
                                      .toList(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

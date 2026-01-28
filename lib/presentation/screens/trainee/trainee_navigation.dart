import 'package:app/blocs/auth/auth_bloc.dart';
import 'package:app/blocs/auth/auth_event.dart';
import 'package:app/data/models/profile_summary.dart';
import 'package:app/data/services/trainee_service.dart';
import 'package:app/presentation/screens/auth/welcome_screen.dart';
import 'package:app/presentation/screens/trainee/challenges/challenges_screen.dart';
import 'package:app/presentation/screens/trainee/discover/discover_coaches_screen.dart';
import 'package:app/presentation/screens/trainee/home/home_screen.dart';
import 'package:app/presentation/screens/trainee/meals/meals_screen.dart';
import 'package:app/presentation/screens/trainee/plans/trainee_plans_screen.dart';
import 'package:app/presentation/screens/trainee/profile/profile_screen.dart';
import 'package:app/presentation/screens/trainee/notifications/trainee_notifications_screen.dart';
import 'package:app/presentation/screens/trainee/tracking/community_feed_screen.dart';
import 'package:app/presentation/screens/trainee/workout/workout_screen.dart';
import 'package:app/presentation/screens/chat/chat_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TraineeNavigation extends StatefulWidget {
  const TraineeNavigation({super.key});

  @override
  State<TraineeNavigation> createState() => _TraineeNavigationState();
}

class _TraineeNavigationState extends State<TraineeNavigation> {
  int _currentIndex = 0;
  final TraineeService _traineeService = TraineeService();
  late final Future<ProfileSummary> _profileFuture;
  final List<Widget> _pages = const [
    HomeScreen(),
    WorkoutScreen(),
    MealsScreen(),
    ChallengesScreen(),
    TraineeNotificationsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _profileFuture = _traineeService.fetchProfileSummaryModel();
  }

  String _computeInitials(String name) {
    if (name.trim().isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Widget _buildProfileAction(BuildContext context) {
    return FutureBuilder<ProfileSummary>(
      future: _profileFuture,
      builder: (context, snapshot) {
        final summary = snapshot.data;
        final displayName = summary?.user.name ?? 'مستخدم';
        final initials = _computeInitials(displayName);
        final profileImage =
            summary?.profile.profileImage ?? summary?.user.profileImage;
        final hasImage = profileImage != null && profileImage.isNotEmpty;
        final waiting = snapshot.connectionState == ConnectionState.waiting;
        final colorScheme = Theme.of(context).colorScheme;

        Widget avatar = CircleAvatar(
          radius: 18,
          backgroundColor: colorScheme.primary,
          foregroundImage: hasImage ? NetworkImage(profileImage) : null,
          onForegroundImageError: hasImage ? (_, __) {} : null,
          child: Text(
            initials,
            style: TextStyle(
              color: colorScheme.onPrimary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        );

        if (waiting) {
          avatar = Stack(
            alignment: Alignment.center,
            children: [
              avatar,
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ],
          );
        }

        return IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          },
          icon: avatar,
          tooltip: 'الملف الشخصي',
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('سونيور فيت'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'خيارات سريعة',
            icon: const Icon(Icons.menu),
            onPressed: () => _showQuickActions(context),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChatListScreen()),
              );
            },
            icon: const Icon(Icons.message),
            tooltip: 'الرسائل',
          ),
          _buildProfileAction(context),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(
            icon: Icon(Icons.fitness_center),
            label: 'التمارين',
          ),
          NavigationDestination(icon: Icon(Icons.food_bank), label: 'الواجبات'),
          NavigationDestination(
            icon: Icon(Icons.emoji_events),
            label: 'التحديات',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications),
            label: 'الإشعارات',
          ),
        ],
      ),
      body: _pages[_currentIndex],
    );
  }

  void _showQuickActions(BuildContext context) {
    // Show a right-side modal 'side sheet' with the same quick actions.
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Quick actions',
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (sheetContext, animation, secondaryAnimation) {
        return SafeArea(
          child: Align(
            alignment: Alignment.centerRight,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.72,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(16),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(-4, 0),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header / handle
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'خيارات سريعة',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    // Actions
                    ListTile(
                      leading: const Icon(Icons.view_list),
                      title: const Text('خطط التدريب'),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const TraineePlansScreen(),
                          ),
                        );
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.search),
                      title: const Text('اكتشف المدربين'),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const DiscoverCoachesScreen(),
                          ),
                        );
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.people),
                      title: const Text('المجتمع'),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CommunityFeedScreen(),
                          ),
                        );
                      },
                    ),
                    const Spacer(),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.logout, color: Colors.red),
                      title: const Text(
                        'تسجيل الخروج',
                        style: TextStyle(color: Colors.red),
                      ),
                      onTap: () async {
                        Navigator.of(sheetContext).pop();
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
                                child: const Text(
                                  'نعم',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true && context.mounted) {
                          context.read<AuthBloc>().add(
                            const AuthLogoutRequested(),
                          );
                          if (context.mounted) {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => const WelcomeScreen(),
                              ),
                              (route) => false,
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
          child: child,
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:app/presentation/screens/trainee/tracking/active_tracking_screen.dart';
import 'package:app/presentation/screens/trainee/tracking/tracking_history_screen.dart';
import 'package:app/presentation/screens/trainee/tracking/community_feed_screen.dart';

/// Example: Add tracking feature to your existing navigation
///
/// Option 1: Add to Bottom Navigation Bar
/// Add this as a new destination in your TraineeNavigation or main navigation

class TrackingNavigationExample extends StatelessWidget {
  const TrackingNavigationExample({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('النشاط'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.directions_run), text: 'تتبع'),
              Tab(icon: Icon(Icons.history), text: 'السجل'),
              Tab(icon: Icon(Icons.people), text: 'المجتمع'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            ActiveTrackingScreen(),
            TrackingHistoryScreen(),
            CommunityFeedScreen(),
          ],
        ),
      ),
    );
  }
}

/// Option 2: Add as floating action button on home screen
class HomeScreenWithTrackingFAB extends StatelessWidget {
  const HomeScreenWithTrackingFAB({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الصفحة الرئيسية')),
      body: const Center(child: Text('محتوى الصفحة الرئيسية')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ActiveTrackingScreen(),
            ),
          );
        },
        icon: const Icon(Icons.directions_run),
        label: const Text('ابدأ النشاط'),
      ),
    );
  }
}

/// Option 3: Add as menu items in app drawer
class TrackingMenuItems extends StatelessWidget {
  const TrackingMenuItems({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.directions_run),
          title: const Text('تتبع النشاط'),
          onTap: () {
            Navigator.pop(context); // Close drawer
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ActiveTrackingScreen(),
              ),
            );
          },
        ),
        ListTile(
          leading: const Icon(Icons.history),
          title: const Text('سجل النشاط'),
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const TrackingHistoryScreen(),
              ),
            );
          },
        ),
        ListTile(
          leading: const Icon(Icons.people),
          title: const Text('مجتمع الرياضة'),
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const CommunityFeedScreen(),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Option 4: Add to existing bottom navigation (like your trainee_navigation.dart)
///
/// In your existing trainee_navigation.dart file:
///
/// 1. Import the screens:
/// ```dart
/// import 'package:app/presentation/screens/trainee/tracking/active_tracking_screen.dart';
/// import 'package:app/presentation/screens/trainee/tracking/tracking_history_screen.dart';
/// import 'package:app/presentation/screens/trainee/tracking/community_feed_screen.dart';
/// ```
///
/// 2. Add to your _pages list:
/// ```dart
/// final List<Widget> _pages = const [
///   HomeScreen(),
///   WorkoutScreen(),
///   MealsScreen(),
///   ActiveTrackingScreen(),  // NEW: Add tracking
///   ChallengesScreen(),
///   DiscoverCoachesScreen(),
/// ];
/// ```
///
/// 3. Add to your NavigationBar destinations:
/// ```dart
/// destinations: const [
///   NavigationDestination(icon: Icon(Icons.home), label: 'الصفحة الرئيسية'),
///   NavigationDestination(icon: Icon(Icons.fitness_center), label: 'التمارين'),
///   NavigationDestination(icon: Icon(Icons.food_bank), label: 'الوجبات'),
///   NavigationDestination(icon: Icon(Icons.directions_run), label: 'النشاط'),  // NEW
///   NavigationDestination(icon: Icon(Icons.emoji_events), label: 'التحديات'),
///   NavigationDestination(icon: Icon(Icons.search), label: 'اكتشف المدربين'),
/// ],
/// ```

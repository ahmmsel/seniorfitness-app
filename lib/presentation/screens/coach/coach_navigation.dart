import 'package:app/data/models/coach_profile_summary.dart';
import 'package:app/data/services/coach_service.dart';
import 'package:app/presentation/screens/coach/clients/clients_screen.dart';
import 'package:app/presentation/screens/coach/profile/coach_profile_screen.dart';
import 'package:app/presentation/screens/coach/dashboard/dashboard_screen.dart';
import 'package:app/presentation/screens/coach/notifications/coach_notifications_screen.dart';
import 'package:app/presentation/screens/chat/chat_list_screen.dart';
// purchases screen removed for coach; placeholder used in navigation pages
import 'package:flutter/material.dart';

class CoachNavigation extends StatefulWidget {
  const CoachNavigation({super.key});

  @override
  State<CoachNavigation> createState() => _CoachNavigationState();
}

class _CoachNavigationState extends State<CoachNavigation> {
  int _currentIndex = 0;
  final CoachService _coachService = CoachService();
  late final Future<CoachProfileSummary> _profileFuture;

  static final List<Widget> _pages = <Widget>[
    DashboardScreen(),
    ClientsScreen(),
    CoachNotificationsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _profileFuture = _coachService.fetchCoachProfileSummary();
  }

  String _computeInitials(String name) {
    if (name.trim().isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Widget _buildProfileAction(BuildContext context) {
    return FutureBuilder<CoachProfileSummary>(
      future: _profileFuture,
      builder: (context, snapshot) {
        final summary = snapshot.data;
        final displayName = summary?.displayName ?? 'مدرب';
        final initials = _computeInitials(displayName);
        final imageUrl = summary?.profileImage;
        final hasImage = imageUrl != null && imageUrl.isNotEmpty;
        final waiting = snapshot.connectionState == ConnectionState.waiting;
        final colorScheme = Theme.of(context).colorScheme;

        Widget avatar = CircleAvatar(
          radius: 18,
          backgroundColor: colorScheme.primary,
          foregroundImage: hasImage ? NetworkImage(imageUrl) : null,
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
              MaterialPageRoute(builder: (_) => const CoachProfileScreen()),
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
        title: const Text('سونيور فيت - مدرب'),
        centerTitle: true,
        actions: [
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
        automaticallyImplyLeading: false,
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) =>
            setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'لوحة التحكم',
          ),
          NavigationDestination(icon: Icon(Icons.group), label: 'العملاء'),
          NavigationDestination(
            icon: Icon(Icons.notifications),
            label: 'الإشعارات',
          ),
        ],
      ),
    );
  }
}

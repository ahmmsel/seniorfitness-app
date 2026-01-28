import 'package:flutter/material.dart';
import 'package:app/data/models/leaderboard.dart';
import 'package:app/data/services/challenge_service.dart';

class LeaderboardTabWidget extends StatefulWidget {
  final String challengeId;

  const LeaderboardTabWidget({super.key, required this.challengeId});

  @override
  State<LeaderboardTabWidget> createState() => _LeaderboardTabWidgetState();
}

class _LeaderboardTabWidgetState extends State<LeaderboardTabWidget> {
  final ChallengeService _challengeService = ChallengeService();

  late Future<List<Leaderboard>> _futureLeaderboard;

  @override
  void initState() {
    super.initState();
    _futureLeaderboard = _challengeService.fetchLeaderboard(widget.challengeId);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FutureBuilder<List<Leaderboard>>(
      future: _futureLeaderboard,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text("تعذر تحميل لوحة المتصدرين"));
        }

        final leaderboard = snapshot.data ?? [];

        if (leaderboard.isEmpty) {
          return const Center(child: Text("لا يوجد متصدرين حتى الآن"));
        }

        return ListView.separated(
          itemCount: leaderboard.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final user = leaderboard[index];

            return ListTile(
              leading: CircleAvatar(
                radius: 24,
                child: Icon(Icons.person, color: colorScheme.onPrimary),
              ),
              title: Text(
                user.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text("أيام مكتملة: ${user.completedDays}"),
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "الرتبة: ${index + 1}",
                  style: TextStyle(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

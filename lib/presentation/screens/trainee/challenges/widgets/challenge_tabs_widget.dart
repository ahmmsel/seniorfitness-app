import 'package:app/core/constants/app_spacing.dart';
import 'package:app/data/models/challenge.dart';
import 'package:app/data/services/challenge_service.dart';
import 'package:app/presentation/screens/trainee/challenges/widgets/challenge_info_widget.dart';
import 'package:app/presentation/screens/trainee/challenges/widgets/leaderboard_tab_widget.dart';
import 'package:app/presentation/screens/trainee/challenges/widgets/progress_tab_widget.dart';
import 'package:flutter/material.dart';

class ChallengeTabsWidget extends StatefulWidget {
  final Challenge challenge;
  final DateTime startDate;

  const ChallengeTabsWidget({
    super.key,
    required this.challenge,
    required this.startDate,
  });

  @override
  State<ChallengeTabsWidget> createState() => _ChallengeTabsWidgetState();
}

class _ChallengeTabsWidgetState extends State<ChallengeTabsWidget> {
  late List<int> completedDays;
  bool isSubmitting = false;
  final ChallengeService _challengeService = ChallengeService();

  @override
  void initState() {
    super.initState();
    completedDays = List<int>.from(widget.challenge.completedDays);
  }

  Future<void> _markDayCompleted(int dayIndex) async {
    if (isSubmitting) return;

    final dayNumber = dayIndex + 1;
    if (completedDays.contains(dayNumber)) return;

    setState(() => isSubmitting = true);

    try {
      await _challengeService.markDayCompleted(
        widget.challenge.id.toString(),
        dayNumber,
      );

      setState(() => completedDays.add(dayNumber));

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("تم إكمال اليوم $dayNumber ✔")));
      }
    } on ChallengeApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("تعذر إكمال اليوم. حاول مرة أخرى. ${e.toString()}"),
          ),
        );
      }
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'التفاصيل'),
              Tab(text: 'تقدمك'),
              Tab(text: 'المتصدرين'),
            ],
          ),
          SizedBox(
            height: 600.0,
            child: TabBarView(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.medium),
                  child: ChallengeInfoWidget(challenge: widget.challenge),
                ),
                ProgressTabWidget(
                  challenge: widget.challenge,
                  completedDays: completedDays,
                  startDate: widget.startDate,
                  isSubmitting: isSubmitting,
                  onMarkCompleted: _markDayCompleted,
                ),
                LeaderboardTabWidget(challengeId: widget.challenge.id),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

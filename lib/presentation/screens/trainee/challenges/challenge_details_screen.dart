// File: lib/presentation/screens/trainee/challenges/challenge_details_screen.dart

import 'package:flutter/material.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/data/models/challenge.dart';
import 'package:app/data/services/challenge_service.dart';

import 'widgets/challenge_info_widget.dart';
import 'widgets/challenge_tabs_widget.dart';

class ChallengeDetailsScreen extends StatefulWidget {
  final String challengeId;

  const ChallengeDetailsScreen({super.key, required this.challengeId});

  @override
  State<ChallengeDetailsScreen> createState() => _ChallengeDetailsScreenState();
}

class _ChallengeDetailsScreenState extends State<ChallengeDetailsScreen> {
  final ChallengeService _challengeService = ChallengeService();
  late Future<Challenge> _fetchChallenge;

  @override
  void initState() {
    super.initState();
    _fetchChallenge = _challengeService.fetchChallenge(widget.challengeId);
  }

  Future<void> _joinChallenge() async {
    try {
      await _challengeService.joinChallenge(widget.challengeId);

      if (!mounted) return;
      setState(() {
        _fetchChallenge = _challengeService.fetchChallenge(widget.challengeId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("تم الانضمام إلى التحدي بنجاح")),
      );
    } on ChallengeApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("حدث خطأ أثناء الانضمام")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('التحدي'), centerTitle: true),
      body: FutureBuilder<Challenge>(
        future: _fetchChallenge,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Text(
                'حدث خطأ أثناء تحميل البيانات',
                style: TextStyle(fontSize: AppText.medium),
              ),
            );
          }

          final challenge = snapshot.data!;

          // =================================
          //      SWITCH CASE IMPLEMENTATION
          // =================================
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.medium),
            child: switch (challenge.joined) {
              true => ChallengeTabsWidget(
                challenge: challenge,
                startDate: challenge.startDate,
              ),
              false => ChallengeInfoWidget(
                challenge: challenge,
                joinCallback: _joinChallenge,
              ),
              _ => const Center(child: Text("حالة غير معروفة")),
            },
          );
        },
      ),
    );
  }
}

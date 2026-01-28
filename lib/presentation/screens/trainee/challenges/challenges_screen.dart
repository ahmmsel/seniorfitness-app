import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/data/models/challenge.dart';
import 'package:app/data/services/challenge_service.dart';
import 'package:app/presentation/screens/trainee/challenges/challenge_details_screen.dart';
import 'package:flutter/material.dart';

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  late Future<List<Challenge>> _fetchChallenges;

  @override
  void initState() {
    super.initState();
    _fetchChallenges = ChallengeService().fetchChallenges();
  }

  Future<void> _refreshChallenges() async {
    setState(() {
      _fetchChallenges = ChallengeService().fetchChallenges();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Challenge>>(
      future: _fetchChallenges,
      builder: (context, snapshot) {
        /// Loading State
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        /// Error State
        if (snapshot.hasError) {
          return const Center(child: Text("حدث خطأ في جلب التحديات"));
        }

        final challenges = snapshot.data ?? [];

        /// Empty State
        if (challenges.isEmpty) {
          return const Center(child: Text("لا توجد تحديات حالياً"));
        }

        /// Challenges List
        return RefreshIndicator(
          onRefresh: _refreshChallenges,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.medium),
            child: ListView.separated(
              itemCount: challenges.length,
              separatorBuilder: (context, _) =>
                  const SizedBox(height: AppSpacing.medium),
              itemBuilder: (context, index) {
                final challenge = challenges[index];

                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.medium),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// Challenge Image (no icon)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            challenge.imageUrl,
                            width: 140,
                            height: 140,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 140,
                              height: 140,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        const SizedBox(width: AppSpacing.medium),

                        /// Challenge Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${challenge.durationDays} أيام',
                                style: TextStyle(
                                  fontSize: AppText.medium,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),

                              const SizedBox(height: AppSpacing.small),

                              Text(
                                challenge.title,
                                style: TextStyle(
                                  fontSize: AppText.h3,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: AppSpacing.small),

                              Text(
                                challenge.description,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                                style: TextStyle(
                                  fontSize: AppText.body,
                                  color: Colors.white,
                                ),
                              ),

                              const SizedBox(height: AppSpacing.medium),

                              ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ChallengeDetailsScreen(
                                        challengeId: challenge.id,
                                      ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.black,
                                ),
                                child: const Text('عرض التحدي'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/data/models/challenge.dart';
import 'remaining_time_row_widget.dart';

class ChallengeInfoWidget extends StatelessWidget {
  final Challenge challenge;
  final VoidCallback? joinCallback;

  const ChallengeInfoWidget({
    required this.challenge,
    this.joinCallback,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Check if challenge has ended
    final hasEnded =
        challenge.remaining.days == 0 &&
        challenge.remaining.hours == 0 &&
        challenge.remaining.minutes == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ----------------------------
        // Challenge Image (moved here)
        // ----------------------------
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            challenge.imageUrl,
            width: double.infinity,
            height: 180,
            fit: BoxFit.cover,
          ),
        ),

        const SizedBox(height: AppSpacing.large),

        // ----------------------------
        // Remaining Time
        // ----------------------------
        RemainingTimeRowWidget(
          remaining: challenge.remaining,
          hasEnded: challenge.hasEnded,
        ),

        const SizedBox(height: AppSpacing.medium),

        // ----------------------------
        // Title
        // ----------------------------
        Text(
          challenge.title,
          style: TextStyle(fontSize: AppText.h1, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: AppSpacing.medium),

        // ----------------------------
        // Description
        // ----------------------------
        Text(challenge.description, style: TextStyle(fontSize: AppText.medium)),

        const SizedBox(height: AppSpacing.medium),

        // ----------------------------
        // Join Button (only if NOT joined and NOT ended)
        // ----------------------------
        if (challenge.joined == false && joinCallback != null && !hasEnded)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: joinCallback,
              style: ElevatedButton.styleFrom(
                textStyle: TextStyle(fontSize: AppText.medium),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.large,
                  vertical: AppSpacing.medium,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('انضم الي التحدي'),
            ),
          ),
      ],
    );
  }
}

import 'package:app/core/constants/app_spacing.dart';
import 'package:app/data/models/profile_summary.dart';
import 'package:flutter/material.dart';

class ProfileHeaderWidget extends StatelessWidget {
  final ProfileSummary summary;

  const ProfileHeaderWidget({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = summary.user;
    final profile = summary.profile;

    // Precompute values to avoid repeated work on rebuilds.
    // Using a placeholder string for the name if null.
    final name = user.name ?? 'مستخدم';
    final email = user.email ?? '';
    final initials = _computeInitials(name);
    final heightText = profile.height != null ? '${profile.height} سم' : '- سم';
    final weightText = profile.weight != null
        ? '${profile.weight!.toStringAsFixed(1)} كغ'
        : '- كغ';
    final goalText = _mapGoal(profile.goal);
    final profileImageFromProfile = profile.profileImage;
    final profileImageFromUser = user.profileImage;
    final imageUrl =
        (profileImageFromProfile != null &&
            profileImageFromProfile.trim().isNotEmpty)
        ? profileImageFromProfile
        : profileImageFromUser;
    final avatarImage = (imageUrl != null && imageUrl.isNotEmpty)
        ? NetworkImage(imageUrl)
        : null;
    final hasAvatarImage = avatarImage != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: theme.colorScheme.primary,
          foregroundImage: avatarImage,
          onForegroundImageError: hasAvatarImage ? (_, __) {} : null,
          child: Text(
            initials,
            style: TextStyle(
              color: theme.colorScheme.onPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.medium),
        Text(
          name,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.tiny),
        Text(
          email,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.small),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ProfileBadge(text: heightText, icon: Icons.height),
            const SizedBox(width: AppSpacing.small),
            _ProfileBadge(text: weightText, icon: Icons.monitor_weight),
            const SizedBox(width: AppSpacing.small),
            _ProfileBadge(text: goalText, icon: Icons.flag),
          ],
        ),
      ],
    );
  }
}

class _ProfileBadge extends StatelessWidget {
  final String text;
  final IconData icon;

  const _ProfileBadge({required this.text, required this.icon});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        // Excellent: Uses theme surface color
        color: cs.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Excellent: Uses theme onSurface color
          Icon(icon, size: 20, color: cs.onSurface),
          const SizedBox(width: AppSpacing.tiny),
          Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

String _computeInitials(String name) {
  if (name.isEmpty) return '?';
  final parts = name.trim().split(' ');
  if (parts.length == 1) return parts[0][0].toUpperCase();
  // Handles names like "J. Doe" or "First Last"
  return (parts[0][0] + parts.last[0]).toUpperCase();
}

String _mapGoal(String? goal) {
  switch (goal) {
    // FIX: Corrected typo from 'lose_wight' to 'lose_weight'
    case 'lose_weight':
      return 'خسارة الوزن';
    case 'build_muscle':
      return 'بناء العضلات';
    case 'improve_cardio':
      return 'تحسين اللياقة القلبية';
    case 'maintain_fitness':
      return 'المحافظة على اللياقة';
    default:
      return '-';
  }
}

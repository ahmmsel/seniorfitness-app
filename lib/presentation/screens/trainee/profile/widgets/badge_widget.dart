import 'package:app/core/constants/app_spacing.dart';
import 'package:app/data/models/badge.dart';
import 'package:flutter/material.dart';

class BadgeWidget extends StatelessWidget {
  final UserBadge badge;

  const BadgeWidget({super.key, required this.badge});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage = badge.imageUrl != null && badge.imageUrl!.isNotEmpty;

    return Container(
      width: 100,
      padding: const EdgeInsets.all(AppSpacing.small),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasImage)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                badge.imageUrl!,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildDefaultBadgeIcon(theme);
                },
              ),
            )
          else
            _buildDefaultBadgeIcon(theme),
          const SizedBox(height: AppSpacing.small),
          Text(
            badge.name,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (badge.description != null && badge.description!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.tiny),
            Text(
              badge.description!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 10,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDefaultBadgeIcon(ThemeData theme) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.emoji_events,
        color: theme.colorScheme.primary,
        size: 28,
      ),
    );
  }
}

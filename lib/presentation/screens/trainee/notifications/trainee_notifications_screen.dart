import 'package:app/blocs/trainee_notification/trainee_notification_cubit.dart';
import 'package:app/blocs/trainee_notification/trainee_notification_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TraineeNotificationsScreen extends StatelessWidget {
  const TraineeNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TraineeNotificationCubit>(
      create: (context) {
        final cubit = TraineeNotificationCubit();
        cubit.loadNotifications();
        return cubit;
      },
      child: BlocBuilder<TraineeNotificationCubit, TraineeNotificationState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'تعذر جلب الإشعارات',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.errorMessage!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => context
                          .read<TraineeNotificationCubit>()
                          .loadNotifications(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
            );
          }

          final items = state.notifications;
          final colorScheme = Theme.of(context).colorScheme;
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'لا توجد إشعارات جديدة حالياً',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () =>
                context.read<TraineeNotificationCubit>().loadNotifications(),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 24),
              itemBuilder: (context, index) {
                final item = items[index];
                final unread = item.readAt == null;
                final bgColor = unread
                    ? colorScheme.primaryContainer
                    : colorScheme.surfaceContainerHighest;
                final iconColor = unread
                    ? colorScheme.primary
                    : colorScheme.outline;

                // Prefer to show plan title from payload when available,
                // otherwise fall back to notification title.
                final planTitle =
                    (item.data['plan_title'] ?? item.data['plan_name'])
                        ?.toString();

                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: bgColor.withValues(alpha: 0.2),
                  leading: CircleAvatar(
                    backgroundColor: bgColor,
                    child: Icon(
                      unread
                          ? Icons.notifications_active
                          : Icons.notifications_none,
                      color: iconColor,
                    ),
                  ),
                  title: Text(planTitle ?? item.title ?? item.type),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      if (planTitle != null) ...[
                        Text(
                          planTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                      ],
                      Text(
                        item.message ?? '',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (item.timeAgo != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          item.timeAgo!,
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: iconColor),
                        ),
                      ],
                    ],
                  ),
                  onTap: () => context
                      .read<TraineeNotificationCubit>()
                      .markAsReadLocal(item.id),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

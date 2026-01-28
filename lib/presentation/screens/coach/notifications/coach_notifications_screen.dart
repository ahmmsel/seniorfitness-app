import 'package:flutter/material.dart';
// models and service are used by the cubit; not required directly here
import 'package:app/blocs/coach_notification/coach_notification_cubit.dart';
import 'package:app/blocs/coach_notification/coach_notification_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CoachNotificationsScreen extends StatelessWidget {
  const CoachNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CoachNotificationCubit>(
      create: (context) {
        final cubit = CoachNotificationCubit();
        cubit.loadNotifications();
        return cubit;
      },
      child: BlocBuilder<CoachNotificationCubit, CoachNotificationState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = state.notifications;
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  'لا توجد إشعارات جديدة',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async =>
                context.read<CoachNotificationCubit>().loadNotifications(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 24),
              itemBuilder: (context, index) {
                final item = items[index];
                final unread = item.readAt == null;
                final leadingColor = unread
                    ? Colors.blue.shade50
                    : Colors.grey.shade100;
                final leadingIcon = unread
                    ? Icons.notifications_active
                    : Icons.notifications;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: leadingColor,
                    child: Icon(
                      leadingIcon,
                      color: unread ? Colors.blue : Colors.grey,
                    ),
                  ),
                  title: Text(
                    item.title ?? item.type,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    item.message ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(
                    item.timeAgo ?? '',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  onTap: () async {
                    // Optimistically mark as read and call the service
                    await context.read<CoachNotificationCubit>().markAsRead(
                      item.id,
                    );
                    // Optional: navigate based on payload, e.g. trainee_plan_id
                    // final targetPlan = item.data['trainee_plan_id'];
                    // if (targetPlan != null) Navigator.pushNamed(context, '/coach/plan', arguments: targetPlan.toString());
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}

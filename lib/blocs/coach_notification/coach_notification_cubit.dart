import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/blocs/coach_notification/coach_notification_state.dart';
import 'package:app/data/services/coach_notification_service.dart';
import 'package:app/data/models/coach_notification.dart';

class CoachNotificationCubit extends Cubit<CoachNotificationState> {
  final CoachNotificationService _service;

  CoachNotificationCubit({CoachNotificationService? service})
    : _service = service ?? CoachNotificationService(),
      super(CoachNotificationState.initial());

  Future<void> loadNotifications() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final resp = await _service.fetchNotifications();
      emit(state.copyWith(isLoading: false, notifications: resp.notifications));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  /// Try to mark a notification as read on the server. If the server
  /// doesn't provide the endpoint, we'll still update state locally
  /// so UI reflects the change.
  Future<void> markAsRead(String id) async {
    // Optimistic update
    final updatedNotifications = state.notifications
        .map(
          (n) => n.id == id
              ? CoachNotificationItem(
                  id: n.id,
                  type: n.type,
                  title: n.title,
                  message: n.message,
                  data: n.data,
                  readAt: DateTime.now().toIso8601String(),
                  createdAt: n.createdAt,
                  timeAgo: n.timeAgo,
                )
              : n,
        )
        .toList(growable: false);

    emit(state.copyWith(notifications: updatedNotifications));

    try {
      await _service.markNotificationRead(id);
    } catch (_) {
      // ignore errors; UI already updated optimistically
    }
  }
}

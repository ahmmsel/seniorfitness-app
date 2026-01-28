import 'package:app/blocs/trainee_notification/trainee_notification_state.dart';
import 'package:app/data/models/trainee_notification.dart';
import 'package:app/data/services/trainee_notification_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TraineeNotificationCubit extends Cubit<TraineeNotificationState> {
  TraineeNotificationCubit({TraineeNotificationService? service})
    : _service = service ?? TraineeNotificationService(),
      super(TraineeNotificationState.initial());

  final TraineeNotificationService _service;

  Future<void> loadNotifications() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final resp = await _service.fetchNotifications();
      emit(state.copyWith(isLoading: false, notifications: resp.notifications));
    } catch (err) {
      emit(state.copyWith(isLoading: false, errorMessage: err.toString()));
    }
  }

  void markAsReadLocal(String id) {
    final updated = state.notifications
        .map(
          (item) => item.id == id
              ? TraineeNotificationItem(
                  id: item.id,
                  type: item.type,
                  title: item.title,
                  message: item.message,
                  data: item.data,
                  readAt: DateTime.now().toIso8601String(),
                  createdAt: item.createdAt,
                  timeAgo: item.timeAgo,
                )
              : item,
        )
        .toList(growable: false);

    emit(state.copyWith(notifications: updated));
  }
}

import 'package:equatable/equatable.dart';
import 'package:app/data/models/trainee_notification.dart';

class TraineeNotificationState extends Equatable {
  final bool isLoading;
  final List<TraineeNotificationItem> notifications;
  final String? errorMessage;

  const TraineeNotificationState({
    this.isLoading = false,
    this.notifications = const [],
    this.errorMessage,
  });

  factory TraineeNotificationState.initial() {
    return const TraineeNotificationState();
  }

  TraineeNotificationState copyWith({
    bool? isLoading,
    List<TraineeNotificationItem>? notifications,
    String? errorMessage,
  }) {
    return TraineeNotificationState(
      isLoading: isLoading ?? this.isLoading,
      notifications: notifications ?? this.notifications,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [isLoading, notifications, errorMessage];
}

import 'package:equatable/equatable.dart';
import 'package:app/data/models/coach_notification.dart';

class CoachNotificationState extends Equatable {
  final bool isLoading;
  final List<CoachNotificationItem> notifications;
  final String? errorMessage;

  const CoachNotificationState({
    this.isLoading = false,
    this.notifications = const [],
    this.errorMessage,
  });

  factory CoachNotificationState.initial() {
    return const CoachNotificationState();
  }

  CoachNotificationState copyWith({
    bool? isLoading,
    List<CoachNotificationItem>? notifications,
    String? errorMessage,
  }) {
    return CoachNotificationState(
      isLoading: isLoading ?? this.isLoading,
      notifications: notifications ?? this.notifications,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [isLoading, notifications, errorMessage];
}

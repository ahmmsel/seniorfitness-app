import 'package:equatable/equatable.dart';
import 'package:app/data/models/coach_plan.dart';
import 'package:app/data/models/coach_purchase.dart';

class CoachPurchaseState extends Equatable {
  final bool isLoadingPurchases;
  final bool isLoadingNotifications;
  final bool isLoadingPlans;
  final String statusFilter;
  final List<CoachPurchase> purchases;
  final List<TraineePurchaseNotification> notifications;
  final List<CoachPlan> plans;
  final int pendingCount;
  final String? errorMessage;

  const CoachPurchaseState({
    this.isLoadingPurchases = false,
    this.isLoadingNotifications = false,
    this.isLoadingPlans = false,
    this.statusFilter = 'pending',
    this.purchases = const [],
    this.notifications = const [],
    this.plans = const [],
    this.pendingCount = 0,
    this.errorMessage,
  });

  factory CoachPurchaseState.initial() {
    return const CoachPurchaseState();
  }

  CoachPurchaseState copyWith({
    bool? isLoadingPurchases,
    bool? isLoadingNotifications,
    bool? isLoadingPlans,
    String? statusFilter,
    List<CoachPurchase>? purchases,
    List<TraineePurchaseNotification>? notifications,
    List<CoachPlan>? plans,
    int? pendingCount,
    String? errorMessage,
  }) {
    return CoachPurchaseState(
      isLoadingPurchases: isLoadingPurchases ?? this.isLoadingPurchases,
      isLoadingNotifications:
          isLoadingNotifications ?? this.isLoadingNotifications,
      isLoadingPlans: isLoadingPlans ?? this.isLoadingPlans,
      statusFilter: statusFilter ?? this.statusFilter,
      purchases: purchases ?? this.purchases,
      notifications: notifications ?? this.notifications,
      plans: plans ?? this.plans,
      pendingCount: pendingCount ?? this.pendingCount,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isLoadingPurchases,
    isLoadingNotifications,
    isLoadingPlans,
    statusFilter,
    purchases,
    notifications,
    plans,
    pendingCount,
    errorMessage,
  ];
}

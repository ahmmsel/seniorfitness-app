import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/blocs/coach_purchase/coach_purchase_state.dart';
import 'package:app/data/models/coach_plan.dart';
import 'package:app/data/models/coach_purchase.dart';
import 'package:app/data/services/coach_purchase_service.dart';
import 'package:app/data/services/plan_service.dart';

class CoachPurchaseCubit extends Cubit<CoachPurchaseState> {
  final CoachPurchaseService _purchaseService;
  final PlanService _planService;
  bool _bootstrapped = false;

  CoachPurchaseCubit({
    required CoachPurchaseService purchaseService,
    required PlanService planService,
  }) : _purchaseService = purchaseService,
       _planService = planService,
       super(CoachPurchaseState.initial());

  Future<void> bootstrap() async {
    if (_bootstrapped) return;
    _bootstrapped = true;
    await refreshAll();
  }

  Future<void> refreshAll() async {
    await Future.wait([
      loadPurchases(status: state.statusFilter),
      loadNotifications(),
      loadPlans(force: true),
    ]);
  }

  Future<void> loadPurchases({String? status}) async {
    final nextStatus = status ?? state.statusFilter;
    emit(state.copyWith(isLoadingPurchases: true, errorMessage: null));

    try {
      final results = await _purchaseService.fetchPurchases(status: nextStatus);
      final newPendingCount = nextStatus == 'pending'
          ? results.length
          : state.pendingCount;

      emit(
        state.copyWith(
          isLoadingPurchases: false,
          purchases: results,
          statusFilter: nextStatus,
          pendingCount: newPendingCount,
        ),
      );

      if (nextStatus != 'pending') {
        await _refreshPendingCount();
      }
    } catch (e) {
      emit(
        state.copyWith(isLoadingPurchases: false, errorMessage: e.toString()),
      );
    }
  }

  Future<void> loadNotifications() async {
    emit(state.copyWith(isLoadingNotifications: true, errorMessage: null));

    try {
      final results = await _purchaseService.fetchNotifications();
      emit(
        state.copyWith(isLoadingNotifications: false, notifications: results),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingNotifications: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> loadPlans({bool force = false}) async {
    if (state.plans.isNotEmpty && !force) return;

    emit(state.copyWith(isLoadingPlans: true, errorMessage: null));

    try {
      final results = await _planService.fetchPlans();
      emit(state.copyWith(isLoadingPlans: false, plans: results));
    } catch (e) {
      emit(state.copyWith(isLoadingPlans: false, errorMessage: e.toString()));
    }
  }

  Future<CoachPlan?> createPlan(CoachPlan plan) async {
    try {
      final created = await _planService.createPlan(plan);
      emit(state.copyWith(plans: [...state.plans, created]));
      return created;
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
      return null;
    }
  }

  Future<CoachPurchase?> completePurchaseWithPlan({
    required String purchaseId,
    required String planId,
  }) async {
    try {
      final purchase = await _purchaseService.completePurchase(
        purchaseId: purchaseId,
        planId: planId,
      );
      _replacePurchase(purchase);
      await _refreshPendingCount();
      await loadNotifications();
      return purchase;
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
      return null;
    }
  }

  Future<CoachPurchase?> createPlanAndComplete({
    required String purchaseId,
    required CoachPlan planDraft,
  }) async {
    try {
      final purchase = await _purchaseService.completePurchase(
        purchaseId: purchaseId,
        planPayload: planDraft,
      );

      if (purchase.plan != null) {
        final list = [...state.plans];
        list.removeWhere((plan) => plan.id == purchase.plan!.id);
        list.add(purchase.plan!);
        emit(state.copyWith(plans: list));
      }

      _replacePurchase(purchase);
      await _refreshPendingCount();
      await loadNotifications();
      return purchase;
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
      return null;
    }
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _purchaseService.markNotificationRead(notificationId);
      final updatedNotifications = state.notifications
          .map(
            (notification) => notification.id == notificationId
                ? TraineePurchaseNotification(
                    id: notification.id,
                    traineePlanId: notification.traineePlanId,
                    planType: notification.planType,
                    items: notification.items,
                    tapChargeId: notification.tapChargeId,
                    traineeName: notification.traineeName,
                    createdAt: notification.createdAt,
                    isRead: true,
                  )
                : notification,
          )
          .toList(growable: false);

      emit(state.copyWith(notifications: updatedNotifications));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  void _replacePurchase(CoachPurchase purchase) {
    final list = [...state.purchases];
    final index = list.indexWhere((element) => element.id == purchase.id);
    final matchesFilter =
        state.statusFilter == 'all' || purchase.status == state.statusFilter;

    if (!matchesFilter && index >= 0) {
      list.removeAt(index);
    } else if (!matchesFilter) {
      // Do nothing, purchase not part of current filter.
    } else if (index >= 0) {
      list[index] = purchase;
    } else {
      list.add(purchase);
    }

    emit(state.copyWith(purchases: list));
  }

  Future<void> _refreshPendingCount() async {
    try {
      final pending = await _purchaseService.fetchPurchases(status: 'pending');
      emit(state.copyWith(pendingCount: pending.length));
    } catch (e) {
      // Silently fail for count refresh
    }
  }
}

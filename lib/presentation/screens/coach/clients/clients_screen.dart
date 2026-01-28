import 'package:app/data/models/trainee_plan_request.dart';
import 'package:app/data/services/coach_plan_request_service.dart';
import 'package:app/presentation/screens/coach/clients/create_plan_screen.dart';
import 'package:app/presentation/screens/coach/clients/view_plan_screen.dart';
import 'package:app/presentation/screens/chat/chat_detail_screen.dart';
import 'package:app/blocs/chat/start_chat_cubit.dart';
import 'package:app/blocs/chat/chat_detail_bloc.dart';
import 'package:app/data/services/chat_service.dart';
import 'package:app/data/services/pusher_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final CoachPlanRequestService _service = CoachPlanRequestService();
  late Future<TraineePlanRequestsBundle> _requestsFuture;

  @override
  void initState() {
    super.initState();
    _requestsFuture = _service.fetchRequests();
  }

  Future<void> _refresh() async {
    final future = _service.fetchRequests();
    setState(() {
      _requestsFuture = future;
    });
    await future;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<TraineePlanRequestsBundle>(
      future: _requestsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _ClientsErrorState(
            message: 'تعذر تحميل بيانات العملاء: ${snapshot.error}',
            onRetry: _refresh,
          );
        }

        final bundle = snapshot.data ?? const TraineePlanRequestsBundle();
        final allRequests = bundle.all;

        return DefaultTabController(
          length: 3,
          child: Column(
            children: [
              _ClientsTabBar(
                total: allRequests.length,
                pending: bundle.pending.length,
                completed: bundle.completed.length,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TabBarView(
                  children: [
                    _RequestsList(
                      requests: allRequests,
                      emptyLabel: 'لا يوجد عملاء حالياً',
                      onRefresh: _refresh,
                    ),
                    _RequestsList(
                      requests: bundle.pending,
                      emptyLabel: 'لا توجد طلبات بانتظار إنشاء خطة',
                      onRefresh: _refresh,
                    ),
                    _RequestsList(
                      requests: bundle.completed,
                      emptyLabel: 'لا توجد خطط مكتملة بعد',
                      onRefresh: _refresh,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ClientsTabBar extends StatelessWidget {
  final int total;
  final int pending;
  final int completed;

  const _ClientsTabBar({
    required this.total,
    required this.pending,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return TabBar(
      indicatorColor: colorScheme.primary,
      labelColor: colorScheme.primary,
      unselectedLabelColor: colorScheme.onSurfaceVariant,
      tabs: [
        Tab(text: 'الكل ($total)'),
        Tab(text: 'بانتظار الخطة ($pending)'),
        Tab(text: 'مكتملة ($completed)'),
      ],
    );
  }
}

class _RequestsList extends StatelessWidget {
  final List<TraineePlanRequest> requests;
  final String emptyLabel;
  final Future<void> Function() onRefresh;

  const _RequestsList({
    required this.requests,
    required this.emptyLabel,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(32),
          children: [
            Column(
              children: [
                Icon(Icons.group_off, size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 12),
                Text(
                  emptyLabel,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final request = requests[index];
          return _ClientRequestCard(request: request);
        },
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemCount: requests.length,
      ),
    );
  }
}

class _ClientRequestCard extends StatelessWidget {
  final TraineePlanRequest request;

  const _ClientRequestCard({required this.request});

  void _handleAction(BuildContext context, _ClientAction action) {
    switch (action) {
      case _ClientAction.createPlan:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CreatePlanScreen(
              clientName: request.traineeName,
              traineePlanId: request.id,
            ),
          ),
        );
        break;
      case _ClientAction.viewPlan:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ViewPlanScreen(
              clientName: request.traineeName,
              planId: (request.planId ?? request.plan?.id).toString(),
            ),
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final avatarImage = request.traineeAvatar;
    final initials = _initials(request.traineeName);
    final canViewPlan = request.hasPlan && !request.isPending;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: colorScheme.primary,
                foregroundImage: avatarImage != null
                    ? NetworkImage(avatarImage)
                    : null,
                child: Text(
                  initials,
                  style: TextStyle(
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.traineeName,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      request.traineeEmail,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _InfoChip(
                          icon: Icons.flag,
                          label: request.planTypeLabel,
                        ),
                        _InfoChip(
                          icon: Icons.schedule,
                          label: _formatDate(request.purchasedAt),
                        ),
                        _InfoChip(
                          icon: Icons.assignment_turned_in,
                          label: request.statusLabel,
                          background: request.isPending
                              ? Colors.orange.withAlpha(40)
                              : Colors.green.withAlpha(40),
                          color: request.isPending
                              ? Colors.orange
                              : Colors.green,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              BlocProvider(
                create: (context) => StartChatCubit(chatService: ChatService()),
                child: BlocConsumer<StartChatCubit, StartChatState>(
                  listener: (context, state) {
                    if (state.isSuccess && state.chat != null) {
                      // Navigate to chat detail screen with the created/existing chat
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider(
                            create: (_) => ChatDetailBloc(
                              chatService: ChatService(),
                              pusherService: PusherService(),
                            ),
                            child: ChatDetailScreen(chat: state.chat!),
                          ),
                        ),
                      );
                    } else if (state.error != null) {
                      String errorMessage = 'فشل في بدء المحادثة';

                      // Handle specific error messages
                      if (state.error!.contains(
                        'cannot start a chat with yourself',
                      )) {
                        errorMessage = 'لا يمكنك بدء محادثة مع نفسك';
                      } else {
                        errorMessage = 'فشل في بدء المحادثة: ${state.error}';
                      }

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(errorMessage),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    return IconButton(
                      tooltip: 'الرسائل',
                      onPressed: state.isLoading
                          ? null
                          : () {
                              context.read<StartChatCubit>().startChat(
                                participantId: request.traineeId,
                                participantType: 'trainee',
                              );
                            },
                      icon: state.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.message),
                    );
                  },
                ),
              ),
              PopupMenuButton<_ClientAction>(
                icon: const Icon(Icons.more_vert),
                onSelected: (action) => _handleAction(context, action),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _ClientAction.createPlan,
                    enabled: request.isPending,
                    child: Text(
                      'إنشاء خطة',
                      style: TextStyle(
                        color: request.isPending
                            ? null
                            : colorScheme.onSurface.withAlpha(90),
                      ),
                    ),
                  ),
                  PopupMenuItem(
                    value: _ClientAction.viewPlan,
                    enabled: canViewPlan,
                    child: Text(
                      'عرض الخطة',
                      style: TextStyle(
                        color: canViewPlan
                            ? null
                            : colorScheme.onSurface.withAlpha(90),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (request.notes != null && request.notes!.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'ملاحظات: ${request.notes}',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          if (request.goal != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'الهدف: ${_translateGoal(request.goal!)}',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: request.isPending
                      ? () => _handleAction(context, _ClientAction.createPlan)
                      : null,
                  child: const Text('إنشاء خطة'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: canViewPlan
                      ? () => _handleAction(context, _ClientAction.viewPlan)
                      : null,
                  child: const Text('عرض الخطة'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? background;
  final Color? color;

  const _InfoChip({
    required this.icon,
    required this.label,
    this.background,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background ?? theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color ?? theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _ClientsErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ClientsErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.red),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}

enum _ClientAction { createPlan, viewPlan }

String _initials(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';
  final parts = trimmed.split(RegExp(r'\s+'));
  if (parts.length == 1) {
    return parts.first[0].toUpperCase();
  }
  return (parts.first[0] + parts.last[0]).toUpperCase();
}

String _formatDate(DateTime? date) {
  if (date == null) return '—';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final year = date.year.toString();
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$year/$month/$day - $hour:$minute';
}

String _translateGoal(String goal) {
  switch (goal) {
    case 'lose_weight':
    case 'weight_loss':
      return 'خسارة الوزن';
    case 'build_muscle':
      return 'بناء العضلات';
    case 'improve_cardio':
      return 'تحسين اللياقة القلبية';
    case 'maintain_fitness':
      return 'المحافظة على اللياقة';
    default:
      return goal;
  }
}

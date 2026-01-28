import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../blocs/chat/chat_list_bloc.dart';
import '../../../blocs/chat/chat_detail_bloc.dart';
import '../../../data/models/trainee_plan.dart';
import '../../../data/services/chat_service.dart';
import '../../../data/services/pusher_service.dart';
import '../../../data/services/trainee_plan_service.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text.dart';
import '../../widgets/shimmer_loading.dart';
import 'chat_detail_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final TraineePlanService _planService = TraineePlanService();
  late Future<List<TraineePlanCoach>> _coachesFuture;

  @override
  void initState() {
    super.initState();
    _coachesFuture = _fetchPurchasedCoaches();
  }

  Future<List<TraineePlanCoach>> _fetchPurchasedCoaches() async {
    try {
      final plans = await _planService.fetchPlans();
      final Map<int, TraineePlanCoach> uniqueCoaches = {};
      for (final plan in plans) {
        if (plan.coach != null && plan.coach!.userId != null) {
          // Use userId as key to deduplicate
          uniqueCoaches[plan.coach!.userId!] = plan.coach!;
        }
      }
      return uniqueCoaches.values.toList();
    } catch (e) {
      return [];
    }
  }

  void _refreshCoaches() {
    setState(() {
      _coachesFuture = _fetchPurchasedCoaches();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChatListBloc(
        chatService: ChatService(),
        pusherService: PusherService(),
      )..add(LoadChats()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'المحادثات',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
          actions: [
            IconButton(
              onPressed: () {
                context.read<ChatListBloc>().add(RefreshChats());
                _refreshCoaches();
              },
              icon: const Icon(Icons.refresh),
              tooltip: 'تحديث',
            ),
          ],
        ),
        body: BlocBuilder<ChatListBloc, ChatListState>(
          builder: (context, state) {
            if (state is ChatListLoading) {
              return const _LoadingState();
            } else if (state is ChatListLoaded) {
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<ChatListBloc>().add(RefreshChats());
                  _refreshCoaches();
                },
                child: _ChatListBody(
                  chats: state.chats,
                  coachesFuture: _coachesFuture,
                ),
              );
            } else if (state is ChatListError) {
              return _ErrorState(
                message: state.message,
                onRetry: () {
                  context.read<ChatListBloc>().add(LoadChats());
                  _refreshCoaches();
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.medium),
      itemCount: 8,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppSpacing.small),
      itemBuilder: (context, index) => const _ChatListItemShimmer(),
    );
  }
}

class _ChatListItemShimmer extends StatelessWidget {
  const _ChatListItemShimmer();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ShimmerLoading(
            isLoading: true,
            child: const CircleAvatar(radius: 28),
          ),
          const SizedBox(width: AppSpacing.medium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerLoading(
                  isLoading: true,
                  child: Container(
                    width: 120,
                    height: 16,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ShimmerLoading(
                  isLoading: true,
                  child: Container(
                    width: double.infinity,
                    height: 14,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.small),
          ShimmerLoading(
            isLoading: true,
            child: Container(
              width: 50,
              height: 12,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatListBody extends StatelessWidget {
  const _ChatListBody({required this.chats, required this.coachesFuture});

  final List chats;
  final Future<List<TraineePlanCoach>> coachesFuture;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.medium),
      children: [
        // Purchased coaches section
        FutureBuilder<List<TraineePlanCoach>>(
          future: coachesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _CoachesLoadingShimmer();
            }
            final coaches = snapshot.data ?? [];
            if (coaches.isEmpty) {
              return const SizedBox.shrink();
            }
            return _PurchasedCoachesSection(coaches: coaches);
          },
        ),
        // Existing chats section
        if (chats.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.medium),
          Text(
            'المحادثات',
            style: TextStyle(
              fontSize: AppText.medium,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.small),
          ...chats.map(
            (chat) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.small),
              child: _ChatListItem(
                chat: chat,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BlocProvider(
                        create: (_) => ChatDetailBloc(
                          chatService: ChatService(),
                          pusherService: PusherService(),
                        ),
                        child: ChatDetailScreen(chat: chat),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ] else ...[
          // Show empty state if no chats and no coaches
          FutureBuilder<List<TraineePlanCoach>>(
            future: coachesFuture,
            builder: (context, snapshot) {
              final coaches = snapshot.data ?? [];
              if (coaches.isEmpty &&
                  snapshot.connectionState == ConnectionState.done) {
                return const _EmptyState();
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ],
    );
  }
}

class _CoachesLoadingShimmer extends StatelessWidget {
  const _CoachesLoadingShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerLoading(
          isLoading: true,
          child: Container(
            width: 150,
            height: 20,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            separatorBuilder: (_, __) =>
                const SizedBox(width: AppSpacing.small),
            itemBuilder: (context, index) => ShimmerLoading(
              isLoading: true,
              child: Container(
                width: 80,
                height: 100,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PurchasedCoachesSection extends StatefulWidget {
  const _PurchasedCoachesSection({required this.coaches});

  final List<TraineePlanCoach> coaches;

  @override
  State<_PurchasedCoachesSection> createState() =>
      _PurchasedCoachesSectionState();
}

class _PurchasedCoachesSectionState extends State<_PurchasedCoachesSection> {
  final ChatService _chatService = ChatService();
  int? _startingChatForCoachId;

  Future<void> _handleStartChat(TraineePlanCoach coach) async {
    if (coach.userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('معلومات المدرب غير مكتملة'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _startingChatForCoachId = coach.userId);

    try {
      final response = await _chatService.startChat(
        participantId: coach.userId!,
        participantType: 'coach',
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => ChatDetailBloc(
              chatService: ChatService(),
              pusherService: PusherService(),
            )..add(LoadChatMessages(response.chat.id)),
            child: ChatDetailScreen(chat: response.chat),
          ),
        ),
      );
    } on ChatServiceException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _startingChatForCoachId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'المدربين',
          style: TextStyle(
            fontSize: AppText.medium,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: widget.coaches.length,
            separatorBuilder: (_, __) =>
                const SizedBox(width: AppSpacing.small),
            itemBuilder: (context, index) {
              final coach = widget.coaches[index];
              final isStarting = _startingChatForCoachId == coach.userId;
              return _CoachChip(
                coach: coach,
                isLoading: isStarting,
                onTap: isStarting ? null : () => _handleStartChat(coach),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CoachChip extends StatelessWidget {
  const _CoachChip({required this.coach, required this.isLoading, this.onTap});

  final TraineePlanCoach coach;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final name = coach.name?.trim();
    final displayName = (name == null || name.isEmpty)
        ? 'مدرب'
        : name.split(' ').first;

    String initials() {
      if (name == null || name.isEmpty) return 'م';
      final parts = name.split(RegExp(r"\s+"));
      if (parts.length == 1) return parts.first.characters.first.toUpperCase();
      final first = parts.first.characters.first;
      final last = parts.last.characters.first;
      return (first + last).toUpperCase();
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        padding: const EdgeInsets.all(AppSpacing.small),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  foregroundImage:
                      (coach.imageUrl != null && coach.imageUrl!.isNotEmpty)
                      ? NetworkImage(coach.imageUrl!)
                      : null,
                  child: (coach.imageUrl == null || coach.imageUrl!.isEmpty)
                      ? Text(
                          initials(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        )
                      : null,
                ),
                if (isLoading)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.4),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.tiny),
            Text(
              displayName,
              style: const TextStyle(
                fontSize: AppText.caption,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Icon(Icons.message, size: 14, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: AppSpacing.medium),
            Text(
              'لا توجد محادثات حتى الآن',
              style: TextStyle(
                fontSize: AppText.h3,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              'ابدأ محادثة جديدة',
              style: TextStyle(
                fontSize: AppText.body,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 80, color: Colors.red.shade400),
            const SizedBox(height: AppSpacing.medium),
            Text(
              'حدث خطأ أثناء تحميل المحادثات',
              style: TextStyle(
                fontSize: AppText.h3,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              message,
              style: TextStyle(
                fontSize: AppText.body,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.medium),
            ElevatedButton.icon(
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

class _ChatListItem extends StatelessWidget {
  const _ChatListItem({required this.chat, required this.onTap});

  final dynamic chat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = chat.otherParticipant.isCoach
        ? AppColors.primary
        : Colors.green;
    final subtitleColor = chat.hasUnreadMessages
        ? theme.colorScheme.onSurface
        : Colors.grey.shade600;
    final timeText = chat.lastMessageAt ?? chat.updatedAt;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.medium),
            child: Row(
              children: [
                _UserAvatar(participant: chat.otherParticipant),
                const SizedBox(width: AppSpacing.medium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              chat.otherParticipant.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: chat.hasUnreadMessages ? accent : null,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (chat.hasUnreadMessages) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                chat.unreadCount.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            chat.otherParticipant.isCoach
                                ? Icons.fitness_center
                                : Icons.person,
                            size: 14,
                            color: accent,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            chat.otherParticipant.isCoach ? 'مدرب' : 'متدرب',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: accent,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            timeago.format(timeText, locale: 'ar'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                      if (chat.hasMessages) ...[
                        const SizedBox(height: 8),
                        Text(
                          chat.lastMessage!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: subtitleColor,
                            fontWeight: chat.hasUnreadMessages
                                ? FontWeight.w500
                                : FontWeight.normal,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          timeago.format(chat.lastMessageAt!, locale: 'ar'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({required this.participant});

  final dynamic participant;

  @override
  Widget build(BuildContext context) {
    final hasImage =
        participant.profileImageUrl != null &&
        participant.profileImageUrl!.isNotEmpty;
    final bgColor = participant.isCoach
        ? AppColors.primary.withValues(alpha: 0.08)
        : Colors.green.withValues(alpha: 0.08);
    final iconColor = participant.isCoach ? AppColors.primary : Colors.green;
    final initial =
        (participant.name.isNotEmpty
                ? participant.name.trim().substring(0, 1)
                : '?')
            .toUpperCase();

    return CircleAvatar(
      radius: 28,
      backgroundColor: bgColor,
      backgroundImage: hasImage
          ? NetworkImage(participant.profileImageUrl!)
          : null,
      child: hasImage
          ? null
          : Text(
              initial,
              style: TextStyle(color: iconColor, fontWeight: FontWeight.bold),
            ),
    );
  }
}

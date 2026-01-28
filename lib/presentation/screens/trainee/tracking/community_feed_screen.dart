import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/blocs/community/community_cubit.dart';
import 'package:app/blocs/community/community_state.dart';
import 'package:app/presentation/screens/trainee/tracking/widgets/comments_bottom_sheet.dart';

class CommunityFeedScreen extends StatefulWidget {
  const CommunityFeedScreen({super.key});

  @override
  State<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends State<CommunityFeedScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    timeago.setLocaleMessages('ar', timeago.ArMessages());
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CommunityCubit>().loadFeed(refresh: true);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<CommunityCubit>().loadFeed();
    }
  }

  Future<void> _onRefresh() async {
    await context.read<CommunityCubit>().loadFeed(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المجتمع'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.black,
      ),
      body: BlocBuilder<CommunityCubit, CommunityState>(
        builder: (context, state) {
          if (state.isLoading && state.posts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.errorMessage != null && state.posts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: AppSpacing.medium),
                  Text(state.errorMessage!),
                  const SizedBox(height: AppSpacing.medium),
                  ElevatedButton(
                    onPressed: _onRefresh,
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          if (state.posts.isEmpty) {
            return const Center(child: Text('لا توجد منشورات حالياً'));
          }

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.all(AppSpacing.medium),
              itemCount: state.posts.length + (state.hasMorePosts ? 1 : 0),
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.medium),
              itemBuilder: (context, index) {
                if (index == state.posts.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.medium),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final post = state.posts[index];
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.medium),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // User Info
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundImage: post.trainee.avatar != null
                                  ? NetworkImage(post.trainee.avatar!)
                                  : null,
                              child: post.trainee.avatar == null
                                  ? Text(post.trainee.name[0])
                                  : null,
                            ),
                            const SizedBox(width: AppSpacing.small),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    post.trainee.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    timeago.format(
                                      post.createdAt,
                                      locale: 'ar',
                                    ),
                                    style: TextStyle(
                                      fontSize: AppText.small,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (post.description != null) ...[
                          const SizedBox(height: AppSpacing.medium),
                          Text(post.description!),
                        ],
                        const SizedBox(height: AppSpacing.medium),

                        // Stats
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.medium),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade900,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStat(
                                Icons.straighten,
                                '${post.formattedDistance} كم',
                              ),
                              _buildStat(Icons.timer, post.formattedDuration),
                              _buildStat(
                                Icons.local_fire_department,
                                '${post.calories}',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.small),

                        // Actions
                        Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                context.read<CommunityCubit>().toggleLike(
                                  post.id,
                                );
                              },
                              icon: Icon(
                                post.isLiked
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: post.isLiked ? Colors.red : null,
                              ),
                            ),
                            Text('${post.likesCount}'),
                            const SizedBox(width: AppSpacing.medium),
                            IconButton(
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  builder: (context) =>
                                      CommentsBottomSheet(post: post),
                                );
                              },
                              icon: const Icon(Icons.comment),
                            ),
                            Text('${post.commentsCount}'),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildStat(IconData icon, String value) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: AppText.small,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/data/models/comment.dart';
import 'package:app/data/models/progress_post.dart';
import 'package:app/data/services/community_service.dart';
import 'package:app/blocs/community/community_cubit.dart';

class CommentsBottomSheet extends StatefulWidget {
  final ProgressPost post;

  const CommentsBottomSheet({super.key, required this.post});

  @override
  State<CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends State<CommentsBottomSheet> {
  final TextEditingController _commentController = TextEditingController();
  final CommunityService _service = CommunityService();
  final ScrollController _scrollController = ScrollController();

  final List<Comment> _comments = [];
  bool _isLoading = false;
  bool _isPosting = false;
  bool _hasMore = true;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    timeago.setLocaleMessages('ar', timeago.ArMessages());
    _loadComments();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadComments();
    }
  }

  Future<void> _loadComments() async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);

    try {
      final result = await _service.getComments(
        postId: widget.post.id,
        page: _currentPage,
        perPage: 20,
      );

      final newComments = result['comments'] as List<Comment>;
      final pagination = result['pagination'] as Map<String, dynamic>;

      setState(() {
        _comments.addAll(newComments);
        _hasMore = _currentPage < (pagination['last_page'] as int);
        _currentPage++;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('خطأ: ${e.toString()}')));
      }
    }
  }

  Future<void> _postComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isPosting = true);

    try {
      final comment = await _service.postComment(widget.post.id, text);

      setState(() {
        _comments.insert(0, comment);
        _commentController.clear();
        _isPosting = false;
      });

      // Update comment count in cubit
      if (mounted) {
        context.read<CommunityCubit>().incrementCommentCount(widget.post.id);
        // Hide keyboard
        FocusScope.of(context).unfocus();
      }
    } catch (e) {
      setState(() => _isPosting = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('خطأ: ${e.toString()}')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(AppSpacing.medium),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade800),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'التعليقات',
                      style: TextStyle(
                        fontSize: AppText.h3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),

              // Comments List
              Expanded(
                child: _comments.isEmpty && !_isLoading
                    ? const Center(child: Text('لا توجد تعليقات بعد'))
                    : ListView.separated(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(AppSpacing.medium),
                        itemCount: _comments.length + (_hasMore ? 1 : 0),
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.medium),
                        itemBuilder: (context, index) {
                          if (index == _comments.length) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(AppSpacing.small),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          final comment = _comments[index];
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundImage: comment.trainee.avatar != null
                                    ? NetworkImage(comment.trainee.avatar!)
                                    : null,
                                child: comment.trainee.avatar == null
                                    ? Text(
                                        comment.trainee.name[0],
                                        style: const TextStyle(fontSize: 12),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: AppSpacing.small),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          comment.trainee.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: AppText.small,
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.small),
                                        Text(
                                          timeago.format(
                                            comment.createdAt,
                                            locale: 'ar',
                                          ),
                                          style: TextStyle(
                                            fontSize: AppText.tiny,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(comment.comment),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),

              // Comment Input
              Container(
                padding: EdgeInsets.only(
                  left: AppSpacing.medium,
                  right: AppSpacing.medium,
                  top: AppSpacing.small,
                  bottom:
                      MediaQuery.of(context).viewInsets.bottom +
                      AppSpacing.small,
                ),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey.shade800)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        decoration: InputDecoration(
                          hintText: 'اكتب تعليقاً...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.medium,
                            vertical: AppSpacing.small,
                          ),
                        ),
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _postComment(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.small),
                    IconButton(
                      onPressed: _isPosting ? null : _postComment,
                      icon: _isPosting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(Icons.send, color: AppColors.primary),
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

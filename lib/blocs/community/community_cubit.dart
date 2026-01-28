import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/data/models/progress_post.dart';
import 'package:app/data/services/community_service.dart';
import 'package:app/blocs/community/community_state.dart';

class CommunityCubit extends Cubit<CommunityState> {
  final CommunityService _service = CommunityService();

  CommunityCubit() : super(const CommunityState());

  /// Load community feed
  Future<void> loadFeed({bool refresh = false}) async {
    if (refresh) {
      emit(
        state.copyWith(
          currentPage: 1,
          posts: [],
          hasMorePosts: true,
          errorMessage: null,
        ),
      );
    }

    if (state.isLoading || !state.hasMorePosts) return;

    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final result = await _service.getFeed(
        page: state.currentPage,
        perPage: 15,
      );
      final newPosts = result['posts'] as List<ProgressPost>;
      final pagination = result['pagination'] as Map<String, dynamic>;

      final updatedPosts = refresh ? newPosts : [...state.posts, ...newPosts];

      emit(
        state.copyWith(
          posts: updatedPosts,
          hasMorePosts: state.currentPage < (pagination['last_page'] as int),
          currentPage: state.currentPage + 1,
          isLoading: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString(), isLoading: false));
      rethrow;
    }
  }

  /// Toggle like on a post
  Future<void> toggleLike(int postId) async {
    // Optimistic update: toggle immediately in UI, but keep a copy to rollback on error
    final oldPosts = List.of(state.posts);
    final updatedPostsOptimistic = state.posts.map((post) {
      if (post.id == postId) {
        final optimisticIsLiked = !post.isLiked;
        final optimisticLikes =
            (post.likesCount + (optimisticIsLiked ? 1 : -1));
        return post.copyWith(
          isLiked: optimisticIsLiked,
          likesCount: optimisticLikes < 0 ? 0 : optimisticLikes,
        );
      }
      return post;
    }).toList();

    emit(state.copyWith(posts: updatedPostsOptimistic));

    try {
      final response = await _service.toggleLike(postId);

      // Prefer authoritative likes_count from server if available
      final serverIsLiked = response['is_liked'] as bool?;
      final serverLikesCount = response['likes_count'];

      final reconciled = state.posts.map((post) {
        if (post.id == postId) {
          bool finalIsLiked = post.isLiked;
          int finalLikes = post.likesCount;

          if (serverIsLiked != null) finalIsLiked = serverIsLiked;

          if (serverLikesCount != null) {
            try {
              finalLikes = (serverLikesCount as num).toInt();
            } catch (_) {
              // ignore parse error
            }
          } else {
            // If server didn't return count, reconcile based on serverIsLiked if available
            if (serverIsLiked != null) {
              finalLikes = serverIsLiked
                  ? (post.likesCount)
                  : (post.likesCount);
              // ensure non-negative
              if (finalLikes < 0) finalLikes = 0;
            }
          }

          return post.copyWith(isLiked: finalIsLiked, likesCount: finalLikes);
        }
        return post;
      }).toList();

      emit(state.copyWith(posts: reconciled));
    } catch (e) {
      // Rollback optimistic update on error
      emit(state.copyWith(posts: oldPosts));
      rethrow;
    }
  }

  /// Update comment count for a post
  void incrementCommentCount(int postId) {
    final updatedPosts = state.posts.map((post) {
      if (post.id == postId) {
        return post.copyWith(commentsCount: post.commentsCount + 1);
      }
      return post;
    }).toList();

    emit(state.copyWith(posts: updatedPosts));
  }
}

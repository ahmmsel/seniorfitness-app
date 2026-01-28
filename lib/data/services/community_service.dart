import 'package:app/core/api/api_client.dart';
import 'package:app/data/models/comment.dart';
import 'package:app/data/models/progress_post.dart';

class CommunityService {
  final ApiClient _apiClient = ApiClient();

  /// Get community feed with pagination
  Future<Map<String, dynamic>> getFeed({int page = 1, int perPage = 15}) async {
    final response = await _apiClient.get(
      '/community/feed',
      queryParameters: {'page': page, 'per_page': perPage},
    );

    final posts = (response.data['posts'] as List)
        .map((json) => ProgressPost.fromJson(json as Map<String, dynamic>))
        .toList();

    return {'posts': posts, 'pagination': response.data['pagination']};
  }

  /// Toggle like on a post (like/unlike)
  Future<Map<String, dynamic>> toggleLike(int postId) async {
    final response = await _apiClient.post('/progress/$postId/like');
    return response.data as Map<String, dynamic>;
  }

  /// Get comments for a post with pagination
  Future<Map<String, dynamic>> getComments({
    required int postId,
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _apiClient.get(
      '/progress/$postId/comments',
      queryParameters: {'page': page, 'per_page': perPage},
    );

    final comments = (response.data['comments'] as List)
        .map((json) => Comment.fromJson(json as Map<String, dynamic>))
        .toList();

    return {'comments': comments, 'pagination': response.data['pagination']};
  }

  /// Post a comment on a post
  Future<Comment> postComment(int postId, String comment) async {
    final response = await _apiClient.post(
      '/progress/$postId/comment',
      data: {'comment': comment},
    );
    return Comment.fromJson(response.data['comment'] as Map<String, dynamic>);
  }
}

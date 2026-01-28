import 'package:equatable/equatable.dart';
import 'package:app/data/models/progress_post.dart';

class CommunityState extends Equatable {
  final List<ProgressPost> posts;
  final bool isLoading;
  final bool hasMorePosts;
  final int currentPage;
  final String? errorMessage;

  const CommunityState({
    this.posts = const [],
    this.isLoading = false,
    this.hasMorePosts = true,
    this.currentPage = 1,
    this.errorMessage,
  });

  CommunityState copyWith({
    List<ProgressPost>? posts,
    bool? isLoading,
    bool? hasMorePosts,
    int? currentPage,
    String? errorMessage,
  }) {
    return CommunityState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      hasMorePosts: hasMorePosts ?? this.hasMorePosts,
      currentPage: currentPage ?? this.currentPage,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    posts,
    isLoading,
    hasMorePosts,
    currentPage,
    errorMessage,
  ];
}

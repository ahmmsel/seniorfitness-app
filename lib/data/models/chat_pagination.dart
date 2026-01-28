class ChatPagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final bool hasMorePages;

  ChatPagination({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.hasMorePages,
  });

  factory ChatPagination.fromJson(Map<String, dynamic> json) {
    return ChatPagination(
      currentPage: json['current_page'] as int,
      lastPage: json['last_page'] as int,
      perPage: json['per_page'] as int,
      total: json['total'] as int,
      hasMorePages: json['has_more_pages'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'last_page': lastPage,
      'per_page': perPage,
      'total': total,
      'has_more_pages': hasMorePages,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatPagination &&
          runtimeType == other.runtimeType &&
          currentPage == other.currentPage &&
          lastPage == other.lastPage &&
          perPage == other.perPage &&
          total == other.total &&
          hasMorePages == other.hasMorePages;

  @override
  int get hashCode =>
      currentPage.hashCode ^
      lastPage.hashCode ^
      perPage.hashCode ^
      total.hashCode ^
      hasMorePages.hashCode;
}

class UserBadge {
  final int id;
  final String name;
  final String? description;
  final String? imageUrl;

  UserBadge({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
  });

  factory UserBadge.fromJson(Map<String, dynamic> json) {
    return UserBadge(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
      imageUrl: json['image_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image_url': imageUrl,
    };
  }
}

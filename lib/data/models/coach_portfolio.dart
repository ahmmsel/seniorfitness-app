class CoachTransformation {
  const CoachTransformation({
    required this.id,
    required this.title,
    this.description,
    this.imageUrl,
  });

  final int id;
  final String title;
  final String? description;
  final String? imageUrl;

  factory CoachTransformation.fromJson(Map<String, dynamic> json) {
    return CoachTransformation(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse('${json['id']}') ?? 0,
      title: (json['title'] ?? '').toString(),
      description: json['description']?.toString(),
      imageUrl: json['image_url']?.toString(),
    );
  }

  CoachTransformation copyWith({
    int? id,
    String? title,
    String? description,
    String? imageUrl,
  }) {
    return CoachTransformation(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

class CoachCertificate {
  const CoachCertificate({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
  });

  final int id;
  final String name;
  final String? description;
  final String? imageUrl;

  factory CoachCertificate.fromJson(Map<String, dynamic> json) {
    return CoachCertificate(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? json['title'] ?? '').toString(),
      description: json['description']?.toString(),
      imageUrl: json['image_url']?.toString(),
    );
  }

  CoachCertificate copyWith({
    int? id,
    String? name,
    String? description,
    String? imageUrl,
  }) {
    return CoachCertificate(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

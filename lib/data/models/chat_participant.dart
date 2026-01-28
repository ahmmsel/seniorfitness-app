class ChatParticipant {
  final int id;
  final String name;
  final String type; // 'coach' or 'trainee'
  final String? profileImageUrl;

  ChatParticipant({
    required this.id,
    required this.name,
    required this.type,
    this.profileImageUrl,
  });

  factory ChatParticipant.fromJson(Map<String, dynamic> json) {
    return ChatParticipant(
      id: json['id'] as int,
      name: (json['name'] as String?) ?? '',
      type: (json['type'] as String?) ?? 'trainee',
      profileImageUrl: json['profile_image_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'profile_image_url': profileImageUrl,
    };
  }

  bool get isCoach => type == 'coach';
  bool get isTrainee => type == 'trainee';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatParticipant &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

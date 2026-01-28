class CoachClient {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final bool hasPlan;

  const CoachClient({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.hasPlan = false,
  });

  factory CoachClient.fromJson(Map<String, dynamic> json) {
    return CoachClient(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? 'عميل',
      email: json['email'] ?? '-',
      avatarUrl: json['profile_image'] ?? json['avatar'],
      hasPlan: json['has_plan'] == true,
    );
  }
}

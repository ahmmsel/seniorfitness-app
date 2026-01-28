class TraineeInfo {
  final int id;
  final String name;
  final String? avatar;

  TraineeInfo({required this.id, required this.name, this.avatar});

  factory TraineeInfo.fromJson(Map<String, dynamic> json) {
    return TraineeInfo(
      id: json['id'] as int,
      name: json['name'] as String,
      avatar: json['avatar'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, if (avatar != null) 'avatar': avatar};
  }
}

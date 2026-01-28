class Trainee {
  String? goal;
  double? height;
  double? weight;
  String? level;
  String? bodyType;

  Trainee({this.goal, this.height, this.weight, this.level, this.bodyType});

  Map<String, dynamic> toJson() {
    return {
      'goal': goal,
      'height': height,
      'weight': weight,
      'level': level,
      'body_type': bodyType,
    };
  }
}

class Meal {
  final String id;
  final String name;
  final String? description;
  final String? imageUrl;
  final String? date;
  final String type;
  final String calories;
  final String protein;
  final String carbs;
  final String fats;

  Meal({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.type,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fats,
    this.description,
    this.date,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('data')) {
      final meal = json['data'];

      return Meal(
        id: meal['id'].toString(),
        name: meal['name'],
        description: meal['description'],
        imageUrl: meal['image_url'],
        date: meal['date'],
        type: meal['type'],
        calories: meal['calories'].toString(),
        protein: meal['protein'].toString(),
        carbs: meal['carbs'].toString(),
        fats: meal['fats'].toString(),
      );
    }

    return Meal(
      id: json['id'].toString(),
      name: json['name'],
      description: json['description'],
      imageUrl: json['image_url'],
      date: json['date'],
      type: json['type'],
      calories: json['calories'].toString(),
      protein: json['protein'].toString(),
      carbs: json['carbs'].toString(),
      fats: json['fats'].toString(),
    );
  }

  static List<Meal> fromJsonList(List jsonList) {
    return jsonList.map((mealJson) => Meal.fromJson(mealJson)).toList();
  }
}

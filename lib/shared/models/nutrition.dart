class Nutrition {
  final int calories;
  final int carbohydrate;
  final int fat;
  final int fiber;
  final int protein;

  const Nutrition({
    required this.calories,
    required this.carbohydrate,
    required this.fat,
    required this.fiber,
    required this.protein,
  });

  factory Nutrition.fromJson(Map<String, dynamic> json) {
    return Nutrition(
      calories: json['calories'] as int,
      carbohydrate: json['carbohydrate'] as int,
      fat: json['fat'] as int,
      fiber: json['fiber'] as int,
      protein: json['protein'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'calories': calories,
      'carbohydrate': carbohydrate,
      'fat': fat,
      'fiber': fiber,
      'protein': protein,
    };
  }
}

class MealModel {
  final String id;
  final String mealType;
  final String foodName;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final DateTime date;

  MealModel({
    required this.id,
    required this.mealType,
    required this.foodName,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "mealType": mealType,
      "foodName": foodName,
      "calories": calories,
      "protein": protein,
      "carbs": carbs,
      "fat": fat,
      "date": date.toIso8601String(),
    };
  }

  factory MealModel.fromMap(Map<String, dynamic> map) {
    return MealModel(
      id: map["id"],
      mealType: map["mealType"],
      foodName: map["foodName"],
      calories: (map["calories"] ?? 0).toDouble(),
      protein: (map["protein"] ?? 0).toDouble(),
      carbs: (map["carbs"] ?? 0).toDouble(),
      fat: (map["fat"] ?? 0).toDouble(),
      date: DateTime.parse(map["date"]),
    );
  }
}
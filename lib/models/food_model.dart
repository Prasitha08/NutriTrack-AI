
class FoodModel {
  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;

  FoodModel({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.fiber = 0,
  });

  factory FoodModel.fromJson(Map<String, dynamic> json) {
    final nutrients = json['foodNutrients'] as List? ?? [];

    double getNutrient(int nutrientId, String nutrientName) {
      for (final item in nutrients) {
        if (item is! Map) continue;

        final id = item['nutrientId'];
        final name = (item['nutrientName'] ?? '')
            .toString()
            .toLowerCase();

        if (id == nutrientId || name == nutrientName.toLowerCase()) {
          final value = item['value'] ?? item['amount'] ?? 0;
          return (value as num).toDouble();
        }
      }

      return 0;
    }

    return FoodModel(
      name: (json['description'] ?? json['food_name'] ?? 'Unknown Food')
          .toString(),
      calories: getNutrient(1008, 'Energy'),
      protein: getNutrient(1003, 'Protein'),
      carbs: getNutrient(1005, 'Carbohydrate, by difference'),
      fat: getNutrient(1004, 'Total lipid (fat)'),
      fiber: getNutrient(1079, 'Fiber, total dietary'),
    );
  }
}

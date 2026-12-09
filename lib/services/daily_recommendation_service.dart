
import '../models/food_model.dart';

class DailyRecommendation {
  final FoodModel food;
  final String mealType;
  final double quantityGrams;
  final String description;

  const DailyRecommendation({
    required this.food,
    required this.mealType,
    required this.quantityGrams,
    required this.description,
  });
}

class DailyRecommendationService {
  // Recommendations rotate automatically based on the current date.
  List<DailyRecommendation> getTodayRecommendations() {
    final recommendations = [
      [
        _item('Idli', 146, 4.5, 30.0, 0.7, 0.5,
            'Breakfast', 150, 'Light and easy-to-digest breakfast'),
        _item('Banana', 89, 1.1, 22.8, 0.3, 2.6,
            'Snacks', 100, 'A naturally sweet energy boost'),
        _item('Brown Rice', 123, 2.7, 25.6, 1.0, 1.6,
            'Lunch', 150, 'A filling source of carbohydrates'),
        _item('Chapati', 297, 9.6, 46.1, 7.5, 4.0,
            'Dinner', 60, 'A simple whole-wheat dinner option'),
      ],
      [
        _item('Oats', 389, 16.9, 66.3, 6.9, 10.6,
            'Breakfast', 50, 'Fiber-rich breakfast option'),
        _item('Apple', 52, 0.3, 13.8, 0.2, 2.4,
            'Snacks', 150, 'A refreshing fruit snack'),
        _item('Boiled Egg', 155, 12.6, 1.1, 10.6, 0.0,
            'Lunch', 100, 'A protein-rich food'),
        _item('Paneer', 265, 18.3, 1.2, 20.8, 0.0,
            'Dinner', 100, 'A vegetarian protein option'),
      ],
      [
        _item('Dosa', 168, 4.5, 29.0, 3.7, 1.2,
            'Breakfast', 120, 'A traditional breakfast choice'),
        _item('Orange', 47, 0.9, 11.8, 0.1, 2.4,
            'Snacks', 150, 'Vitamin C-rich fruit'),
        _item('Chickpeas', 164, 8.9, 27.4, 2.6, 7.6,
            'Lunch', 150, 'Plant-based protein and fiber'),
        _item('Vegetable Soup', 35, 1.5, 6.0, 0.5, 1.5,
            'Dinner', 250, 'A light vegetable-based meal'),
      ],
    ];

    final now = DateTime.now();
    final dayNumber = DateTime(now.year, now.month, now.day)
        .difference(DateTime(2026, 1, 1))
        .inDays;

    return recommendations[dayNumber % recommendations.length];
  }

  DailyRecommendation _item(
    String name,
    double calories,
    double protein,
    double carbs,
    double fat,
    double fiber,
    String meal,
    double quantity,
    String description,
  ) {
    return DailyRecommendation(
      food: FoodModel(
        name: name,
        calories: calories,
        protein: protein,
        carbs: carbs,
        fat: fat,
        fiber: fiber,
      ),
      mealType: meal,
      quantityGrams: quantity,
      description: description,
    );
  }
}

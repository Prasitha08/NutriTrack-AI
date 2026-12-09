
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/food_model.dart';

class NutritionService {
  static const String apiKey = "69HtrndmPtWNdHCDFBckLqPjk9M7PCqjCHgmg9cq";

  Future<List<FoodModel>> searchFood(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }

    final url = Uri.https(
      'api.nal.usda.gov',
      '/fdc/v1/foods/search',
      {
        'api_key': apiKey,
        'query': query.trim(),
        'pageSize': '20',
        'pageNumber': '1',
      },
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final List foods = data['foods'] ?? [];

        return foods
            .map((food) => FoodModel.fromJson(food))
            .toList();
      } else {
        throw Exception(
          'Food search failed: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Unable to search foods: $e');
    }
  }
}

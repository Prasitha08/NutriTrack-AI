
import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:image_picker/image_picker.dart';

class AIService {
  late final GenerativeModel _model;

  AIService() {
    _model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-3.5-flash-lite',
    );
  }

  Future<Map<String, dynamic>> detectFood(XFile image) async {
    try {
      // Read the selected image.
      final Uint8List imageBytes = await image.readAsBytes();

      if (imageBytes.isEmpty) {
        throw Exception('Selected image is empty.');
      }

      // Detect image format.
      final String extension =
          image.name.split('.').last.toLowerCase();

      final String mimeType;

      switch (extension) {
        case 'png':
          mimeType = 'image/png';
          break;
        case 'webp':
          mimeType = 'image/webp';
          break;
        case 'heic':
          mimeType = 'image/heic';
          break;
        case 'heif':
          mimeType = 'image/heif';
          break;
        default:
          mimeType = 'image/jpeg';
      }

      // Food recognition instructions.
      final prompt = TextPart('''
You are an expert food recognition and nutrition estimation AI.

Carefully analyze the uploaded meal photograph.

TASKS:

1. Identify every separately visible food item.
2. Identify mixed dishes as one item when they cannot be
   reliably separated.
3. Estimate the edible quantity of each food in grams.
4. Estimate the calories for each food item.
5. Estimate protein, carbohydrates and fat in grams.
6. Use realistic nutrition estimates based on the visible
   food and estimated portion size.
7. Do not invent ingredients or food items that are not visible.
8. Do not include the plate, cutlery or drinking water.

IMPORTANT RULES:

- Detect multiple foods from the same plate.
- Include rice, vegetables, curries, meat, fruits and other
  visible foods separately whenever identifiable.
- Estimate only the edible portion.
- Do not assume a standard serving size.
- All quantities and nutrition values must be numeric.
- Calories must be in kcal.
- Protein, carbs and fat must be in grams.
- If the image does not contain recognizable food, return
  an empty foods array.
- Do not include explanations or Markdown.

Return ONLY valid JSON in this structure:

{
  "foods": [
    {
      "name": "White Rice",
      "quantity_grams": 150,
      "calories": 195,
      "protein": 4.0,
      "carbs": 42.0,
      "fat": 0.4
    },
    {
      "name": "Vegetable Curry",
      "quantity_grams": 100,
      "calories": 120,
      "protein": 3.0,
      "carbs": 12.0,
      "fat": 6.0
    }
  ]
}
''');

      final imagePart = InlineDataPart(
        mimeType,
        imageBytes,
      );

      // Send image and prompt to Gemini.
      final response = await _model.generateContent([
        Content.multi([
          prompt,
          imagePart,
        ]),
      ]);

      final String? responseText = response.text;

      if (responseText == null || responseText.trim().isEmpty) {
        throw Exception('Gemini returned an empty response.');
      }

      // Extract JSON even if Gemini adds Markdown.
      final String cleanedResponse = _extractJson(responseText);

      final dynamic decoded = jsonDecode(cleanedResponse);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid response from Gemini.');
      }

      if (decoded['foods'] is! List) {
        throw Exception('Food list is missing.');
      }

      final List<dynamic> rawFoods = decoded['foods'];

      // No recognizable food.
      if (rawFoods.isEmpty) {
        return {
          'foods': <Map<String, dynamic>>[],
          'total': {
            'calories': 0.0,
            'protein': 0.0,
            'carbs': 0.0,
            'fat': 0.0,
          },
        };
      }

      final List<Map<String, dynamic>> foods = [];

      double totalCalories = 0;
      double totalProtein = 0;
      double totalCarbs = 0;
      double totalFat = 0;

      // Validate every food and calculate totals in Flutter.
      for (final dynamic item in rawFoods) {
        if (item is! Map) {
          continue;
        }

        final Map<String, dynamic> food =
            Map<String, dynamic>.from(item);

        final String name =
            food['name']?.toString().trim() ?? '';

        if (name.isEmpty) {
          continue;
        }

        final double quantity =
            _readNumber(food['quantity_grams']);

        final double calories =
            _readNumber(food['calories']);

        final double protein =
            _readNumber(food['protein']);

        final double carbs =
            _readNumber(food['carbs']);

        final double fat =
            _readNumber(food['fat']);

        if (quantity <= 0 ||
            calories < 0 ||
            protein < 0 ||
            carbs < 0 ||
            fat < 0) {
          continue;
        }

        foods.add({
          'name': name,
          'quantity_grams': quantity,
          'calories': calories,
          'protein': protein,
          'carbs': carbs,
          'fat': fat,
        });

        totalCalories += calories;
        totalProtein += protein;
        totalCarbs += carbs;
        totalFat += fat;
      }

      return {
        'foods': foods,
        'total': {
          'calories': totalCalories,
          'protein': totalProtein,
          'carbs': totalCarbs,
          'fat': totalFat,
        },
      };
    } catch (e) {
      throw Exception('Food detection failed: $e');
    }
  }

  // Extract the JSON object from Gemini's response.
  String _extractJson(String response) {
    String cleaned = response
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    final int start = cleaned.indexOf('{');
    final int end = cleaned.lastIndexOf('}');

    if (start == -1 || end == -1 || end < start) {
      throw Exception('Gemini did not return valid JSON.');
    }

    cleaned = cleaned.substring(start, end + 1);

    return cleaned;
  }

  // Safely convert nutrition values into numbers.
  double _readNumber(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    final double? parsed =
        double.tryParse(value?.toString() ?? '');

    if (parsed == null || !parsed.isFinite) {
      throw Exception('Invalid nutritional value: $value');
    }

    return parsed;
  }
}

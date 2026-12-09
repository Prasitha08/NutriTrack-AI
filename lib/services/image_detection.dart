import 'dart:io';

import 'package:tflite_flutter/tflite_flutter.dart';

class ImageDetection {
  Interpreter? interpreter;

  Future<void> loadModel() async {
    interpreter = await Interpreter.fromAsset(
      "model/food_model.tflite",
    );
  }

  Future<Map<String, dynamic>> detectFood(
    File image,
  ) async {
    // TODO:
    // Image preprocessing
    // TensorFlow Lite inference

    return {
      "food": "Chicken Biryani",
      "confidence": 98.5,
      "calories": 650.0,
      "protein": 28.0,
      "carbs": 72.0,
      "fat": 22.0,
    };
  }
}
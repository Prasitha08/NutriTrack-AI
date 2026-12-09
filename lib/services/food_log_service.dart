
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/food_model.dart';

class FoodLogService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login to continue.');
    }

    return user.uid;
  }

  String getTodayDateKey() {
    final now = DateTime.now();

    final year = now.year.toString();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  CollectionReference<Map<String, dynamic>> get _foodLogs {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('food_logs');
  }

  // Add one food item to today's food log.
  Future<void> addFood({
    required FoodModel food,
    required String mealType,
    required double quantityGrams,
    required String source,
  }) async {
    if (quantityGrams <= 0) {
      throw Exception('Quantity must be greater than zero.');
    }

    final multiplier = quantityGrams / 100;

    await _foodLogs.add({
      'name': food.name,
      'mealType': mealType,
      'quantityGrams': quantityGrams,

      // USDA nutrition values are stored per 100 grams.
      'calories': food.calories * multiplier,
      'protein': food.protein * multiplier,
      'carbs': food.carbs * multiplier,
      'fat': food.fat * multiplier,
      'fiber': food.fiber * multiplier,

      'source': source,
      'dateKey': getTodayDateKey(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Listen to today's food records.
  Stream<QuerySnapshot<Map<String, dynamic>>> todayFoodLogsStream() {
    return _foodLogs
        .where('dateKey', isEqualTo: getTodayDateKey())
        .snapshots();
  }

  // Delete a food record.
  Future<void> deleteFood(String documentId) async {
    await _foodLogs.doc(documentId).delete();
  }
}

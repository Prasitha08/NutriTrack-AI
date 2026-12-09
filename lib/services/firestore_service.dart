import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/meal_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference get mealCollection => _firestore
      .collection("users")
      .doc(uid)
      .collection("meals");

  Future<void> addMeal(MealModel meal) async {
    await mealCollection.doc(meal.id).set(meal.toMap());
  }

  Stream<List<MealModel>> getMeals() {
    return mealCollection.snapshots().map(
      (snapshot) => snapshot.docs
          .map(
            (doc) => MealModel.fromMap(
              doc.data() as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }

  Future<void> deleteMeal(String id) async {
    await mealCollection.doc(id).delete();
  }

  Future<void> updateMeal(MealModel meal) async {
    await mealCollection.doc(meal.id).update(meal.toMap());
  }
}
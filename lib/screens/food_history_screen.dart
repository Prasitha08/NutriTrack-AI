import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/meal_model.dart';
import '../services/firestore_service.dart';

class FoodHistoryScreen extends StatelessWidget {
  const FoodHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Food History"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<List<MealModel>>(
        stream: firestoreService.getMeals(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("No food history available"),
            );
          }

          final meals = snapshot.data!;

          return ListView.builder(
            itemCount: meals.length,
            itemBuilder: (context, index) {
              final meal = meals[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(
                      Icons.restaurant,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(meal.foodName),
                  subtitle: Text(
                    DateFormat("dd MMM yyyy").format(meal.date),
                  ),
                  trailing: Text(
                    "${meal.calories.toStringAsFixed(0)} kcal",
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
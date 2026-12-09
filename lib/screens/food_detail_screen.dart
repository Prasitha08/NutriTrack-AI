import 'package:flutter/material.dart';

class FoodDetailScreen extends StatelessWidget {
  final String foodName;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  const FoodDetailScreen({
    super.key,
    required this.foodName,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Food Details"),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            const CircleAvatar(
              radius: 60,
              backgroundColor: Colors.green,
              child: Icon(
                Icons.restaurant,
                size: 60,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              foodName,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            Card(
              child: ListTile(
                leading: const Icon(Icons.local_fire_department,
                    color: Colors.orange),
                title: const Text("Calories"),
                trailing: Text("${calories.toStringAsFixed(0)} kcal"),
              ),
            ),

            Card(
              child: ListTile(
                leading:
                    const Icon(Icons.fitness_center, color: Colors.blue),
                title: const Text("Protein"),
                trailing: Text("${protein.toStringAsFixed(1)} g"),
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(Icons.rice_bowl, color: Colors.green),
                title: const Text("Carbohydrates"),
                trailing: Text("${carbs.toStringAsFixed(1)} g"),
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(Icons.opacity, color: Colors.red),
                title: const Text("Fat"),
                trailing: Text("${fat.toStringAsFixed(1)} g"),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Added to Today's Meal"),
                    ),
                  );
                },
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text(
                  "Add to Today's Meal",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            )

          ],
        ),
      ),
    );
  }
}
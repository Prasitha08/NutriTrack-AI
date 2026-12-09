import 'package:flutter/material.dart';

class FoodCard extends StatelessWidget {
  final String food;
  final String calories;

  const FoodCard({
    super.key,
    required this.food,
    required this.calories,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.restaurant, color: Colors.green),
        title: Text(food),
        trailing: Text(calories),
      ),
    );
  }
}
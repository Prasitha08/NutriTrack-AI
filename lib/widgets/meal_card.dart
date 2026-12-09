import 'package:flutter/material.dart';

class MealCard extends StatelessWidget {
  final String meal;
  final String food;
  final String calories;
  final Color color;

  const MealCard({
    super.key,
    required this.meal,
    required this.food,
    required this.calories,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: const Icon(
            Icons.restaurant,
            color: Colors.white,
          ),
        ),
        title: Text(meal),
        subtitle: Text(food),
        trailing: Text(calories),
      ),
    );
  }
}
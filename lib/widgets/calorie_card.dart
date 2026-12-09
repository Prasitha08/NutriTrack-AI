import 'package:flutter/material.dart';

class CalorieCard extends StatelessWidget {
  final int consumed;
  final int goal;

  const CalorieCard({
    super.key,
    required this.consumed,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    double progress = consumed / goal;

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Today's Calories",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            CircularProgressIndicator(
              value: progress > 1 ? 1 : progress,
              strokeWidth: 10,
              color: Colors.green,
            ),
            const SizedBox(height: 20),
            Text(
              "$consumed / $goal kcal",
              style: const TextStyle(fontSize: 18),
            )
          ],
        ),
      ),
    );
  }
}
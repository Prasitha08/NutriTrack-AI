import 'package:flutter/material.dart';

class DailyFoodScreen extends StatelessWidget {
  const DailyFoodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Food"),
        backgroundColor: Colors.green,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          mealCard(
            "Breakfast",
            "2 Idli + Sambar",
            "320 kcal",
            Colors.orange,
          ),

          mealCard(
            "Lunch",
            "Chicken Biryani",
            "650 kcal",
            Colors.green,
          ),

          mealCard(
            "Dinner",
            "Chapathi + Paneer",
            "480 kcal",
            Colors.blue,
          ),

          const SizedBox(height: 20),

          Card(
            color: Colors.green.shade100,
            child: const ListTile(
              title: Text(
                "Today's Total",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: Text(
                "1450 kcal",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget mealCard(
      String meal,
      String food,
      String calories,
      Color color,
      ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: const Icon(Icons.restaurant, color: Colors.white),
        ),
        title: Text(meal),
        subtitle: Text(food),
        trailing: Text(calories),
      ),
    );
  }
}
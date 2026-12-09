
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/food_log_service.dart';

const Color mealDarkGreen = Color(0xFF123D32);
const Color mealGreen = Color(0xFF21865A);
const Color mealMint = Color(0xFFE6F4EC);
const Color mealBackground = Color(0xFFF6FAF7);
const Color mealText = Color(0xFF263B32);
const Color mealGrey = Color(0xFF829087);

class MealPlanScreen extends StatelessWidget {
  MealPlanScreen({super.key});

  final FoodLogService foodLogService = FoodLogService();

  static const int targetCalories = 2000;

  static const List<Map<String, dynamic>> mealTypes = [
    {
      'title': 'Breakfast',
      'time': '7:30 AM',
      'icon': Icons.free_breakfast_rounded,
      'color': Color(0xFFEBA64B),
    },
    {
      'title': 'Lunch',
      'time': '1:00 PM',
      'icon': Icons.lunch_dining_rounded,
      'color': Color(0xFF21865A),
    },
    {
      'title': 'Dinner',
      'time': '8:00 PM',
      'icon': Icons.dinner_dining_rounded,
      'color': Color(0xFF668BC5),
    },
    {
      'title': 'Snacks',
      'time': 'Anytime',
      'icon': Icons.apple_rounded,
      'color': Color(0xFFE36B65),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mealBackground,
      appBar: AppBar(
        backgroundColor: mealDarkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Today's Meal Plan",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: foodLogService.todayFoodLogsStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load meals.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: mealGreen),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          double totalCalories = 0;
          double totalProtein = 0;
          double totalCarbs = 0;
          double totalFat = 0;
          double totalFiber = 0;

          for (final doc in documents) {
            final data = doc.data();

            totalCalories +=
                (data['calories'] as num?)?.toDouble() ?? 0;
            totalProtein +=
                (data['protein'] as num?)?.toDouble() ?? 0;
            totalCarbs +=
                (data['carbs'] as num?)?.toDouble() ?? 0;
            totalFat +=
                (data['fat'] as num?)?.toDouble() ?? 0;
            totalFiber +=
                (data['fiber'] as num?)?.toDouble() ?? 0;
          }

          final progress =
              (totalCalories / targetCalories).clamp(0.0, 1.0);

          return LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 750;

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 35 : 18,
                  vertical: 24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 22),

                        _buildCalorieCard(
                          totalCalories,
                          progress,
                        ),

                        const SizedBox(height: 18),

                        _buildNutritionCard(
                          totalProtein,
                          totalCarbs,
                          totalFat,
                          totalFiber,
                        ),

                        const SizedBox(height: 30),

                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Your Daily Meals',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: mealText,
                              ),
                            ),
                            Text(
                              '${documents.length} foods',
                              style: const TextStyle(
                                color: mealGrey,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        if (documents.isEmpty)
                          _buildEmptyState()
                        else
                          ...mealTypes.map((meal) {
                            final mealName = meal['title'] as String;

                            final mealDocuments = documents.where((doc) {
                              final data = doc.data();
                              final savedMeal =
                                  (data['mealType'] ?? 'Snacks').toString();

                              return savedMeal.toLowerCase() ==
                                  mealName.toLowerCase();
                            }).toList();

                            final mealCalories = mealDocuments.fold<double>(
                              0,
                              (sum, doc) {
                                return sum +
                                    ((doc.data()['calories'] as num?)
                                            ?.toDouble() ??
                                        0);
                              },
                            );

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _buildMealSection(
                                context,
                                meal,
                                mealDocuments,
                                mealCalories,
                                isWide,
                              ),
                            );
                          }),

                        const SizedBox(height: 20),
                        _buildTipCard(),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Eat Healthy, Live Better 🌿',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: mealDarkGreen,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Your meals and nutrition are updated automatically.',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildCalorieCard(double calories, double progress) {
    final remaining = targetCalories - calories;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF164D3C),
            Color(0xFF23865A),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: mealGreen.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                color: Color(0xFFFFC56D),
                size: 28,
              ),
              SizedBox(width: 10),
              Text(
                'Daily Calorie Goal',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                calories.toStringAsFixed(0),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 7, left: 5),
                child: Text(
                  'kcal consumed',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '$targetCalories kcal',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 11,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFFFD27A),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            remaining >= 0
                ? '${remaining.toStringAsFixed(0)} kcal remaining'
                : '${remaining.abs().toStringAsFixed(0)} kcal above your goal',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionCard(
    double protein,
    double carbs,
    double fat,
    double fiber,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8F0EA)),
      ),
      child: Row(
        children: [
          _nutritionItem('Protein', protein, Colors.blue),
          _nutritionItem('Carbs', carbs, Colors.orange),
          _nutritionItem('Fat', fat, Colors.redAccent),
          _nutritionItem('Fiber', fiber, mealGreen),
        ],
      ),
    );
  }

  Widget _nutritionItem(String title, double value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '${value.toStringAsFixed(1)} g',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: mealGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealSection(
    BuildContext context,
    Map<String, dynamic> meal,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> foods,
    double calories,
    bool isWide,
  ) {
    final color = meal['color'] as Color;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFE8F0EA)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  meal['icon'] as IconData,
                  color: color,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal['title'] as String,
                      style: const TextStyle(
                        color: mealDarkGreen,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      meal['time'] as String,
                      style: const TextStyle(
                        color: mealGrey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${calories.toStringAsFixed(0)} kcal',
                style: const TextStyle(
                  color: mealGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (foods.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: mealBackground,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Text(
                'No foods added yet. Add food from Search.',
                style: TextStyle(
                  color: mealGrey,
                  fontSize: 12,
                ),
              ),
            )
          else
            ...foods.map((doc) {
              final data = doc.data();
              final name =
                  (data['name'] ?? data['foodName'] ?? 'Food').toString();
              final quantity =
                  (data['quantityGrams'] as num?)?.toDouble() ??
                  (data['quantity_grams'] as num?)?.toDouble() ??
                  100;
              final itemCalories =
                  (data['calories'] as num?)?.toDouble() ?? 0;

              return Container(
                margin: const EdgeInsets.only(bottom: 9),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: mealBackground,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.restaurant_rounded,
                      color: mealGreen,
                      size: 19,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              color: mealText,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${quantity.toStringAsFixed(0)} g',
                            style: const TextStyle(
                              color: mealGrey,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${itemCalories.toStringAsFixed(0)} kcal',
                      style: const TextStyle(
                        color: mealGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove food',
                      visualDensity: VisualDensity.compact,
                      onPressed: () async {
                        try {
                          await foodLogService.deleteFood(doc.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Food removed successfully'),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        }
                      },
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.restaurant_menu_rounded,
            color: mealGreen,
            size: 45,
          ),
          SizedBox(height: 12),
          Text(
            'No meals added today',
            style: TextStyle(
              color: mealDarkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Search for food, enter the quantity and add it to your meal.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: mealGrey,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: mealMint,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFD4EBDD)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.tips_and_updates_rounded,
            color: mealGreen,
            size: 28,
          ),
          SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Today's Healthy Tip",
                  style: TextStyle(
                    color: mealDarkGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Stay hydrated throughout the day and include fresh vegetables in your meals. Eat slowly and maintain a balanced diet.',
                  style: TextStyle(
                    color: Color(0xFF526A5D),
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

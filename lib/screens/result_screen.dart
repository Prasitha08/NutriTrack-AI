
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

const Color resultDarkGreen = Color(0xFF145C42);
const Color resultGreen = Color(0xFF239B68);
const Color resultMint = Color(0xFFE8F5EC);
const Color resultBackground = Color(0xFFF5F9F4);
const Color resultText = Color(0xFF19352A);

class ResultScreen extends StatelessWidget {
  final List<dynamic> foods;
  final Map<String, dynamic> total;

  const ResultScreen({
    super.key,
    required this.foods,
    required this.total,
  });

  double _number(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  String _format(dynamic value) {
    final number = _number(value);
    return number % 1 == 0
        ? number.toInt().toString()
        : number.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: resultBackground,
      appBar: AppBar(
        backgroundColor: resultBackground,
        foregroundColor: resultDarkGreen,
        elevation: 0,
        title: const Text(
          'Nutrition Results',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: resultDarkGreen,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 850;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1150),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _heading(),
                    const SizedBox(height: 22),

                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _calorieCard(),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            flex: 5,
                            child: _macroSection(),
                          ),
                        ],
                      )
                    else ...[
                      _calorieCard(),
                      const SizedBox(height: 20),
                      _macroSection(),
                    ],

                    const SizedBox(height: 30),

                    _sectionHeading(
                      'Detected Food Items',
                      '${foods.length} items identified by AI',
                    ),

                    const SizedBox(height: 15),

                    if (foods.isEmpty)
                      _emptyFoodCard()
                    else
                      ...foods.asMap().entries.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 13),
                          child: _foodCard(
                            entry.value,
                            entry.key + 1,
                          ),
                        ),
                      ),

                    const SizedBox(height: 20),
                    _disclaimer(),
                    const SizedBox(height: 25),

                    SaveMealButton(
                      foods: foods,
                      total: total,
                    ),

                    const SizedBox(height: 15),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.camera_alt_rounded),
                        label: const Text(
                          'Scan Another Meal',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: resultDarkGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _heading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your Meal Analysis ✨',
          style: TextStyle(
            color: resultDarkGreen,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Here is the nutritional breakdown of your meal.',
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _calorieCard() {
    final calories = _number(total['calories']);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [resultDarkGreen, resultGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: resultDarkGreen.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                color: Color(0xFFFFD180),
                size: 25,
              ),
              SizedBox(width: 8),
              Text(
                'TOTAL CALORIES',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            width: 165,
            height: 165,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.65),
                width: 7,
              ),
              color: Colors.white.withOpacity(0.10),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _format(calories),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Kcal',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '${foods.length} food items detected',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _macroSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nutrition Breakdown',
          style: TextStyle(
            color: resultText,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.45,
          children: [
            _macroCard(
              'Protein',
              total['protein'],
              'g',
              Icons.fitness_center_rounded,
              const Color(0xFFE5F4E8),
              resultDarkGreen,
            ),
            _macroCard(
              'Carbs',
              total['carbs'],
              'g',
              Icons.grain_rounded,
              const Color(0xFFFFF1D9),
              const Color(0xFFD99422),
            ),
            _macroCard(
              'Fat',
              total['fat'],
              'g',
              Icons.water_drop_rounded,
              const Color(0xFFFFE9E5),
              const Color(0xFFE27C62),
            ),
            _macroCard(
              'Energy',
              total['calories'],
              'kcal',
              Icons.bolt_rounded,
              const Color(0xFFE8EDFA),
              const Color(0xFF627BB9),
            ),
          ],
        ),
      ],
    );
  }

  Widget _macroCard(
    String title,
    dynamic value,
    String unit,
    IconData icon,
    Color background,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          Text(
            '${_format(value)} $unit',
            style: const TextStyle(
              color: resultText,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: resultDarkGreen,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _foodCard(dynamic food, int index) {
    final item = Map<String, dynamic>.from(food as Map);

    final name = item['name']?.toString() ?? 'Food item';
    final quantity = item['quantity_grams'];
    final calories = item['calories'];

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 49,
                height: 49,
                decoration: BoxDecoration(
                  color: resultMint,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Center(
                  child: Text(
                    '$index',
                    style: const TextStyle(
                      color: resultDarkGreen,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: resultText,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${_format(quantity)} g estimated quantity',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _format(calories),
                    style: const TextStyle(
                      color: resultGreen,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'kcal',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1),
          ),
          Row(
            children: [
              Expanded(
                child: _smallNutrition('Protein', item['protein']),
              ),
              Expanded(
                child: _smallNutrition('Carbs', item['carbs']),
              ),
              Expanded(
                child: _smallNutrition('Fat', item['fat']),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _smallNutrition(String title, dynamic value) {
    return Column(
      children: [
        Text(
          '${_format(value)} g',
          style: const TextStyle(
            color: resultDarkGreen,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _emptyFoodCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Text(
        'No food items were identified in this image.',
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _disclaimer() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: resultMint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: resultDarkGreen,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Nutrition values are AI-generated estimates. '
              'Actual calories and nutrients may vary depending '
              'on ingredients and portion sizes.',
              style: TextStyle(
                color: resultDarkGreen,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// SAVE AI-DETECTED FOOD ITEMS TO FIRESTORE

class SaveMealButton extends StatefulWidget {
  final List<dynamic> foods;
  final Map<String, dynamic> total;

  const SaveMealButton({
    super.key,
    required this.foods,
    required this.total,
  });

  @override
  State<SaveMealButton> createState() => _SaveMealButtonState();
}

class _SaveMealButtonState extends State<SaveMealButton> {
  bool isSaving = false;
  bool isSaved = false;

  String selectedMeal = 'Lunch';

  final List<String> mealTypes = [
    'Breakfast',
    'Lunch',
    'Brunch',
    'Dinner',
  ];

  double _number(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  String _dateKey() {
    final now = DateTime.now();
    return '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _showSaveDialog() async {
    if (widget.foods.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No detected foods available to save.'),
        ),
      );
      return;
    }

    String meal = selectedMeal;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: const Text(
                'Add to Food Log',
                style: TextStyle(
                  color: resultDarkGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${widget.foods.length} detected food items will be added.',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Select your meal',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: meal,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(
                        Icons.restaurant_menu_rounded,
                        color: resultGreen,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    items: mealTypes.map((type) {
                      return DropdownMenuItem<String>(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          meal = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: resultMint,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_fire_department_rounded,
                          color: resultDarkGreen,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${_number(widget.total['calories']).toStringAsFixed(0)} kcal will be added',
                            style: const TextStyle(
                              color: resultDarkGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    selectedMeal = meal;
                    Navigator.pop(dialogContext, true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: resultDarkGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Confirm & Add'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true && mounted) {
      await _saveFoods(selectedMeal);
    }
  }

  Future<void> _saveFoods(String mealType) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login first.'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final collection = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('food_logs');

      final batch = FirebaseFirestore.instance.batch();

      for (final food in widget.foods) {
        final item = Map<String, dynamic>.from(food as Map);

        final name = item['name']?.toString() ?? 'Unknown food';

        final quantity = _number(item['quantity_grams']);

        if (quantity <= 0) {
          throw Exception(
            'Invalid quantity for $name. Please scan the food again.',
          );
        }

        final document = collection.doc();

        batch.set(document, {
          'name': name,
          'mealType': mealType,
          'quantityGrams': quantity,
          'calories': _number(item['calories']),
          'protein': _number(item['protein']),
          'carbs': _number(item['carbs']),
          'fat': _number(item['fat']),
          'fiber': _number(item['fiber']),
          'source': 'ai_scan',
          'dateKey': _dateKey(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();

      if (!mounted) return;

      setState(() {
        isSaving = false;
        isSaved = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${widget.foods.length} food items added to $mealType!',
          ),
          backgroundColor: resultDarkGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save meal: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: (isSaving || isSaved) ? null : _showSaveDialog,
        icon: Icon(
          isSaved ? Icons.check_circle : Icons.add_circle_outline,
        ),
        label: Text(
          isSaving
              ? 'Saving Foods...'
              : isSaved
                  ? 'Added to Food Log'
                  : 'Add to Food Log',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: resultGreen,
          foregroundColor: Colors.white,
          disabledBackgroundColor: resultGreen.withOpacity(0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

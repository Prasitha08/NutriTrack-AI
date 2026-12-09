
import 'package:flutter/material.dart';

import '../models/food_model.dart';
import '../services/nutrition_api.dart';
import '../services/food_log_service.dart';

const Color searchDarkGreen = Color(0xFF145C42);
const Color searchGreen = Color(0xFF239B68);
const Color searchMint = Color(0xFFE8F5EC);
const Color searchBackground = Color(0xFFF5F9F4);

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController =
      TextEditingController();

  final NutritionService nutritionService = NutritionService();
  final FoodLogService foodLogService = FoodLogService();

  List<FoodModel> foods = [];

  bool loading = false;
  bool hasSearched = false;
  String? errorMessage;
  String selectedCategory = 'All';

  final Set<String> addingFoods = {};

  final List<String> categories = [
    'All',
    'Breakfast',
    'Lunch',
    'Dinner',
    'Fruits',
    'Snacks',
  ];

  Future<void> searchFood() async {
    final query = searchController.text.trim();

    if (query.isEmpty || loading) return;

    setState(() {
      loading = true;
      hasSearched = true;
      errorMessage = null;
      foods = [];
    });

    try {
      final results = await nutritionService.searchFood(query);

      if (!mounted) return;

      setState(() {
        foods = results;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = 'Unable to search food. Please try again.';
      });

      debugPrint('Food search error: $e');
    }
  }

  // Show quantity and meal selection dialog.
  Future<Map<String, dynamic>?> _showAddFoodDialog(
    FoodModel food,
  ) async {
    final quantityController =
        TextEditingController(text: '100');

    String selectedMeal = 'Breakfast';
    String? dialogError;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final quantity =
                double.tryParse(quantityController.text.trim()) ?? 0;

            final estimatedCalories =
                food.calories * quantity / 100;

            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: const Text(
                'Add Food to Meal',
                style: TextStyle(
                  color: searchDarkGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 360,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        food.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: searchGreen,
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Quantity (grams)',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: searchDarkGreen,
                        ),
                      ),

                      const SizedBox(height: 9),

                      TextField(
                        controller: quantityController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) {
                          setDialogState(() {
                            dialogError = null;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Enter quantity',
                          suffixText: 'g',
                          prefixIcon: const Icon(
                            Icons.scale_rounded,
                            color: searchGreen,
                          ),
                          filled: true,
                          fillColor: searchBackground,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: BorderSide(
                              color: Colors.grey.shade200,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Select Meal',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: searchDarkGreen,
                        ),
                      ),

                      const SizedBox(height: 9),

                      DropdownButtonFormField<String>(
                        initialValue: selectedMeal,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.restaurant_menu_rounded,
                            color: searchGreen,
                          ),
                          filled: true,
                          fillColor: searchBackground,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Breakfast',
                            child: Text('Breakfast'),
                          ),
                          DropdownMenuItem(
                            value: 'Lunch',
                            child: Text('Lunch'),
                          ),
                          DropdownMenuItem(
                            value: 'Dinner',
                            child: Text('Dinner'),
                          ),
                          DropdownMenuItem(
                            value: 'Snacks',
                            child: Text('Snacks'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              selectedMeal = value;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 18),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: searchMint,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Estimated Calories',
                              style: TextStyle(
                                color: searchDarkGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${estimatedCalories.toStringAsFixed(1)} kcal',
                              style: const TextStyle(
                                color: searchGreen,
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'Based on the entered quantity',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (dialogError != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          dialogError!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: searchDarkGreen,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final enteredQuantity =
                        double.tryParse(
                          quantityController.text.trim(),
                        );

                    if (enteredQuantity == null ||
                        enteredQuantity <= 0) {
                      setDialogState(() {
                        dialogError =
                            'Please enter a valid quantity greater than 0.';
                      });
                      return;
                    }

                    Navigator.pop(
                      dialogContext,
                      {
                        'quantity': enteredQuantity,
                        'meal': selectedMeal,
                      },
                    );
                  },
                  child: const Text('Add to Meal'),
                ),
              ],
            );
          },
        );
      },
    );

    quantityController.dispose();

    return result;
  }

  // Save selected food through the shared Firestore service.
  Future<void> addFood(FoodModel food) async {
    if (addingFoods.contains(food.name)) return;

    setState(() {
      addingFoods.add(food.name);
    });

    try {
      final selection = await _showAddFoodDialog(food);

      if (!mounted || selection == null) return;

      final quantity = selection['quantity'] as double;
      final meal = selection['meal'] as String;

      await foodLogService.addFood(
        food: food,
        mealType: meal,
        quantityGrams: quantity,
        source: 'search',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${food.name} added to $meal successfully!',
          ),
          backgroundColor: searchDarkGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to add food: $e'),
          backgroundColor: Colors.red,
        ),
      );

      debugPrint('Add food error: $e');
    } finally {
      if (mounted) {
        setState(() {
          addingFoods.remove(food.name);
        });
      }
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: searchBackground,
      appBar: AppBar(
        backgroundColor: searchBackground,
        foregroundColor: searchDarkGreen,
        elevation: 0,
        title: const Text(
          'Food Explorer',
          style: TextStyle(
            color: searchDarkGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 850;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1150),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    _buildHeader(),
                    const SizedBox(height: 20),
                    _buildSearchBar(),
                    const SizedBox(height: 22),
                    _buildCategories(),
                    const SizedBox(height: 22),
                    _buildResultHeader(),
                    const SizedBox(height: 13),
                    Expanded(
                      child: _buildResults(isWide),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [searchDarkGreen, searchGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Eat Better, Live Better 🌿',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Discover calories and nutrition details '
                  'of your favourite foods.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const Icon(
            Icons.eco_rounded,
            size: 65,
            color: Color(0xFFB9F6CA),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: searchController,
        textInputAction: TextInputAction.search,
        onChanged: (_) {
          setState(() {});
        },
        onSubmitted: (_) => searchFood(),
        decoration: InputDecoration(
          hintText: 'Search rice, dosa, apple...',
          hintStyle: TextStyle(
            color: Colors.grey.shade500,
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: searchGreen,
          ),
          suffixIcon: IconButton(
            onPressed: () {
              if (searchController.text.isNotEmpty) {
                searchController.clear();
                setState(() {
                  foods = [];
                  hasSearched = false;
                  errorMessage = null;
                });
              } else {
                searchFood();
              }
            },
            icon: Icon(
              searchController.text.isEmpty
                  ? Icons.arrow_forward_rounded
                  : Icons.close_rounded,
              color: searchGreen,
            ),
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: BorderSide(
              color: Colors.grey.shade100,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: const BorderSide(
              color: searchGreen,
              width: 1.5,
            ),
          ),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 17),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Food Categories',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: searchDarkGreen,
          ),
        ),
        const SizedBox(height: 13),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories.map((category) {
              final selected = selectedCategory == category;

              return Padding(
                padding: const EdgeInsets.only(right: 9),
                child: ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) {
                    setState(() {
                      selectedCategory = category;
                    });
                  },
                  backgroundColor: Colors.white,
                  selectedColor: searchDarkGreen,
                  labelStyle: TextStyle(
                    color: selected
                        ? Colors.white
                        : searchDarkGreen,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                    side: BorderSide(
                      color: selected
                          ? searchDarkGreen
                          : Colors.grey.shade200,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildResultHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Food Nutrition',
          style: TextStyle(
            color: searchDarkGreen,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (hasSearched && !loading)
          Text(
            '${foods.length} results',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
      ],
    );
  }

  Widget _buildResults(bool isWide) {
    if (loading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: searchGreen),
            SizedBox(height: 15),
            Text(
              'Finding food nutrition...',
              style: TextStyle(color: searchDarkGreen),
            ),
          ],
        ),
      );
    }

    if (errorMessage != null) {
      return _emptyState(
        Icons.error_outline_rounded,
        errorMessage!,
      );
    }

    if (!hasSearched) {
      return _emptyState(
        Icons.restaurant_menu_rounded,
        'Search for your favourite food to discover its nutrition.',
      );
    }

    if (foods.isEmpty) {
      return _emptyState(
        Icons.search_off_rounded,
        'No food results found. Try another food name.',
      );
    }

    if (isWide) {
      return GridView.builder(
        padding: const EdgeInsets.only(bottom: 20),
        gridDelegate:
            const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 390,
          mainAxisExtent: 195,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
        ),
        itemCount: foods.length,
        itemBuilder: (context, index) {
          return _foodCard(foods[index]);
        },
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: foods.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child: _foodCard(foods[index]),
        );
      },
    );
  }

  Widget _foodCard(FoodModel food) {
    final isAdding = addingFoods.contains(food.name);

    return Container(
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: searchMint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.restaurant_rounded,
                  color: searchDarkGreen,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  food.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: searchDarkGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Add food',
                onPressed: isAdding ? null : () => addFood(food),
                icon: isAdding
                    ? const SizedBox(
                        width: 23,
                        height: 23,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: searchGreen,
                        ),
                      )
                    : const Icon(
                        Icons.add_circle_rounded,
                        color: searchGreen,
                        size: 29,
                      ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                color: Color(0xFFE49A35),
                size: 19,
              ),
              const SizedBox(width: 6),
              Text(
                '${food.calories.toStringAsFixed(1)} kcal / 100g',
                style: const TextStyle(
                  color: searchDarkGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _macroLabel('P', food.protein, const Color(0xFF239B68)),
              const SizedBox(width: 10),
              _macroLabel('C', food.carbs, const Color(0xFFD99422)),
              const SizedBox(width: 10),
              _macroLabel('F', food.fat, const Color(0xFFE27C62)),
              const SizedBox(width: 10),
              _macroLabel('Fiber', food.fiber, Colors.blue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _macroLabel(String label, double value, Color color) {
    return Expanded(
      child: Row(
        children: [
          CircleAvatar(
            radius: 10,
            backgroundColor: color.withOpacity(0.12),
            child: Text(
              label == 'Fiber' ? 'Fi' : label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 9,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '${value.toStringAsFixed(1)}g',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: searchDarkGreen,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(IconData icon, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(23),
              decoration: const BoxDecoration(
                color: searchMint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 42,
                color: searchGreen,
              ),
            ),
            const SizedBox(height: 17),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

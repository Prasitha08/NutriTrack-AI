import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'bmi_calculator_screen.dart';
import 'search_screen.dart';
import 'meal_plan_screen.dart';
import 'profile_screen.dart';
import 'camera_screen.dart';
import 'water_tracker_screen.dart';
import 'chatbot_screen.dart';
import 'login_screen.dart';
import '../widgets/water_tracker_summary.dart';
import '../services/food_log_service.dart';
import '../services/daily_recommendation_service.dart';

const Color darkGreen = Color(0xFF145C42);
const Color primaryGreen = Color(0xFF239B68);
const Color lightGreen = Color(0xFFE8F5EC);
const Color pageBackground = Color(0xFFF5F9F4);
const Color textDark = Color(0xFF19352A);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final FoodLogService foodLogService = FoodLogService();

  final DailyRecommendationService recommendationService =
      DailyRecommendationService();

  final int goal = 2000;

  late AnimationController _controller;
  late Animation<double> _progressAnimation;

  double calories = 0;
  double protein = 0;
  double carbs = 0;
  double fat = 0;
  double fiber = 0;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _progressAnimation = Tween<double>(
      begin: 0,
      end: 0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  void _updateNutrition(
    double newCalories,
    double newProtein,
    double newCarbs,
    double newFat,
    double newFiber,
  ) {
    final newProgress = (newCalories / goal).clamp(0.0, 1.0);

    calories = newCalories;
    protein = newProtein;
    carbs = newCarbs;
    fat = newFat;
    fiber = newFiber;

    _progressAnimation = Tween<double>(
      begin: _progressAnimation.value,
      end: newProgress,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _controller
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _openProfile() {
    _openScreen(const ProfileScreen());
  }

  // LOGOUT FUNCTION

  Future<void> _logout() async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: foodLogService.todayFoodLogsStream(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          double totalCalories = 0;
          double totalProtein = 0;
          double totalCarbs = 0;
          double totalFat = 0;
          double totalFiber = 0;

          for (final doc in snapshot.data!.docs) {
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

          if (totalCalories != calories ||
              totalProtein != protein ||
              totalCarbs != carbs ||
              totalFat != fat ||
              totalFiber != fiber) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _updateNutrition(
                    totalCalories,
                    totalProtein,
                    totalCarbs,
                    totalFat,
                    totalFiber,
                  );
                });
              }
            });
          }
        }

        return Scaffold(
          backgroundColor: pageBackground,
          drawer: _buildDrawer(),

          appBar: AppBar(
            elevation: 0,
            backgroundColor: pageBackground,
            foregroundColor: darkGreen,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: darkGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.eco_rounded,
                    color: Colors.white,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'NutriTrack',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                    fontSize: 21,
                  ),
                ),
                const Text(
                  ' AI',
                  style: TextStyle(
                    color: primaryGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                onPressed: () => _openScreen(const SearchScreen()),
                icon: const Icon(Icons.search_rounded),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(right: 15),
                child: IconButton(
                  onPressed: _openProfile,
                  tooltip: 'My Profile',
                  icon: const CircleAvatar(
                    backgroundColor: lightGreen,
                    child: Icon(
                      Icons.person_rounded,
                      color: darkGreen,
                    ),
                  ),
                ),
              ),
            ],
          ),

          body: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final isDesktop = width >= 950;
              final isTablet = width >= 600 && width < 950;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1250),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 30 : 18,
                      vertical: 18,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildWelcomeHeader(),

                        const SizedBox(height: 25),

                        if (isDesktop)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: _buildCalorieCard(),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                flex: 4,
                                child: _buildNutritionSection(
                                  isDesktop: true,
                                ),
                              ),
                            ],
                          )
                        else ...[
                          _buildCalorieCard(),
                          const SizedBox(height: 22),
                          _buildNutritionSection(
                            isDesktop: false,
                          ),
                        ],

                        const SizedBox(height: 22),
                        const WaterTrackerSummary(),

                        const SizedBox(height: 32),

                        _buildSectionTitle(
                          'Quick Actions',
                          'Choose your next step',
                        ),

                        const SizedBox(height: 15),

                        _buildQuickActions(
                          isDesktop: isDesktop,
                          isTablet: isTablet,
                        ),

                        const SizedBox(height: 32),

                        _buildScannerBanner(),

                        const SizedBox(height: 32),

                        _buildSectionTitle(
                          "Today's Recommendations",
                          'Healthy choices selected for your day',
                        ),

                        const SizedBox(height: 15),

                        _buildMealRecommendations(
                          isDesktop: isDesktop,
                        ),

                        const SizedBox(height: 25),

                        Center(
                          child: Text(
                            'Eat Smart. Stay Healthy. 💚',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: darkGreen,
            foregroundColor: Colors.white,
            elevation: 5,
            onPressed: () => _openScreen(const CameraScreen()),
            icon: const Icon(Icons.camera_alt_rounded),
            label: const Text(
              'AI Scan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }

  // DRAWER

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            height: 175,
            padding: const EdgeInsets.all(22),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [darkGreen, primaryGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.eco_rounded,
                  color: Colors.white,
                  size: 38,
                ),
                SizedBox(height: 12),
                Text(
                  'NutriTrack AI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Your personal nutrition companion',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          _drawerItem(
            Icons.home_rounded,
            'Home',
            () => Navigator.pop(context),
          ),

          _drawerItem(
            Icons.search_rounded,
            'Search Food',
            () {
              Navigator.pop(context);
              _openScreen(const SearchScreen());
            },
          ),

          _drawerItem(
            Icons.restaurant_menu_rounded,
            'Meal Plan',
            () {
              Navigator.pop(context);
              _openScreen(MealPlanScreen());
            },
          ),

          _drawerItem(
            Icons.water_drop_rounded,
            'Water Tracker',
            () {
              Navigator.pop(context);
              _openScreen(const WaterTrackerScreen());
            },
          ),

          _drawerItem(
            Icons.smart_toy_rounded,
            'AI Nutrition Chat',
            () {
              Navigator.pop(context);
              _openScreen(const ChatbotScreen());
            },
          ),
          _drawerItem(
            Icons.monitor_weight_rounded,
            'BMI Calculator',
            () {
              Navigator.pop(context);
              _openScreen(const BmiCalculatorScreen());
            },
          ),
          _drawerItem(
            Icons.person_rounded,
            'Profile',
            () {
              Navigator.pop(context);
              _openProfile();
            },
          ),

          const Divider(),

          _drawerItem(
            Icons.logout_rounded,
            'Logout',
            _logout,
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: darkGreen),
      title: Text(
        title,
        style: const TextStyle(
          color: textDark,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }

  // WELCOME HEADER

  Widget _buildWelcomeHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Hello, Welcome! 👋',
                style: TextStyle(
                  color: textDark,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Let’s make today a healthier day.',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: lightGreen,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.spa_rounded,
            color: primaryGreen,
            size: 28,
          ),
        ),
      ],
    );
  }

  // CALORIE CARD

  Widget _buildCalorieCard() {
    final remaining =
        (goal - calories).clamp(0.0, goal.toDouble());

    return Container(
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [darkGreen, primaryGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(27),
        boxShadow: [
          BoxShadow(
            color: darkGreen.withOpacity(0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Today's Calories",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(
                Icons.local_fire_department_rounded,
                color: Color(0xFFFFD180),
                size: 28,
              ),
            ],
          ),

          const SizedBox(height: 22),

          Center(
            child: AnimatedBuilder(
              animation: _progressAnimation,
              builder: (context, child) {
                return SizedBox(
                  width: 175,
                  height: 175,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: _progressAnimation.value,
                          strokeWidth: 13,
                          strokeCap: StrokeCap.round,
                          backgroundColor: Colors.white24,
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(
                            Color(0xFFB9F6CA),
                          ),
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            color: Color(0xFFFFD180),
                            size: 27,
                          ),
                          Text(
                            calories.toStringAsFixed(0),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 35,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Kcal consumed',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            'of $goal kcal',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Remaining calories',
                  style: TextStyle(color: Colors.white),
                ),
                Text(
                  '${remaining.toStringAsFixed(0)} kcal',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // NUTRITION SUMMARY

  Widget _buildNutritionSection({
    required bool isDesktop,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nutrition Overview',
          style: TextStyle(
            color: textDark,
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
          childAspectRatio: isDesktop ? 1.35 : 1.55,
          children: [
            _nutritionCard(
              'Protein',
              '${protein.toStringAsFixed(1)} g',
              Icons.fitness_center_rounded,
              const Color(0xFFE5F4E8),
              darkGreen,
            ),
            _nutritionCard(
              'Carbs',
              '${carbs.toStringAsFixed(1)} g',
              Icons.grain_rounded,
              const Color(0xFFFFF1D9),
              const Color(0xFFD99422),
            ),
            _nutritionCard(
              'Fat',
              '${fat.toStringAsFixed(1)} g',
              Icons.water_drop_rounded,
              const Color(0xFFFFE9E5),
              const Color(0xFFE27C62),
            ),
            _nutritionCard(
              'Fiber',
              '${fiber.toStringAsFixed(1)} g',
              Icons.eco_rounded,
              const Color(0xFFE6EFFD),
              const Color(0xFF5385CB),
            ),
          ],
        ),
      ],
    );
  }

  Widget _nutritionCard(
    String title,
    String amount,
    IconData icon,
    Color background,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 20,
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // SECTION TITLE

  Widget _buildSectionTitle(
    String title,
    String subtitle,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: textDark,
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

  // QUICK ACTIONS

  Widget _buildQuickActions({
    required bool isDesktop,
    required bool isTablet,
  }) {
    final cardWidth = isDesktop
        ? 270.0
        : isTablet
            ? 230.0
            : double.infinity;

    return Wrap(
      spacing: 15,
      runSpacing: 15,
      children: [
        SizedBox(
          width: cardWidth,
          child: _actionCard(
            'Search Food',
            'Find food nutrition details',
            Icons.search_rounded,
            const Color(0xFFE5F4E8),
            darkGreen,
            () => _openScreen(const SearchScreen()),
          ),
        ),
        SizedBox(
          width: cardWidth,
          child: _actionCard(
            'Meal Planner',
            'Plan your healthy meals',
            Icons.restaurant_menu_rounded,
            const Color(0xFFFFF1D9),
            const Color(0xFFD99422),
            () => _openScreen(MealPlanScreen()),
          ),
        ),
      ],
    );
  }

  Widget _actionCard(
    String title,
    String subtitle,
    IconData icon,
    Color background,
    Color iconColor,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(21),
      child: Container(
        padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.035),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 26,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: textDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: primaryGreen,
            ),
          ],
        ),
      ),
    );
  }

  // AI SCANNER BANNER

  Widget _buildScannerBanner() {
    return InkWell(
      onTap: () => _openScreen(const CameraScreen()),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0xFFE4F4E8),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AI FOOD SCANNER',
                    style: TextStyle(
                      color: primaryGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Know what is\non your plate!',
                    style: TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 21,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: darkGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Scan Your Meal  →',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 95,
              height: 95,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: darkGreen.withOpacity(0.10),
                    blurRadius: 15,
                  ),
                ],
              ),
              child: const Icon(
                Icons.document_scanner_rounded,
                color: primaryGreen,
                size: 48,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // DAILY FOOD RECOMMENDATIONS

  Widget _buildMealRecommendations({
    required bool isDesktop,
  }) {
    final recommendations =
        recommendationService.getTodayRecommendations();

    if (isDesktop) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: recommendations.length,
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          childAspectRatio: 2.0,
        ),
        itemBuilder: (context, index) {
          return _recommendationCard(recommendations[index]);
        },
      );
    }

    return Column(
      children: recommendations.map((recommendation) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child: _recommendationCard(recommendation),
        );
      }).toList(),
    );
  }

  Widget _recommendationCard(
    DailyRecommendation recommendation,
  ) {
    final meal = recommendation.mealType;

    final Color cardColor;
    final Color iconColor;
    final IconData icon;

    switch (meal) {
      case 'Breakfast':
        cardColor = const Color(0xFFFFF0D6);
        iconColor = const Color(0xFFE2A13B);
        icon = Icons.wb_sunny_rounded;
        break;

      case 'Lunch':
        cardColor = const Color(0xFFE5F4E8);
        iconColor = darkGreen;
        icon = Icons.lunch_dining_rounded;
        break;

      case 'Dinner':
        cardColor = const Color(0xFFE8EDFA);
        iconColor = const Color(0xFF627BB9);
        icon = Icons.nightlight_round;
        break;

      default:
        cardColor = const Color(0xFFFFE9E5);
        iconColor = const Color(0xFFE27C62);
        icon = Icons.apple_rounded;
    }

    final estimatedCalories =
        recommendation.food.calories *
            recommendation.quantityGrams /
            100;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  recommendation.food.name,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  recommendation.description,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  '${estimatedCalories.toStringAsFixed(0)} kcal • '
                  '${recommendation.quantityGrams.toStringAsFixed(0)} g',
                  style: const TextStyle(
                    color: primaryGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () => _addRecommendation(recommendation),
            style: ElevatedButton.styleFrom(
              backgroundColor: darkGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 11,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  // ADD RECOMMENDED FOOD TO FIRESTORE

  Future<void> _addRecommendation(
    DailyRecommendation recommendation,
  ) async {
    final quantityController = TextEditingController(
      text: recommendation.quantityGrams.toStringAsFixed(0),
    );

    String selectedMeal = recommendation.mealType;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: Text(
                'Add ${recommendation.food.name}',
                style: const TextStyle(
                  color: darkGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Quantity (grams)'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: quantityController,
                    keyboardType:
                        const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Enter quantity',
                      suffixText: 'g',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text('Select meal'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedMeal,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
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
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkGreen,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final quantity = double.tryParse(
                      quantityController.text.trim(),
                    );

                    if (quantity == null || quantity <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Enter a valid quantity greater than zero.',
                          ),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext, {
                      'quantity': quantity,
                      'meal': selectedMeal,
                    });
                  },
                  child: const Text('Save Food'),
                ),
              ],
            );
          },
        );
      },
    );

    quantityController.dispose();

    if (result == null || !mounted) return;

    try {
      await foodLogService.addFood(
        food: recommendation.food,
        mealType: result['meal'] as String,
        quantityGrams: result['quantity'] as double,
        source: 'recommendation',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${recommendation.food.name} added to your meal log!',
          ),
          backgroundColor: darkGreen,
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
    }
  }
}
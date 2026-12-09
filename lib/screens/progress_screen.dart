
import 'package:flutter/material.dart';

const Color progressDarkGreen = Color(0xFF123D32);
const Color progressGreen = Color(0xFF16865B);
const Color progressMint = Color(0xFFE5F4EA);
const Color progressBackground = Color(0xFFF5F9F6);
const Color progressGrey = Color(0xFF7B8982);

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  final int dailyCalories = 1450;
  final int dailyGoal = 2000;

  final List<int> weeklyData = const [
    1200, 1650, 1400, 1800, 1500, 1900, 1450
  ];

  final List<String> days = const [
    "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"
  ];

  @override
  Widget build(BuildContext context) {
    final percentage = (dailyCalories / dailyGoal).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: progressBackground,
      appBar: AppBar(
        backgroundColor: progressBackground,
        elevation: 0,
        foregroundColor: progressDarkGreen,
        title: const Text(
          "My Progress",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth > 750;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Your Health Journey",
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: progressDarkGreen,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      "Small steps every day create big changes.",
                      style: TextStyle(color: progressGrey),
                    ),
                    const SizedBox(height: 24),

                    _dailyGoalCard(percentage),

                    const SizedBox(height: 25),

                    const Text(
                      "Calorie Overview",
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: progressDarkGreen,
                      ),
                    ),
                    const SizedBox(height: 14),

                    GridView.count(
                      crossAxisCount: wide ? 3 : 1,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      childAspectRatio: wide ? 1.8 : 3.0,
                      children: [
                        _summaryCard(
                          "Today",
                          "1,450",
                          "kcal consumed",
                          Icons.today_outlined,
                          progressGreen,
                        ),
                        _summaryCard(
                          "Weekly Average",
                          "1,650",
                          "kcal per day",
                          Icons.calendar_view_week,
                          const Color(0xFF3986B7),
                        ),
                        _summaryCard(
                          "Monthly Average",
                          "1,720",
                          "kcal per day",
                          Icons.calendar_month_outlined,
                          const Color(0xFFAD8B43),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    _weeklyChart(),

                    const SizedBox(height: 24),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: progressMint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb_outline,
                            color: progressGreen,
                            size: 28,
                          ),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Stay Consistent!",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: progressDarkGreen,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  "Track your meals regularly and maintain "
                                  "a balanced diet. Your progress matters!",
                                  style: TextStyle(
                                    color: progressDarkGreen,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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

  Widget _dailyGoalCard(double percentage) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [progressDarkGreen, progressGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: progressGreen.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Today's Calorie Goal",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "$dailyCalories",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 35,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 7, left: 7),
                child: Text(
                  "/ 2000 kcal",
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 11,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation(
                Color(0xFFB8E9C8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "${(percentage * 100).round()}% of your daily goal completed",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
    String title,
    String value,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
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
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 25),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: progressGrey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    color: progressDarkGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 23,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: progressGrey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _weeklyChart() {
    final maxValue = weeklyData.reduce((a, b) => a > b ? a : b);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Weekly Calorie Activity",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: progressDarkGreen,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            "Your estimated daily calorie intake",
            style: TextStyle(
              color: progressGrey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 175,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(weeklyData.length, (index) {
                final value = weeklyData[index];
                final barHeight = (value / maxValue) * 125.0;

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        value.toString(),
                        style: const TextStyle(
                          fontSize: 9,
                          color: progressGrey,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Container(
                        height: barHeight,
                        width: 22,
                        decoration: BoxDecoration(
                          color: index == 6
                              ? progressDarkGreen
                              : progressGreen.withOpacity(0.65),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(7),
                          ),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        days[index],
                        style: const TextStyle(
                          fontSize: 11,
                          color: progressGrey,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

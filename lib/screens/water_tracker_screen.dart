
import 'package:flutter/material.dart';
import '../widgets/water_tracker_card.dart';

class WaterTrackerScreen extends StatelessWidget {
  const WaterTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F9F4),
        foregroundColor: const Color(0xFF145C42),
        elevation: 0,
        title: const Text(
          'Water Tracker',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: WaterTrackerCard(),
      ),
    );
  }
}

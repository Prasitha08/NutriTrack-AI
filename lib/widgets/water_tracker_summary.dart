
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class WaterTrackerSummary extends StatelessWidget {
  const WaterTrackerSummary({super.key});

  String get todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final firestore = FirebaseFirestore.instance;

    final userRef = firestore
        .collection('users')
        .doc(user.uid);

    final waterRef = userRef
        .collection('water_logs')
        .doc(todayKey);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: userRef.snapshots(),
      builder: (context, userSnapshot) {
        final userData = userSnapshot.data?.data();

        // Hide summary when Water Tracker is disabled.
        if (userData?['waterTrackerEnabled'] == false) {
          return const SizedBox.shrink();
        }

        // Use the user's saved goal or 2000 ml by default.
        final goalMl =
            (userData?['waterGoalMl'] as num?)?.toInt() ?? 2000;

        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: waterRef.snapshots(),
          builder: (context, waterSnapshot) {
            final data = waterSnapshot.data?.data();

            final totalMl =
                (data?['totalMl'] as num?)?.toInt() ?? 0;

            final litres = totalMl / 1000;
            final progress =
                (totalMl / goalMl).clamp(0.0, 1.0);

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: const Color(0xFFE8F5EC),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF145C42)
                        .withOpacity(0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5EC),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.water_drop_rounded,
                          color: Color(0xFF239B68),
                          size: 23,
                        ),
                      ),
                      const SizedBox(width: 11),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Water Intake Today',
                              style: TextStyle(
                                color: Color(0xFF145C42),
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Your daily hydration progress',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${litres.toStringAsFixed(2)} L',
                        style: const TextStyle(
                          color: Color(0xFF239B68),
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 17),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 9,
                      backgroundColor:
                          const Color(0xFFE8F5EC),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(
                        Color(0xFF239B68),
                      ),
                    ),
                  ),

                  const SizedBox(height: 9),

                  Row(
                    children: [
                      Text(
                        '${(progress * 100).round()}% completed',
                        style: const TextStyle(
                          color: Color(0xFF145C42),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Goal: ${(goalMl / 1000).toStringAsFixed(2)} L',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

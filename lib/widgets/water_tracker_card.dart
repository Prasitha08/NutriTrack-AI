
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/water_reminder_service.dart';

const Color waterDarkGreen = Color(0xFF145C42);
const Color waterGreen = Color(0xFF239B68);
const Color waterLightGreen = Color(0xFFE8F5EC);
const Color waterBackground = Color(0xFFF5FAF6);

class WaterTrackerCard extends StatelessWidget {
  WaterTrackerCard({super.key});

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  String get _todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  DocumentReference<Map<String, dynamic>> get _waterDocument {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('water_logs')
        .doc(_todayKey);
  }

  DocumentReference<Map<String, dynamic>> get _userDocument {
    return _firestore.collection('users').doc(_uid);
  }

  Future<void> _changeTrackerEnabled(
    BuildContext context,
    bool enabled,
  ) async {
    try {
      if (!enabled) {
        await WaterReminderService.disableReminder();

        await _userDocument.set({
          'waterTrackerEnabled': false,
          'waterRemindersEnabled': false,
        }, SetOptions(merge: true));
      } else {
        await _userDocument.set({
          'waterTrackerEnabled': true,
        }, SetOptions(merge: true));
      }

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            enabled
                ? 'Water Tracker enabled! 💧'
                : 'Water Tracker turned off.',
          ),
          backgroundColor: waterDarkGreen,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to update tracker: $e')),
      );
    }
  }

  Future<void> _addWater(
    BuildContext context,
    int amount,
  ) async {
    try {
      final userSnapshot = await _userDocument.get();
      final goalMl =
          (userSnapshot.data()?['waterGoalMl'] as num?)?.toInt() ?? 2000;

      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(_waterDocument);

        final currentAmount =
            (snapshot.data()?['totalMl'] as num?)?.toInt() ?? 0;

        transaction.set(
          _waterDocument,
          {
            'totalMl': currentAmount + amount,
            'goalMl': goalMl,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      });

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$amount ml of water added! 💧'),
          backgroundColor: waterDarkGreen,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save water intake: $e')),
      );
    }
  }

  Future<void> _addCustomWater(BuildContext context) async {
    final controller = TextEditingController();

    final amount = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Add Custom Water',
            style: TextStyle(
              color: waterDarkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Water amount',
              suffixText: 'ml',
              hintText: 'Example: 300',
              filled: true,
              fillColor: waterBackground,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: waterDarkGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final value = int.tryParse(controller.text.trim());

                if (value == null || value <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter a valid amount in ml.'),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, value);
              },
              child: const Text('Add Water'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (amount != null && context.mounted) {
      await _addWater(context, amount);
    }
  }

  Future<void> _changeDailyGoal(
    BuildContext context,
    int currentGoal,
  ) async {
    final controller = TextEditingController(
      text: currentGoal.toString(),
    );

    final newGoal = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Set Daily Water Goal',
            style: TextStyle(
              color: waterDarkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Daily water goal',
              suffixText: 'ml',
              hintText: 'Example: 2500',
              helperText: 'Enter a value between 250 and 10,000 ml',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: waterDarkGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final value = int.tryParse(controller.text.trim());

                if (value == null || value < 250 || value > 10000) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Enter a goal between 250 and 10,000 ml.',
                      ),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, value);
              },
              child: const Text('Save Goal'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (newGoal == null) return;

    try {
      await _userDocument.set({
        'waterGoalMl': newGoal,
      }, SetOptions(merge: true));

      await _waterDocument.set({
        'goalMl': newGoal,
      }, SetOptions(merge: true));

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Daily goal updated to $newGoal ml!'),
          backgroundColor: waterDarkGreen,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to update goal: $e')),
      );
    }
  }

  Future<void> _changeReminder(
    BuildContext context,
    bool enabled,
  ) async {
    try {
      if (enabled) {
        final granted =
            await WaterReminderService.requestPermission();

        if (!granted) {
          if (!context.mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Please allow notifications to enable water reminders.',
              ),
            ),
          );
          return;
        }

        await WaterReminderService.enableHourlyReminder();
      } else {
        await WaterReminderService.disableReminder();
      }

      await _userDocument.set(
        {'waterRemindersEnabled': enabled},
        SetOptions(merge: true),
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            enabled
                ? 'Hourly water reminders enabled.'
                : 'Water reminders turned off.',
          ),
          backgroundColor: waterDarkGreen,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reminder setting failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _userDocument.snapshots(),
      builder: (context, userSnapshot) {
        final userData = userSnapshot.data?.data();

        // Existing users remain enabled unless they switch it off.
        final trackerEnabled =
            userData?['waterTrackerEnabled'] != false;

        final remindersEnabled =
            userData?['waterRemindersEnabled'] == true;

        // Default goal for users who have not selected one.
        final goalMl =
            (userData?['waterGoalMl'] as num?)?.toInt() ?? 2000;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: waterLightGreen),
            boxShadow: [
              BoxShadow(
                color: waterDarkGreen.withOpacity(0.06),
                blurRadius: 20,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header and master ON/OFF switch.
              Row(
                children: [
                  Container(
                    height: 52,
                    width: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [waterGreen, waterDarkGreen],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 13),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Water Tracker',
                          style: TextStyle(
                            color: waterDarkGreen,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Stay hydrated, stay healthy',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        trackerEnabled ? 'ON' : 'OFF',
                        style: TextStyle(
                          color: trackerEnabled
                              ? waterGreen
                              : Colors.grey,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      Switch(
                        value: trackerEnabled,
                        activeColor: waterGreen,
                        onChanged: (value) =>
                            _changeTrackerEnabled(context, value),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 18),

              if (!trackerEnabled)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: waterBackground,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.water_drop_outlined,
                        size: 42,
                        color: waterGreen,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Water Tracker is turned off',
                        style: TextStyle(
                          color: waterDarkGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Turn it ON whenever you want to track your daily water intake.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                )
              else
                StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  stream: _waterDocument.snapshots(),
                  builder: (context, waterSnapshot) {
                    final waterData = waterSnapshot.data?.data();

                    final totalMl =
                        (waterData?['totalMl'] as num?)?.toInt() ?? 0;

                    final remainingMl =
                        (goalMl - totalMl).clamp(0, goalMl);

                    final progress =
                        (totalMl / goalMl).clamp(0.0, 1.0);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Daily progress card.
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(19),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFEAF8EF),
                                Color(0xFFF5FBF6),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      "Today's Progress",
                                      style: TextStyle(
                                        color: waterDarkGreen,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () =>
                                        _changeDailyGoal(context, goalMl),
                                    icon: const Icon(
                                      Icons.edit_rounded,
                                      size: 15,
                                    ),
                                    label: const Text('Edit Goal'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: waterGreen,
                                      padding: EdgeInsets.zero,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '$totalMl',
                                    style: const TextStyle(
                                      color: waterDarkGreen,
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.only(
                                      left: 6,
                                      bottom: 8,
                                    ),
                                    child: Text(
                                      'ml consumed',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${goalMl.toString()} ml',
                                    style: const TextStyle(
                                      color: waterGreen,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 13,
                                  backgroundColor: Colors.white,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                    waterGreen,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Text(
                                    '${(progress * 100).round()}% completed',
                                    style: const TextStyle(
                                      color: waterDarkGreen,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    remainingMl == 0
                                        ? 'Goal completed!'
                                        : '$remainingMl ml left',
                                    style: const TextStyle(
                                      color: waterGreen,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 22),

                        const Text(
                          'Add Your Water Intake',
                          style: TextStyle(
                            color: waterDarkGreen,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Choose the amount you just drank',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 14),

                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _waterButton(context, '+250 ml', 250),
                            _waterButton(context, '+500 ml', 500),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  _addCustomWater(context),
                              icon: const Icon(
                                Icons.add_rounded,
                                size: 18,
                              ),
                              label: const Text('Custom'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: waterDarkGreen,
                                side: const BorderSide(
                                  color: waterGreen,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(13),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                        const Divider(color: waterLightGreen),
                        const SizedBox(height: 10),

                        // Independent hourly reminder setting.
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: waterLightGreen,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(
                                Icons.notifications_active_outlined,
                                color: waterGreen,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hourly Water Reminder',
                                    style: TextStyle(
                                      color: waterDarkGreen,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Get reminded every 60 minutes',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: remindersEnabled,
                              activeColor: waterGreen,
                              onChanged: (value) =>
                                  _changeReminder(context, value),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _waterButton(
    BuildContext context,
    String label,
    int amount,
  ) {
    return ElevatedButton(
      onPressed: () => _addWater(context, amount),
      style: ElevatedButton.styleFrom(
        backgroundColor: waterDarkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}

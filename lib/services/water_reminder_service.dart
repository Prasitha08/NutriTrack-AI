
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class WaterReminderService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const int _notificationId = 1001;

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    'water_reminder_channel',
    'Water Reminders',
    channelDescription: 'Hourly reminders to drink water',
    importance: Importance.high,
    priority: Priority.high,
    playSound: true,
  );

  static const NotificationDetails _notificationDetails =
      NotificationDetails(
    android: _androidDetails,
  );

  // Initialize local notifications
  static Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(settings: settings);
  }

  // Request notification permission
  static Future<bool> requestPermission() async {
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin == null) return false;

    final granted =
        await androidPlugin.requestNotificationsPermission();

    return granted ?? false;
  }

  // Start hourly water reminders
  static Future<void> enableHourlyReminder() async {
    await _notifications.cancel(id: _notificationId);

    await _notifications.periodicallyShowWithDuration(
      id: _notificationId,
      title: 'Time to drink water! 💧',
      body: 'Stay hydrated. Take a moment to drink a glass of water.',
      repeatDurationInterval: const Duration(hours: 1),
      notificationDetails: _notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  // Stop water reminders
  static Future<void> disableReminder() async {
    await _notifications.cancel(id: _notificationId);
  }

  // Show a test notification
  static Future<void> showTestNotification() async {
    await _notifications.show(
      id: _notificationId,
      title: 'Water Reminder 💧',
      body: 'Your water reminder is working!',
      notificationDetails: _notificationDetails,
    );
  }
}

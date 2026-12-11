
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin notifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  // Initialize notification service
  Future<void> init() async {
    if (_isInitialized) return;

    try {
      // Initialize timezone database
      tz.initializeTimeZones();

      // Get device timezone
      final currentTimeZone =
          await FlutterTimezone.getLocalTimezone();

      tz.setLocalLocation(
        tz.getLocation(currentTimeZone.identifier),
      );

      // Initialize notifications
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );

      const settings = InitializationSettings(
        android: androidSettings,
      );

      await notifications.initialize(settings);

      _isInitialized = true;

      // Request notification permission
      await requestPermission();

      debugPrint(
        'Notification service initialized successfully',
      );
    } catch (e) {
      debugPrint('NOTIFICATION INIT ERROR: $e');
      rethrow;
    }
  }

  // Request notification permission
  Future<void> requestPermission() async {
    try {
      final androidPlugin = notifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      final granted =
          await androidPlugin?.requestNotificationsPermission();

      debugPrint('Notification permission: $granted');
    } catch (e) {
      debugPrint('PERMISSION ERROR: $e');
    }
  }

  // Schedule daily medicine reminder
  Future<void> scheduleDailyNotification({
    required int id,
    required String medicineName,
    required String dose,
    required int hour,
    required int minute,
  }) async {
    try {
      if (hour < 0 || hour > 23) {
        throw ArgumentError('Hour must be between 0 and 23');
      }

      if (minute < 0 || minute > 59) {
        throw ArgumentError('Minute must be between 0 and 59');
      }

      final now = tz.TZDateTime.now(tz.local);

      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      // If the selected time has passed,
      // schedule for tomorrow.
      if (!scheduledDate.isAfter(now)) {
        scheduledDate = scheduledDate.add(
          const Duration(days: 1),
        );
      }

      debugPrint('Current time: $now');
      debugPrint('Scheduled time: $scheduledDate');

      await notifications.zonedSchedule(
        id,
        'DoseMate Reminder',
        'Time to take $medicineName - $dose',
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'dose_mate_channel',
            'Medicine Reminders',
            channelDescription: 'Daily medicine reminders',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode:
            AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );

      // Check pending notifications
      final pending =
          await notifications.pendingNotificationRequests();

      debugPrint('Pending notifications: ${pending.length}');

      for (final notification in pending) {
        debugPrint(
          'Pending ID: ${notification.id}, '
          'Title: ${notification.title}',
        );
      }
    } catch (e) {
      debugPrint('SCHEDULE NOTIFICATION ERROR: $e');
      rethrow;
    }
  }

  // Cancel notification
  Future<void> cancelNotification(int id) async {
    try {
      await notifications.cancel(id);

      debugPrint('Notification cancelled: $id');
    } catch (e) {
      debugPrint('CANCEL NOTIFICATION ERROR: $e');
      rethrow;
    }
  }
}

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../../domain/entities/task_entity.dart';
import '../../core/utils/logger.dart';

class NotificationService {
  NotificationService._();

  static final _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    appLogger.i('Notifications initialized');
  }

  static Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? false;
  }

  /// Schedule a task reminder 24 hours before due date
  static Future<void> scheduleTaskReminder(TaskEntity task) async {
    if (task.id == null || task.dueDate == null) return;

    final reminderTime = task.dueDate!.subtract(const Duration(hours: 24));
    if (reminderTime.isBefore(DateTime.now())) return;

    await _plugin.zonedSchedule(
      _taskToNotificationId(task.id!),
      'Task Due Tomorrow',
      task.title,
      tz.TZDateTime.from(reminderTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_reminders',
          'Task Reminders',
          channelDescription: 'Reminders for upcoming tasks',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancelTaskReminder(String taskId) async {
    await _plugin.cancel(_taskToNotificationId(taskId));
  }

  static Future<void> cancelAll() => _plugin.cancelAll();

  static void _onNotificationTap(NotificationResponse response) {
    appLogger.d('Notification tapped: ${response.payload}');
    // Navigation is handled via GoRouter — deep link to task detail
  }

  /// Converts UUID string to a stable int ID for the notification plugin
  static int _taskToNotificationId(String taskId) =>
      taskId.hashCode.abs() % 2147483647;
}

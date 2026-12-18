import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:task_management/data/datasources/remote/push_payload.dart';
import 'package:task_management/domain/services/reminder_service.dart';

/// Manages scheduled reminders and local message notifications.
@singleton
class LocalReminderService implements ReminderService {
  final plugin = FlutterLocalNotificationsPlugin();
  static const details = NotificationDetails(
    android: AndroidNotificationDetails('task_reminders', 'Task reminders', importance: Importance.high, priority: Priority.high),
    iOS: DarwinNotificationDetails());
  /// Initializes notification handling and tap callbacks.
  Future<void> initialize({void Function(String)? open}) async {
    tzdata.initializeTimeZones();
    await plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@drawable/ic_notification'),
      iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false)),
      onDidReceiveNotificationResponse: (response) {
        final payload = PushPayload.parse({'taskId': response.payload});
        if (payload != null) open?.call(payload.location);
      });
    await plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(
      const AndroidNotificationChannel('task_reminders', 'Task reminders', importance: Importance.high));
    final launch = await plugin.getNotificationAppLaunchDetails();
    final payload = PushPayload.parse({'taskId': launch?.notificationResponse?.payload});
    if (launch?.didNotificationLaunchApp == true && payload != null) open?.call(payload.location);
  }
  /// Derives a stable nonnegative notification number from a task ID.
  int notificationId(String id) => id.codeUnits.fold<int>(0, (value, unit) => (value * 31 + unit) & 0x7fffffff);
  /// Replaces the reminder for this task at the specified deadline.
  @override
  Future<bool> schedule(String taskId, DateTime deadline) async {
    final time = reminderTime(deadline, DateTime.now());
    if (time == null) return cancel(taskId);
    try {
      await plugin.zonedSchedule(notificationId(taskId), 'Task due', 'A task is due.', tz.TZDateTime.from(time, tz.UTC), details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime, payload: taskId);
      return true;
    } catch (_) { return false; }
  }
  /// Removes any reminder for this task.
  @override
  Future<bool> cancel(String taskId) async {
    try { await plugin.cancel(notificationId(taskId)); return true; } catch (_) { return false; }
  }
  /// Displays a remote message as a local notification.
  Future<void> showMessage(RemoteMessage message) async {
    final payload = PushPayload.parse(message.data);
    if (payload == null) return;
    await plugin.show(notificationId(payload.taskId), message.notification?.title ?? 'Task reminder',
      message.notification?.body ?? 'A task needs your attention.', details, payload: payload.taskId);
  }
}

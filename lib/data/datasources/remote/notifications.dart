import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/widgets.dart';
import 'package:task_management/data/datasources/local/session.dart';
import 'package:task_management/data/datasources/remote/push_payload.dart';
import 'package:task_management/domain/services/reminder_service.dart';
import 'package:task_management/l10n/app_locale.dart';
import 'package:task_management/l10n/app_localizations.dart';

/// Manages scheduled reminders and local message notifications.
@singleton
class LocalReminderService implements ReminderService {
  final plugin = FlutterLocalNotificationsPlugin();

  /// Localized strings for the stored language, read at schedule/show time
  /// so a language change applies to new notifications without a restart.
  AppLocalizations get _l10n {
    var code = DaylineLocale.defaultCode;
    try {
      final stored = DeviceStore.read('language')['code'];
      if (stored is String && DaylineLocale.supportedCodes.contains(stored)) {
        code = stored;
      }
    } catch (_) {
      // Device storage may not be open yet; fall back to the default.
    }
    return lookupAppLocalizations(Locale(code));
  }

  NotificationDetails get details => NotificationDetails(
      android: AndroidNotificationDetails(
          'task_reminders', _l10n.notificationChannelName,
          importance: Importance.high, priority: Priority.high),
      iOS: const DarwinNotificationDetails());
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
      AndroidNotificationChannel('task_reminders', _l10n.notificationChannelName, importance: Importance.high));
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
      await plugin.zonedSchedule(notificationId(taskId), _l10n.notificationTaskDueTitle, _l10n.notificationTaskDueBody, tz.TZDateTime.from(time, tz.UTC), details,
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
    await plugin.show(notificationId(payload.taskId), message.notification?.title ?? _l10n.notificationTaskReminderTitle,
      message.notification?.body ?? _l10n.notificationTaskReminderBody, details, payload: payload.taskId);
  }
}

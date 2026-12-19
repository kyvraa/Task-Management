import 'package:firebase_auth/firebase_auth.dart';
import 'package:task_management/data/datasources/local/session.dart';
import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:task_management/firebase_options.dart';
import 'package:task_management/data/datasources/remote/notifications.dart';
import 'package:task_management/data/datasources/remote/push_payload.dart';

/// Whether this platform supports the app's mobile messaging flow.
bool get mobileMessaging =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Initializes Firebase and handles background data messages.
@pragma('vm:entry-point')
Future<void> messagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null ||
      message.data['ownerId'] != uid ||
      message.data['workspaceId'] != null) {
    return;
  }
  if (message.notification == null) {
    final service = LocalReminderService();
    await service.initialize();
    await service.showMessage(message);
  }
}

/// Connects Firebase messages to notifications and task navigation.
class MessagingService {
  final _session = AccountSession.active.value;
  bool _matches(RemoteMessage message) =>
      _session != null &&
      _session == AccountSession.active.value &&
      _session.space.uid != null &&
      message.data['ownerId'] == _session.space.uid &&
      message.data['workspaceId'] == _session.space.workspace;
  final LocalReminderService reminders;
  final void Function(String) open;
  final List<StreamSubscription<dynamic>> subscriptions = [];
  String? token;
  MessagingService(this.reminders, this.open);

  /// Initializes notification handling and tap callbacks.
  Future<void> initialize() async {
    final messaging = FirebaseMessaging.instance;
    subscriptions.add(
      FirebaseMessaging.onMessage.listen((message) async {
        if (_matches(message)) await reminders.showMessage(message);
      }),
    );
    subscriptions.add(FirebaseMessaging.onMessageOpenedApp.listen(handle));
    subscriptions.add(
      messaging.onTokenRefresh.listen((value) {
        token = value;
      }, onError: (Object _) {}),
    );
    await messaging.requestPermission();
    await messaging.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: false,
      sound: false,
    );
    try {
      token = await messaging.getToken();
    } catch (_) {
      token = null;
    }
    final message = await messaging.getInitialMessage();
    if (message != null) handle(message);
  }

  /// Opens the task referenced by a valid message.
  void handle(RemoteMessage message) {
    if (!_matches(message)) return;
    final payload = PushPayload.parse(message.data);
    if (payload != null) open(payload.location);
  }

  /// Cancels messaging subscriptions.
  Future<void> dispose() async {
    for (final subscription in subscriptions) {
      await subscription.cancel();
    }
    token = null;
  }
}

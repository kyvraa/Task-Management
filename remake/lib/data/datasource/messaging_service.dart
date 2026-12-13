import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:remake/firebase_options.dart';
import 'notifications.dart';
import 'push_payload.dart';

bool get mobileMessaging => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

@pragma('vm:entry-point')
Future<void> messagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (message.notification == null) {
    final service = LocalReminderService();
    await service.initialize();
    await service.showMessage(message);
  }
}

class MessagingService {
  final LocalReminderService reminders;
  final void Function(String) open;
  final List<StreamSubscription<dynamic>> subscriptions = [];
  String? token;
  MessagingService(this.reminders, this.open);
  Future<void> initialize() async {
    final messaging = FirebaseMessaging.instance;
    subscriptions.add(FirebaseMessaging.onMessage.listen((message) async {
      await reminders.showMessage(message);
    }));
    subscriptions.add(FirebaseMessaging.onMessageOpenedApp.listen(handle));
    subscriptions.add(messaging.onTokenRefresh.listen((value) { token = value; }, onError: (Object _) {}));
    await messaging.requestPermission();
    await messaging.setForegroundNotificationPresentationOptions(alert: false, badge: false, sound: false);
    try { token = await messaging.getToken(); } catch (_) { token = null; }
    final message = await messaging.getInitialMessage();
    if (message != null) handle(message);
  }
  void handle(RemoteMessage message) {
    final payload = PushPayload.parse(message.data);
    if (payload != null) open(payload.location);
  }
  Future<void> dispose() async {
    for (final subscription in subscriptions) { await subscription.cancel(); }
    token = null;
  }
}

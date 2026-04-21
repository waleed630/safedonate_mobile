import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../constants/app_config.dart';

/// FCM wiring — enable only after `flutterfire configure` and platform config files exist.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _messaging = FirebaseMessaging.instance;
  final _local = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> initialize() async {
    if (!AppConfig.enableFirebaseMessaging || _ready) return;
    try {
      await Firebase.initializeApp();
      await _messaging.requestPermission();
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const init = InitializationSettings(android: android, iOS: DarwinInitializationSettings());
      await _local.initialize(init);
      FirebaseMessaging.onMessage.listen(_showLocal);
      _ready = true;
    } catch (e) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('FCM init skipped: $e');
      }
    }
  }

  Future<String?> token() async {
    if (!AppConfig.enableFirebaseMessaging) return null;
    try {
      return await _messaging.getToken();
    } catch (_) {
      return null;
    }
  }

  void _showLocal(RemoteMessage message) {
    final n = message.notification;
    if (n == null) return;
    _local.show(
      n.hashCode,
      n.title,
      n.body,
      const NotificationDetails(
        android: AndroidNotificationDetails('safedonate', 'SafeDonate', importance: Importance.defaultImportance),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}

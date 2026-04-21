import 'package:flutter/material.dart';

import '../../core/services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  String? fcmToken;
  int unreadCount = 0;

  Future<void> init() async {
    await NotificationService.instance.initialize();
    fcmToken = await NotificationService.instance.token();
    notifyListeners();
  }
}

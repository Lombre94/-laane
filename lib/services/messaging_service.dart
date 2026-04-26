import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class MessagingService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> init() async {
    await _messaging.requestPermission();
    final token = await _messaging.getToken();
    // TODO: envoyer le token au backend
    debugPrint('FCM token: $token');

    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);
  }

  void _handleForegroundMessage(RemoteMessage message) {
    // Traiter les notifications reçues en premier plan
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    // Naviguer selon la notification
  }

  Future<String?> getToken() => _messaging.getToken();
}

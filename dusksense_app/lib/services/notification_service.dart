import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'notification_stub_interop.dart'
    if (dart.library.js_interop) 'notification_web_interop.dart';

class PushNotificationEvent {
  final String title;
  final String body;
  final DateTime timestamp;
  final Map<String, dynamic>? data;

  PushNotificationEvent({
    required this.title,
    required this.body,
    required this.timestamp,
    this.data,
  });
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final _eventController = StreamController<PushNotificationEvent>.broadcast();
  Stream<PushNotificationEvent> get onNotification => _eventController.stream;

  bool _initialized = false;
  String? _fcmToken;
  String? get fcmToken => _fcmToken;
  bool _permissionGranted = false;
  bool get permissionGranted => _permissionGranted;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      // 1. Request Browser Web Notification Permission (if Web)
      if (kIsWeb) {
        final perm = await requestBrowserNotificationPermission();
        _permissionGranted = perm == 'granted';
      }

      // 2. Request FCM Permission
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        _permissionGranted = true;
      }

      // 3. Obtain FCM Device Token
      try {
        _fcmToken = await messaging.getToken();
        debugPrint('[NotificationService] FCM Token registered: $_fcmToken');
      } catch (e) {
        debugPrint('[NotificationService] getToken note: $e');
      }

      // 4. Foreground Message Listener
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final title = message.notification?.title ?? message.data['title'] ?? 'DuskSense Alert';
        final body = message.notification?.body ?? message.data['message'] ?? 'Coop event recorded';

        showNotification(title: title, body: body, data: message.data);
      });

      // 5. Message Opened App Listener
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('[NotificationService] Notification opened from background: ${message.messageId}');
      });
    } catch (e) {
      debugPrint('[NotificationService] Initialization note: $e');
    }
  }

  void showNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) {
    // 1. Trigger desktop / OS browser notification
    triggerBrowserNotification(title, body);

    // 2. Emit event for in-app UI banners
    _eventController.add(PushNotificationEvent(
      title: title,
      body: body,
      timestamp: DateTime.now(),
      data: data,
    ));
  }

  Future<void> sendTestPushNotification() async {
    if (!_permissionGranted && kIsWeb) {
      final perm = await requestBrowserNotificationPermission();
      _permissionGranted = perm == 'granted';
    }

    showNotification(
      title: 'DuskSense Alert Engine Test',
      body: 'Push notification service is active and operational. Real-time alerts will notify immediately.',
    );
  }
}

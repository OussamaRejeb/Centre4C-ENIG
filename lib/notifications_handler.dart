import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';

class NotificationHandler {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  static RemoteMessage? initialMessage;
  static bool fromNotification = false;
  static Function()? onNotificationOpened;

  static Future<void> initialize({Function()? onOpen}) async {
    onNotificationOpened = onOpen;

    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Check for initial message (app opened from terminated state)
    initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      fromNotification = true;
      _handleNotificationNavigation();
      onNotificationOpened?.call();
    }

    FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      fromNotification = true;
      _handleNotificationNavigation();
      onNotificationOpened?.call();
    });
  }

  @pragma('vm:entry-point')
  static Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
    print("Handling background message: ${message.messageId}");
  }

  static void _handleNotificationNavigation() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        '/mainScreen',
            (route) => false,
      );
      // Reset the flag after navigation
      Future.delayed(const Duration(milliseconds: 500), () {
        fromNotification = false;
      });
    });
  }

  static Future<String?> getToken() async {
    return await _firebaseMessaging.getToken();
  }
}
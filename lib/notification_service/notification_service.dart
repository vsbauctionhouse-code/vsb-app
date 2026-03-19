import 'dart:developer';
import 'package:Galleria/core/common/navigation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../modules/Authentication/provider/auth_provider.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> init() async {
    log(_messaging.toString());
    await _messaging.requestPermission();
    try {
      String? token = await _messaging.getToken();
      if (kDebugMode) {
        print("🔥 FCM TOKEN: $token");
      }

      final context = Navigation.navigatorKey.currentContext!;

      context.read<AuthProvider>().fcmToken = token;
      log("fcm toke  ${context.read<AuthProvider>().fcmToken }");

      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
        if (kDebugMode) {
          print("🔄 NEW FCM TOKEN: $newToken");
        }
        // final context = navigatorKey.currentContext;
        // if (context != null) {
        //   context.read<AuthProvider>().fcmToken = newToken;
        // }
      });
    }catch(e){
      log(" e.toString() ${e.toString()}");
    }
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print("📩 Foreground: ${message.notification?.title}");
        print("📦 DATA: ${message.data}");
      }

      // final context = navigatorKey.currentContext;
      // if (context != null && message.notification != null) {
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     SnackBar(
      //       content: Text(
      //         "${message.notification!.title}\n${message.notification!.body}",
      //       ),
      //     ),
      //   );
      // }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print("📲 Notification clicked");
      }
      _handleNavigation(message);
    });

    RemoteMessage? initialMessage =
    await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null) {
      if (kDebugMode) {
        print("🚀 App opened from terminated");
      }
      _handleNavigation(initialMessage);
    }
  }

  void _handleNavigation(RemoteMessage message) {
    // final context = navigatorKey.currentContext;
    // if (context == null) return;
    //
    // final type = message.data['type'] ?? "unknown";
    //
    // print("Type: $type");
    // print("Full Data: ${message.data}");
  }
}
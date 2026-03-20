import 'dart:convert';
import 'dart:developer';
import 'package:Galleria/core/common/navigation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import '../modules/Auctions/Live_Auction/Lot_Screen/item_detail_screen/item_detail_screen.dart';
import '../modules/Authentication/provider/auth_provider.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  Future<void> init(AuthProvider authProvider) async {
    await _messaging.requestPermission();

    const InitializationSettings initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;

        if (payload != null) {
          final data = jsonDecode(payload);
          _handleNavigation(RemoteMessage(data: data));
        }
      },
    );

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'channel_id',
      'channel_name',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);


    try {
      /// ✅ Get Token
      String? token = await _messaging.getToken();

      if (kDebugMode) {
        print("🔥 FCM TOKEN: $token");
      }

      authProvider.fcmToken = token;

      /// ✅ Token refresh
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        authProvider.fcmToken = newToken;

        /// 👉 Send to backend here if needed
      });

    } catch (e) {
      log(e.toString());
    }

    /// 🔥 FOREGROUND NOTIFICATION (IMPORTANT)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        _showLocalNotification(message);
      }
    });

    /// 🔥 CLICK WHEN APP IN BACKGROUND
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNavigation(message);
    });

    /// 🔥 CLICK WHEN APP TERMINATED
    RemoteMessage? initialMessage =
    await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null) {
      _handleNavigation(initialMessage);
    }
  }

  /// ✅ SHOW LOCAL NOTIFICATION
  void _showLocalNotification(RemoteMessage message) {
    _localNotifications.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: message.notification?.title ?? "",
      body: message.notification?.body ?? "",
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'channel_id',
          'channel_name',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  /// ✅ HANDLE NAVIGATION
  void _handleNavigation(RemoteMessage message) {
    final data = message.data;

    final type = data['type'];

    if (type == "bid") {
      Navigation.navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => ItemDetailScreen(
            auctionTime: "",
            auctionId: data['auctionId'],
            productId: data['productId'],
          ),
        ),
      );
    }

    /// Add more types:
    /// order → OrderScreen
    /// chat → ChatScreen
  }
}


// class NotificationService {
//   final FirebaseMessaging _messaging = FirebaseMessaging.instance;
//
//   Future<void> init() async {
//     log(_messaging.toString());
//     await _messaging.requestPermission();
//     try {
//       String? token = await _messaging.getToken();
//       if (kDebugMode) {
//         print("🔥 FCM TOKEN: $token");
//       }
//
//       final context = Navigation.navigatorKey.currentContext!;
//
//       context.read<AuthProvider>().fcmToken = token;
//       log("fcm toke  ${context.read<AuthProvider>().fcmToken }");
//
//       FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
//         if (kDebugMode) {
//           print("🔄 NEW FCM TOKEN: $newToken");
//         }
//       });
//     }catch(e){
//       log(" e.toString() ${e.toString()}");
//     }
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       if (kDebugMode) {
//         print("📩 Foreground: ${message.notification?.title}");
//         print("📦 DATA: ${message.data}");
//       }
//
//     });
//
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       if (kDebugMode) {
//         print("📲 Notification clicked");
//       }
//       _handleNavigation(message);
//     });
//
//     RemoteMessage? initialMessage =
//     await FirebaseMessaging.instance.getInitialMessage();
//
//     if (initialMessage != null) {
//       if (kDebugMode) {
//         print("🚀 App opened from terminated");
//       }
//       _handleNavigation(initialMessage);
//     }
//   }
//
//   void _handleNavigation(RemoteMessage message) {
//     // final context = navigatorKey.currentContext;
//     // if (context == null) return;
//     //
//     // final type = message.data['type'] ?? "unknown";
//     //
//     // print("Type: $type");
//     // print("Full Data: ${message.data}");
//   }
// }
import 'dart:io';
import 'dart:math';

import 'package:Galleria/core/services/navigation_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/network/api_helper.dart';
import '../core/services/storage_service.dart';


class NotificationServices {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // Future<void> requestNotificationPermission() async {
  //   await messaging.requestPermission(
  //     alert: true,
  //     announcement: false,
  //     badge: true,
  //     carPlay: false,
  //     criticalAlert: false,
  //     provisional: false,
  //     sound: true,
  //   );
  // }

  Future<void> requestNotificationPermission() async {
    await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    NotificationSettings settings = await FirebaseMessaging.instance
        .getNotificationSettings();

    developerPrint(
      "settings.authorizationStatus ${settings.authorizationStatus}",
    );
    developerPrint("settings.sound ${settings.sound}");
  }

  void initLocalNotification(
      BuildContext context,
      RemoteMessage message,
      ) async {
    var androidInitializationSettings = const AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    var iosInitializationSettings = const DarwinInitializationSettings();

    var initializationSettings = InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (payLoad) {
        handleMessage(context, message);
      },
    );
  }

  Future showNotification(RemoteMessage message) async {
    AndroidNotificationChannel channel = AndroidNotificationChannel(
      Random.secure().nextInt(100000).toString(),
      'High Importance Notification',
      importance: Importance.max,
    );

    AndroidNotificationDetails androidNotificationDetails =
    AndroidNotificationDetails(
      channel.id.toString(),
      channel.name.toString(),
      channelDescription: 'Your channel description',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      ticker: 'ticker',
    );

    DarwinNotificationDetails darwinNotificationDetails =
    const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: darwinNotificationDetails,
    );

    flutterLocalNotificationsPlugin.show(
      id: 0,
      title: message.notification?.title ?? 'No Title',
      body: message.notification?.body ?? 'No Body',
      notificationDetails: notificationDetails,
    );
  }

  Future<String> getDeviceToken() async {
    String? deviceToken;
    try {
      if (Platform.isIOS) {
        String? apnsToken = await messaging.getAPNSToken();

        int retry = 0;
        while (apnsToken == null && retry < 5) {
          await Future.delayed(const Duration(seconds: 1));
          apnsToken = await messaging.getAPNSToken();
          retry++;
        }

        developerPrint('APNS token: $apnsToken');
        if (apnsToken == null) {
          developerPrint('APNS token is not available yet. Note: Push notifications require a physical iOS device and Push Notifications capability in Xcode.');
          return '';
        }
      }

      deviceToken = await messaging.getToken();
      developerPrint('FCM token: $deviceToken');
      if (deviceToken != null && deviceToken.isNotEmpty) {
        StorageService.instance.setString(StorageKeys.fcmToken, deviceToken);
      }
    } catch (e) {
      developerPrint('FCM Token Error: $e');
    }

    return deviceToken ?? '';
  }


  Future<void> firebaseNotificationInit() async {
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      if (newToken.isNotEmpty) {
        StorageService.instance.setString(StorageKeys.fcmToken, newToken);
      }
    });




    FirebaseMessaging.onMessage.listen((message) async {
      String type = message.data['type'] ?? "";
      String id = message.data['id'] ?? "";

      if (kDebugMode) {
        print(message.notification?.title ?? "No Title");
        print(message.notification?.body ?? "No Body");
        print(message.data.toString());
        print(message.data['type']);
        print(message.data['id']);
      }


        initLocalNotification(NavigationService.context!, message);

      if (Platform.isAndroid) {
        await showNotification(message);
      }

      // If type and id are present, navigate to the correct screen
      // if (type.isNotEmpty && id.isNotEmpty && type == 'c') {
      //   if (context.mounted) {
      //     changeScreen(context, NotificationScreen());
      //   }
      // }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      if (kDebugMode) {
        print(message.notification?.title ?? "No Title");
        print(message.notification?.body ?? "No Body");
        print(message.data.toString());
        print(message.data['type']);
        print(message.data['id']);
      }

      // if (type.isNotEmpty && id.isNotEmpty && type == 'user') {
      //   removePreviousRoutes(
      //       context,
      //       BottomNavigation(
      //         type: type,
      //       ));
      // }
    });

    RemoteMessage? initialMessage = await FirebaseMessaging.instance
        .getInitialMessage();
    if (initialMessage != null) {
      String type = initialMessage.data['type'] ?? "";
      String id = initialMessage.data['id'] ?? "";
      String desc = initialMessage.data['desc'] ?? "";
      String date = initialMessage.data['date'] ?? "";

      // if (type.isNotEmpty && id.isNotEmpty) {
      //   removePreviousRoutes(
      //       context,
      //       BottomNavigation(
      //         type: type,
      //         id: id,
      //         date: date,
      //         desc: desc,
      //       ));
      // }
    }
  }

  void handleMessage(BuildContext context, RemoteMessage message) async {
    String type = message.data['type'] ?? "";
    String id = message.data['id'] ?? "";
    String desc = message.data['desc'] ?? "";
    String date = message.data['date'] ?? "";

    if (type.isNotEmpty && id.isNotEmpty) {
      // changeScreen(
      //     context,
      //     BottomNavigation(
      //       type: type,
      //       desc: desc,
      //       date: date,
      //       id: id,
      //     ));
    }
  }
}
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class Apis {

  static final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin
  _localNotifications =
  FlutterLocalNotificationsPlugin();

  /// 🔹 Background Handler (Required)
  static Future<void> firebaseBackgroundHandler(
      RemoteMessage message) async {
    await Firebase.initializeApp();
  }

  /// 🔹 Initialize FCM + Local Notifications
  static Future<void> init() async {

    // Request permission (Android 13+)
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Get FCM Token
    String? token = await _messaging.getToken();

    if (token != null && FirebaseAuth.instance.currentUser != null) {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .update({
        "push_token": token,
      });
    }
    print("************************************************TOKEN*************************************************");
    print("FCM TOKEN: $token");

    // Initialize local notification
    const AndroidInitializationSettings androidInit =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
    InitializationSettings(android: androidInit);

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        print("Notification clicked");
      },
    );

    // ✅ Create Notification Channel (IMPORTANT for Android 8+)
    const AndroidNotificationChannel channel =
    AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      importance: Importance.max,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // 🔹 Foreground Notification Listener
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {

      if (message.notification != null) {

        _localNotifications.show(
          message.hashCode,
          message.notification!.title,
          message.notification!.body,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'high_importance_channel',
              'High Importance Notifications',
              importance: Importance.max,
              priority: Priority.high,
            ),
          ),
        );
      }
    });

    // 🔹 When App Opened From Notification
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print("Opened from notification");
    });
  }
}
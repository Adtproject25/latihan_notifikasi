import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../navigator_key.dart';

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'Notifikasi Penting',
    description: 'Notifikasi aplikasi Latihan Firebase',
    importance: Importance.max,
  );

  // Inisialisasi notifikasi
  static Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidSettings,
    );

    await _localNotifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        _openNotification(response.payload);
      },
    );

    final androidPlugin =
        _localNotifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(_channel);

    // Meminta izin notifikasi
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    await androidPlugin?.requestNotificationsPermission();

    // Ambil FCM Token
    final String? token = await _messaging.getToken();

    debugPrint('FCM TOKEN: $token');

    // Mendengarkan perubahan token
    _messaging.onTokenRefresh.listen((newToken) {
      debugPrint('FCM TOKEN BARU: $newToken');
    });

    // Pesan saat aplikasi terbuka
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Pesan Foreground: ${message.messageId}');
      _showNotification(message);
    });

    // Notifikasi diklik ketika aplikasi background
    FirebaseMessaging.onMessageOpenedApp.listen(
      (RemoteMessage message) {
        _openNotification(jsonEncode(message.data));
      },
    );

    // Notifikasi diklik ketika aplikasi tertutup
    final RemoteMessage? initialMessage = await _messaging.getInitialMessage();

    if (initialMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openNotification(jsonEncode(initialMessage.data));
      });
    }
  }

  // Menampilkan notifikasi lokal
  static Future<void> _showNotification(RemoteMessage message) async {
    final notification = message.notification;

    final String title = notification?.title ??
        message.data['title']?.toString() ??
        'Notifikasi Firebase';

    final String body = notification?.body ??
        message.data['body']?.toString() ??
        'Anda menerima pesan baru';

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'high_importance_channel',
      'Notifikasi Penting',
      channelDescription: 'Notifikasi aplikasi Firebase',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _localNotifications.show(
      id: message.hashCode,
      title: title,
      body: body,
      notificationDetails: details,
      payload: jsonEncode(message.data),
    );
  }

  // Membuka detail notifikasi melalui Navigator
  static void _openNotification(String? payload) {
    navigatorKey.currentState?.pushNamed(
      '/notification-detail',
      arguments: payload ?? '{}',
    );
  }

  // Mengambil token
  static Future<String?> getFCMToken() async {
    return await _messaging.getToken();
  }

  // Menghapus token
  static Future<void> deleteFCMToken() async {
    await _messaging.deleteToken();
  }
}

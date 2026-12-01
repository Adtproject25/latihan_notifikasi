import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'firebase_options.dart';
import 'package:latihan_firebase/notification_detail_screen.dart';

// =====================================
// BACKGROUND NOTIFICATION HANDLER
// =====================================

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('Pesan background: ${message.messageId}');
}

// =====================================
// NOTIFICATION SERVICE
// =====================================

class NotificationService {
  static final FlutterLocalNotificationsPlugin
      flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    // Inisialisasi local notification
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
        InitializationSettings(
      android: androidSettings,
    );

    await flutterLocalNotificationsPlugin.initialize(
      settings,
    );

    // Meminta izin notifikasi
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Mendapatkan FCM token
    String? token =
        await FirebaseMessaging.instance.getToken();

    debugPrint('FCM TOKEN: $token');

    // Pesan saat aplikasi terbuka
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;

      if (notification != null) {
        showNotification(
          notification.title ?? 'Notifikasi',
          notification.body ?? '',
        );
      }
    });

    // Saat notifikasi diklik ketika aplikasi background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Notifikasi dibuka: ${message.messageId}');
    });

    // Saat aplikasi dibuka dari kondisi terminated
    final initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null) {
      debugPrint('Aplikasi dibuka melalui notifikasi');
    }
  }

  static Future<void> showNotification(
      String title, String body) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'default_channel',
      'Notifikasi',
      channelDescription: 'Channel notifikasi aplikasi',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails details =
        NotificationDetails(
      android: androidDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      0,
      title,
      body,
      details,
    );
  }
}

// =====================================
// MAIN
// =====================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  await NotificationService.init();

  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Latihan Firebase',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Latihan Firebase'),
        ),
        body: const Center(
          child: Text(
            'Firebase Berhasil Terhubung!',
            style: TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
}
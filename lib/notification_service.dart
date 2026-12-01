import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:login_firebase/firebase_options.dart';
import 'package:login_firebase/notification_detail_screen.dart';

/// Navigator global
final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey<NavigatorState>();

/// Handler pesan background
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('[FCM] Pesan BACKGROUND: ${message.messageId}');
  debugPrint('[FCM] Data: ${message.data}');
}

class NotificationService {
  NotificationService._();

  static final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();

  /// Channel notifikasi Android
  static const AndroidNotificationChannel _channel =
      AndroidNotificationChannel(
    'high_importance_channel',
    'Notifikasi Penting',
    description: 'Channel untuk notifikasi Firebase',
    importance: Importance.max,
  );

  /// Inisialisasi notifikasi
  static Future<void> init() async {
    // 1. Meminta izin notifikasi
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint(
      '[FCM] Status izin: ${settings.authorizationStatus}',
    );

    // 2. Inisialisasi local notifications
    const androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(
      android: androidInit,
    );

    await _localNotif.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse:
          (NotificationResponse response) {
        if (response.payload != null) {
          _openDetail(
            jsonDecode(response.payload!)
                as Map<String, dynamic>,
          );
        }
      },
    );

    // 3. Membuat channel Android
    await _localNotif
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // 4. Mengambil FCM Token
    try {
      final token = await _messaging.getToken();
      debugPrint('[FCM] TOKEN: $token');
    } catch (e) {
      debugPrint('[FCM] Gagal mengambil token: $e');
    }

    // 5. Memantau perubahan token
    _messaging.onTokenRefresh.listen((newToken) {
      debugPrint('[FCM] TOKEN BARU: $newToken');
    });

    // 6. Subscribe topic
    await _messaging.subscribeToTopic('kelas');

    // 7. Pesan ketika aplikasi terbuka
    FirebaseMessaging.onMessage.listen(
      _showForegroundNotification,
    );

    // 8. Pesan ketika aplikasi background
    FirebaseMessaging.onMessageOpenedApp.listen(
      (RemoteMessage message) {
        debugPrint('[FCM] Dibuka dari BACKGROUND');
        _openDetail(_messageToMap(message));
      },
    );

    // 9. Pesan ketika aplikasi terminated
    final initialMessage =
        await _messaging.getInitialMessage();

    if (initialMessage != null) {
      debugPrint('[FCM] Dibuka dari TERMINATED');
      _openDetail(_messageToMap(initialMessage));
    }

    // 10. Aplikasi dibuka dari notifikasi lokal
    final launchDetails =
        await _localNotif.getNotificationAppLaunchDetails();

    final payload =
        launchDetails?.notificationResponse?.payload;

    if ((launchDetails?.didNotificationLaunchApp ?? false) &&
        payload != null) {
      _openDetail(
        jsonDecode(payload) as Map<String, dynamic>,
      );
    }
  }

  /// Menampilkan notifikasi foreground
  static Future<void> _showForegroundNotification(
      RemoteMessage message) async {
    debugPrint(
      '[FCM] Pesan FOREGROUND: ${message.notification?.title}',
    );

    final notification = message.notification;

    if (notification == null) return;

    await _localNotif.show(
      id: notification.hashCode,
      title: notification.title ?? 'Notifikasi',
      body: notification.body ?? '',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      payload: jsonEncode(_messageToMap(message)),
    );
  }

  /// Menggabungkan title, body, dan data
  static Map<String, dynamic> _messageToMap(
      RemoteMessage message) {
    return {
      'title': message.notification?.title ?? '-',
      'body': message.notification?.body ?? '-',
      ...message.data,
    };
  }

  /// Membuka halaman detail notifikasi
  static void _openDetail(Map<String, dynamic> data) {
    void push() {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => NotificationDetailScreen(
            data: data,
          ),
        ),
      );
    }

    if (navigatorKey.currentState != null) {
      push();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        push();
      });
    }
  }
}

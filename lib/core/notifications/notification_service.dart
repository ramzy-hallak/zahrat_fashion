import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// بيشتغل والتطبيق مسكر أو بالخلفية
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class NotificationService {
  final SupabaseClient supabase;
  NotificationService(this.supabase);

  final _local = FlutterLocalNotificationsPlugin();

  // بينادى وقت المستخدم يكبس إشعار رسالة، وبياخد رقم حساب الباعث
  void Function(String senderId)? onNotificationTap;

  // إشعار انكبس والتطبيق مسكر، بينفتح بس يجهز التطبيق
  String? pendingSenderId;

  void _handleTap(String? senderId) {
    if (senderId == null || senderId.isEmpty) return;
    if (onNotificationTap != null) {
      onNotificationTap!(senderId);
    } else {
      pendingSenderId = senderId;
    }
  }

  Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await _local.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) {
        _handleTap(response.payload);
      },
    );

    // إذن الإشعارات من المستخدم
    await FirebaseMessaging.instance.requestPermission();

    // إشعار والتطبيق مفتوح: Firebase ما بيظهرو لحالو، منظهرو نحنا
    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;
      _local.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'chat_messages',
            'رسائل الدردشة',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        payload: message.data['sender_id'] as String?,
      );
    });

    // كبس الإشعار والتطبيق بالخلفية
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _handleTap(message.data['sender_id'] as String?);
    });

    // كبس الإشعار والتطبيق مسكر نهائياً
    final initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleTap(initialMessage.data['sender_id'] as String?);
    }

    // إذا تغير توكن الجهاز، حدثو بقاعدة البيانات
    FirebaseMessaging.instance.onTokenRefresh.listen(_saveToken);
  }

  // بينادى بعد تسجيل الدخول: بيحفظ توكن هالجهاز بصف المستخدم
  Future<void> saveTokenForUser(String userId) async {
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null) return;
    try {
      await supabase
          .from('profiles')
          .update({'fcm_token': token}).eq('id', userId);
      debugPrint('FCM token saved');
    } catch (e) {
      debugPrint('FCM token save failed: $e');
    }
  }

  Future<void> _saveToken(String token) async {
    // التوكن الجديد بينحفظ عند أول دخول جاي عن طريق saveTokenForUser
    debugPrint('FCM token refreshed');
  }
}

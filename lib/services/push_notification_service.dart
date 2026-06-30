import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_constants.dart';
import 'fcm_token_service.dart';
import 'notification_navigation_service.dart';

/// يدير إشعارات FCM + FlutterLocalNotifications للجهاز الحالي.
class PushNotificationService {
  static final _messaging = FirebaseMessaging.instance;
  static final _localNotifications = FlutterLocalNotificationsPlugin();
  static const _storage = FlutterSecureStorage();

  static const _androidChannel = AndroidNotificationChannel(
    AppConstants.fcmChannelId,
    AppConstants.fcmChannelName,
    description: AppConstants.fcmChannelDescription,
    importance: Importance.high,
    playSound: true,
  );

  static bool _localNotificationsInitialized = false;
  static bool _listenersRegistered = false;
  static bool _initialized = false;
  static Future<void>? _initializeFuture;

  // مرجع لـ token-refresh subscription لمنع تكرار الاستماع عند تسجيل دخول متعدد
  static StreamSubscription<String>? _tokenRefreshSub;

  /// تهيئة Push Notification — lazy init مع حماية من race conditions
  /// (من AppScaffold بعد تسجيل الدخول، أو من background handler)
  static Future<void> initialize() async {
    if (_initialized) return;

    _initializeFuture ??= _doInitialize();

    try {
      await _initializeFuture;
    } catch (_) {
      _initializeFuture = null;
      rethrow;
    }
  }

  static Future<void> _doInitialize() async {
    await _ensureLocalNotificationsInitialized();

    // عرض الإشعارات حتى والتطبيق في المقدمة
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // حماية من تكرار الـ listeners
    if (!_listenersRegistered) {
      FirebaseMessaging.onMessage.listen(_onForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_onNotificationOpenedApp);
      _listenersRegistered = true;
    }

    _initialized = true;
  }

  /// التحقق من الإشعار الذي فتح التطبيق من حالة Terminated
  /// يُستدعى مرة واحدة من AppScaffold بعد تهيئة الـ Router
  static Future<void> checkInitialMessage() async {
    final message = await _messaging.getInitialMessage();
    if (message != null) {
      _handleNotificationNavigation(message.data);
    }
  }

  /// طلب صلاحية الإشعارات وحفظ token الجهاز — يُستدعى بعد تسجيل الدخول
  static Future<void> requestPermissionAndSaveToken() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      await _saveCurrentToken();
      // إلغاء الاشتراك القديم قبل إنشاء جديد لتجنب تراكم listeners
      await _tokenRefreshSub?.cancel();
      _tokenRefreshSub = _messaging.onTokenRefresh.listen(_onTokenRefresh);
      return;
    }

    debugPrint(
      'PushNotificationService: notification permission is not granted '
      '(${settings.authorizationStatus.name})',
    );
  }

  /// Stops token refresh handling and deletes this app instance's FCM token.
  /// AuthService unlinks the returned token from Supabase before signing out.
  static Future<String?> takeTokenForSignOut() async {
    final storedToken = await _storage.read(key: AppConstants.keyFcmToken);
    String? currentToken;

    try {
      currentToken = await _messaging.getToken();
    } catch (_) {}

    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;

    try {
      await _messaging.deleteToken();
    } catch (_) {}

    await _storage.delete(key: AppConstants.keyFcmToken);
    return currentToken ?? storedToken;
  }

  /// حفظ token الجهاز الحالي في secure storage + Supabase
  static Future<void> _saveCurrentToken() async {
    try {
      String? token;
      if (Platform.isIOS) {
        // على iOS يجب انتظار APNS token أولاً
        await _messaging.getAPNSToken();
      }
      token = await _messaging.getToken();
      if (token != null) {
        await _storage.write(key: AppConstants.keyFcmToken, value: token);
        await FcmTokenService().saveToken(token);
      } else {
        debugPrint('PushNotificationService: FCM token is null');
      }
    } catch (e) {
      debugPrint('PushNotificationService: failed to save token - $e');
    }
  }

  static Future<void> _onTokenRefresh(String token) async {
    try {
      await _storage.write(key: AppConstants.keyFcmToken, value: token);
      await FcmTokenService().saveToken(token);
    } catch (e) {
      debugPrint('PushNotificationService: failed on token refresh - $e');
    }
  }

  static Future<void> _onForegroundMessage(RemoteMessage message) async {
    await _showLocalNotificationFromMessage(message);
  }

  /// الضغط على الإشعار وهو في الخلفية (Background → Foreground)
  static void _onNotificationOpenedApp(RemoteMessage message) {
    _handleNotificationNavigation(message.data);
  }

  /// الضغط على local notification (في الـ Foreground)
  static void _onLocalNotificationTapped(NotificationResponse response) {
    if (response.payload != null && response.payload!.isNotEmpty) {
      String? link;
      try {
        final decoded = jsonDecode(response.payload!);
        if (decoded is Map<String, dynamic>) {
          link = decoded['link'] as String?;
        }
      } catch (_) {
        // Backward compatibility: older payload كان نص الرابط مباشرة.
        link = response.payload;
      }

      final appRoute = NotificationNavigationService.webLinkToAppRoute(link);
      NotificationNavigationService.instance.handleRoute(appRoute);
    }
  }

  /// تحويل بيانات الإشعار لمسار تطبيق والتنقل إليه
  static void _handleNotificationNavigation(Map<String, dynamic> data) {
    final link = data['link'] as String?;
    final appRoute = NotificationNavigationService.webLinkToAppRoute(link);
    NotificationNavigationService.instance.handleRoute(appRoute);
  }

  /// عرض Local Notification من رسالة FCM سواء فيها notification payload
  /// أو data-only payload (لا يظهر تلقائياً خارج التطبيق).
  static Future<void> showBackgroundNotification(RemoteMessage message) async {
    await _ensureLocalNotificationsInitialized();
    await _showLocalNotificationFromMessage(message);
  }

  static Future<void> _ensureLocalNotificationsInitialized() async {
    if (_localNotificationsInitialized) return;

    // يلزم تهيئة Firebase في isolate الخلفية قبل استخدام أي plugin مرتبط به.
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel);

    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onLocalNotificationTapped,
    );
    _localNotificationsInitialized = true;
  }

  static Future<void> _showLocalNotificationFromMessage(
    RemoteMessage message,
  ) async {
    final notification = message.notification;

    final title =
        notification?.title ?? (message.data['title'] as String?) ?? 'DEX';
    final body = notification?.body ?? (message.data['body'] as String?) ?? '';

    // لا تعرض إشعاراً فارغاً.
    if (title.trim().isEmpty && body.trim().isEmpty) return;

    final payload = message.data['link'] as String?;

    // استخدام notification_id من الـ data إن وُجد، وإلا hash من message.messageId
    // لتجنب إلغاء إشعارات متزامنة لها نفس العنوان (hashCode collision)
    final notifIdStr = message.data['notification_id'] as String?;
    final notifId = notifIdStr != null
        ? notifIdStr.hashCode.abs() % 0x7FFFFFFF
        : (message.messageId?.hashCode ?? message.hashCode).abs() % 0x7FFFFFFF;

    await _localNotifications.show(
      notifId,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          // Small icon: أبيض شفاف (إجباري من Android 5+) — Vector XML في drawable/
          icon: 'ic_notification',
          // Large icon from project assets copied into Android drawable resources.
          largeIcon:
              const DrawableResourceAndroidBitmap('ic_notification_large'),
          color: const Color(0xFF001E28),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          // iOS يستخدم أيقونة التطبيق تلقائياً من Xcode assets (iconifrectangel.png)
        ),
      ),
      // نحفظ الـ link فقط لأن local notification payload يقبل String.
      payload: payload == null
          ? null
          : jsonEncode(<String, String>{'link': payload}),
    );
  }
}

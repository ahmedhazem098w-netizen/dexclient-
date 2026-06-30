import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'config/supabase_config.dart';
import 'services/push_notification_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // data-only messages فقط — notification messages بيعرضها النظام تلقائياً
  // بالأيقونة المضبوطة في الـ manifest (default_notification_icon).
  // لو عرضناها هنا كمان → إشعارين مكررين.
  if (message.notification == null) {
    await PushNotificationService.showBackgroundNotification(message);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final stopwatch = Stopwatch()..start();

  // ── تشغيل Supabase + Firebase بالتوازي ──────────────────────────────────
  // الفيديو أصبح يشتغل Native في SplashActivity — مش محتاجين video_player هنا
  await Future.wait([
    _initSupabase(),
    _initFirebaseCore(),
  ]);

  debugPrint(
      '🚀 [Startup] Core init done in ${stopwatch.elapsedMilliseconds}ms');
  runApp(const ProviderScope(child: DexClientApp()));
}

// ── تهيئة Supabase ───────────────────────────────────────────────────────────
Future<void> _initSupabase() async {
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
    realtimeClientOptions: const RealtimeClientOptions(eventsPerSecond: 2),
  );
}

// ── تهيئة Firebase Core فقط (بدون Push init الثقيل) ──────────────────────────
Future<void> _initFirebaseCore() async {
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  } catch (e, stackTrace) {
    debugPrint('main: Firebase core init failed - $e');
    debugPrintStack(stackTrace: stackTrace);
  }
}

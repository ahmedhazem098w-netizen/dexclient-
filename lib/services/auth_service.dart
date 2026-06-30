import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_constants.dart';
import 'fcm_token_service.dart';
import 'push_notification_service.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;
  static const _storage = FlutterSecureStorage();

  /// تسجيل الدخول بالبريد وكلمة المرور
  Future<AuthResponse> signIn(String email, String password) async {
    return await _supabase.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// تسجيل الخروج + حذف FCM token الجهاز الحالي فقط (لا يؤثر على الأجهزة الأخرى)
  Future<void> signOut() async {
    try {
      await _supabase.removeAllChannels();
    } catch (_) {}

    try {
      final token = await PushNotificationService.takeTokenForSignOut() ??
          await _storage.read(key: AppConstants.keyFcmToken);
      if (token != null) {
        await FcmTokenService().deleteToken(token);
        await _storage.delete(key: AppConstants.keyFcmToken);
      }
    } catch (_) {
      // لا نوقف عملية الخروج لو فشل حذف التوكن
    }
    await _supabase.auth.signOut();
  }

  /// إرسال إيميل إعادة تعيين كلمة المرور
  Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email.trim());
  }

  /// Stream لحالة الـ Auth (تغيرات الجلسة)
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  /// الجلسة الحالية
  Session? get currentSession => _supabase.auth.currentSession;

  /// المستخدم الحالي
  User? get currentUser => _supabase.auth.currentUser;
}

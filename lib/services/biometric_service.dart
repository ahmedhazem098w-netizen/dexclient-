import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// خدمة المصادقة البيومترية (Face ID / Fingerprint)
class BiometricService {
  static final BiometricService instance = BiometricService._();
  BiometricService._();

  final LocalAuthentication _localAuth = LocalAuthentication();

  /// هل الجهاز يدعم البيومترية؟
  Future<bool> isAvailable() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      return canCheck && isSupported;
    } catch (_) {
      return false;
    }
  }

  /// أنواع البيومترية المتاحة على الجهاز
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (_) {
      return [];
    }
  }

  /// طلب المصادقة البيومترية
  /// يعيد true عند النجاح، false عند الرفض أو الفشل
  Future<bool> authenticate({
    String reason = 'يرجى التحقق من هويتك للوصول للتطبيق',
  }) async {
    try {
      return await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, // يسمح بـ PIN كبديل
          sensitiveTransaction: false,
        ),
      );
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// إلغاء محاولة المصادقة الجارية
  Future<void> stopAuthentication() async {
    try {
      await _localAuth.stopAuthentication();
    } catch (_) {}
  }
}

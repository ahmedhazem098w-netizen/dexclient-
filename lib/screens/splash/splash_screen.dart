import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/client_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/session_cleanup_provider.dart';
import '../../services/biometric_service.dart';
import '../../services/force_update_service.dart';

/// SplashScreen في Flutter — الفيديو شغّله SplashActivity (Native) بالفعل.
/// هنا بس بنتحقق من الجلسة وننتقل للشاشة الصح.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // ننتقل بعد اكتمال الـ build الأول — context.go() أثناء initState
    // بيسبب "setState() called during build" لأن GoRouter بيحاول يحدّث
    // الـ Router widget وهو لسه بيتبنى. addPostFrameCallback بيضمن إن
    // الـ frame الأول خلص قبل أي navigation.
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkSession());
  }

  // ─────────────────────────────────────────────────────────────────────────
  // منطق التحقق من الجلسة
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> _checkSession() async {
    if (!mounted) return;

    final session = ref.read(currentSessionProvider);

    if (session == null) {
      if (mounted) context.go(AppRoutes.login);
      return;
    }

    try {
      final clientId = await ref.read(clientServiceProvider).getClientId();
      if (!mounted) return;

      if (clientId == null) {
        await signOutAndClearSession(ref);
        if (mounted) _showNotClientDialog();
        return;
      }

      // مهم: الـ biometric لازم يخلص قبل فتح dashboard
      final biometricEnabled = ref.read(biometricEnabledProvider);
      if (biometricEnabled) {
        final available = await BiometricService.instance.isAvailable();
        if (!mounted) return;

        if (available) {
          final ok = await BiometricService.instance.authenticate();
          if (!mounted) return;

          if (!ok) {
            _showBiometricFailedDialog();
            return;
          }
        }
      }

      // مهم: force update لازم يخلص قبل فتح dashboard لو هو mandatory
      final isForceUpdate = await ForceUpdateService.instance.check(context);
      if (!mounted) return;

      if (isForceUpdate) return;

      context.go(AppRoutes.dashboard);
    } catch (_) {
      if (!mounted) return;

      final connectivity = await Connectivity().checkConnectivity();
      final hasNetwork = connectivity.any((r) => r != ConnectivityResult.none);

      if (!mounted) return;

      if (!hasNetwork) {
        _showNetworkErrorDialog();
      } else {
        context.go(AppRoutes.login);
      }
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Dialogs
  // ─────────────────────────────────────────────────────────────────────────

  void _showNetworkErrorDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('لا يوجد اتصال بالإنترنت'),
        content: const Text('تحقق من اتصالك بالإنترنت ثم أعد المحاولة.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Future.delayed(
                const Duration(milliseconds: 300),
                _checkSession,
              );
            },
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  void _showNotClientDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('غير مصرح'),
        content: const Text(
          'هذا التطبيق مخصص للعملاء فقط.\nحسابك لا ينتمي لدور العميل.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go(AppRoutes.login);
            },
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  void _showBiometricFailedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('فشل التحقق البيومتري'),
        content: const Text(
          'لم يتم التحقق من هويتك. أعد المحاولة أو استخدم كلمة المرور.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _checkSession();
            },
            child: const Text('إعادة المحاولة'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await signOutAndClearSession(ref);
              if (mounted) context.go(AppRoutes.login);
            },
            child: const Text(
              'تسجيل الخروج',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Build — أسود بسيط (الفيديو يُعوّض عن أي splash بصري)
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox.shrink(),
    );
  }
}

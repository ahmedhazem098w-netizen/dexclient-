import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/pwa/ios_pwa_preferences.dart';
import '../../core/pwa/ios_pwa_service.dart';
import '../../core/pwa/ios_pwa_state.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import 'install_dex_ios_sheet.dart';

class IosPwaOnboardingHost extends ConsumerStatefulWidget {
  const IosPwaOnboardingHost({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  ConsumerState<IosPwaOnboardingHost> createState() =>
      _IosPwaOnboardingHostState();
}

class _IosPwaOnboardingHostState extends ConsumerState<IosPwaOnboardingHost> {
  static const _showDelay = Duration(milliseconds: 800);
  static const _service = IosPwaService();

  bool _hasChecked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowGuide());
  }

  Future<void> _maybeShowGuide() async {
    if (_hasChecked || !kIsWeb) return;
    _hasChecked = true;

    await Future<void>.delayed(_showDelay);
    if (!mounted) return;

    final authState = ref.read(authStateProvider);
    if (authState.isLoading || authState.hasError) return;
    if (ref.read(loginProvider).isLoading) return;

    final state = _service.detectState();
    if (state != IosPwaState.safariBrowser &&
        state != IosPwaState.inAppBrowser) {
      return;
    }

    try {
      final preferences = await ref.read(sharedPreferencesProvider.future);
      final promptPreferences = IosPwaPreferences(preferences);
      if (!promptPreferences.shouldShow() || !mounted) return;

      final route = ModalRoute.of(context);
      if (route != null && !route.isCurrent) return;
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }

      final result = await showModalBottomSheet<IosPwaSheetAction>(
        context: context,
        useRootNavigator: true,
        useSafeArea: true,
        isScrollControlled: true,
        isDismissible: true,
        enableDrag: true,
        backgroundColor: Colors.transparent,
        builder: (_) => InstallDexIosSheet(
          state: state,
          onCopyLink: _copyCurrentLink,
        ),
      );

      if (result == IosPwaSheetAction.hideForThirtyDays) {
        await promptPreferences.dismissFor(IosPwaPreferences.hideNowSnooze);
      } else {
        // Includes explicit "understood", swipe-down, and barrier dismissal.
        await promptPreferences.dismissFor(
          IosPwaPreferences.understoodSnooze,
        );
      }
    } catch (_) {
      // Install guidance is optional and must never interrupt the app flow.
    }
  }

  Future<void> _copyCurrentLink() async {
    final url = _service.currentPageUrl();
    if (url == null || !mounted) {
      _showCopyMessage('تعذر نسخ الرابط. انسخه يدويًا من شريط العنوان.');
      return;
    }

    try {
      await Clipboard.setData(ClipboardData(text: url));
      if (mounted) {
        _showCopyMessage('تم نسخ الرابط. افتحه في Safari.');
      }
    } catch (_) {
      if (mounted) {
        _showCopyMessage('تعذر نسخ الرابط. انسخه يدويًا من شريط العنوان.');
      }
    }
  }

  void _showCopyMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

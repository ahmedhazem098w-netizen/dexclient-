import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../core/pwa/ios_pwa_state.dart';

enum IosPwaSheetAction {
  understood,
  hideForThirtyDays,
}

class InstallDexIosSheet extends StatelessWidget {
  const InstallDexIosSheet({
    super.key,
    required this.state,
    required this.onCopyLink,
  });

  final IosPwaState state;
  final Future<void> Function() onCopyLink;

  bool get _isInAppBrowser => state == IosPwaState.inAppBrowser;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Semantics(
        namesRoute: true,
        label: _isInAppBrowser
            ? 'افتح DEX في Safari أولًا'
            : 'استخدم DEX كتطبيق على هاتفك',
        child: Material(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outline.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          'assets/icons/apple-touch-icon.png',
                          width: 56,
                          height: 56,
                          semanticLabel: 'أيقونة تطبيق DEX',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            _isInAppBrowser
                                ? 'افتح DEX في Safari أولًا'
                                : 'استخدم DEX كتطبيق على هاتفك',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: 'إغلاق',
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isInAppBrowser
                        ? 'لتثبيت DEX على الشاشة الرئيسية واستخدامه كتطبيق، افتح الرابط من متصفح Safari.'
                        : 'ثبّت DEX على الشاشة الرئيسية للوصول الأسرع وتجربة أقرب للتطبيقات.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_isInAppBrowser)
                    const _SafariNotice()
                  else
                    const Column(
                      children: [
                        _InstallStep(
                          icon: Icons.ios_share_rounded,
                          text: '1. اضغط زر المشاركة في Safari.',
                          semanticsLabel:
                              'الخطوة الأولى: اضغط زر المشاركة في Safari.',
                        ),
                        SizedBox(height: 10),
                        _InstallStep(
                          icon: Icons.add_box_outlined,
                          text: '2. اختر Add to Home Screen.',
                          semanticsLabel:
                              'الخطوة الثانية: اختر Add to Home Screen.',
                        ),
                        SizedBox(height: 10),
                        _InstallStep(
                          assetIcon: 'assets/icons/apple-touch-icon.png',
                          text:
                              '3. اضغط Add لتظهر أيقونة DEX على الشاشة الرئيسية.',
                          semanticsLabel:
                              'الخطوة الثالثة: اضغط Add لتظهر أيقونة DEX على الشاشة الرئيسية.',
                        ),
                      ],
                    ),
                  const SizedBox(height: 22),
                  if (_isInAppBrowser) ...[
                    ElevatedButton.icon(
                      onPressed: onCopyLink,
                      icon: const Icon(Icons.copy_rounded),
                      label: const Text('نسخ الرابط'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(
                        IosPwaSheetAction.understood,
                      ),
                      child: const Text('فهمت'),
                    ),
                  ] else ...[
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(
                        IosPwaSheetAction.understood,
                      ),
                      child: const Text('فهمت'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(
                        IosPwaSheetAction.hideForThirtyDays,
                      ),
                      child: const Text('لا تظهر هذه الرسالة الآن'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SafariNotice extends StatelessWidget {
  const _SafariNotice();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: 'انسخ الرابط ثم افتحه يدويًا في متصفح Safari.',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.explore_rounded,
                color: AppColors.primaryForeground,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'انسخ الرابط، ثم افتح Safari والصقه في شريط العنوان.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InstallStep extends StatelessWidget {
  const _InstallStep({
    this.icon,
    this.assetIcon,
    required this.text,
    required this.semanticsLabel,
  });

  final IconData? icon;
  final String? assetIcon;
  final String text;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.colorScheme.outline),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: assetIcon == null
                  ? Icon(icon, color: AppColors.primary, size: 24)
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(assetIcon!, width: 30, height: 30),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

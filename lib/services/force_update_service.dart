import 'dart:io';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

/// خدمة فحص التحديث الإجباري
/// تفحص جدول app_config في Supabase وتقارن الإصدار الحالي
class ForceUpdateService {
  static final ForceUpdateService instance = ForceUpdateService._();
  ForceUpdateService._();

  final SupabaseClient _supabase = Supabase.instance.client;

  /// فحص الإصدار عند فتح التطبيق.
  /// يعيد [true] إذا كان التحديث إجبارياً (يجب وقف التنقل للداشبورد).
  Future<bool> check(BuildContext context) async {
    try {
      final info = await PackageInfo.fromPlatform();
      final currentVersion = info.version;
      final platform = Platform.isIOS ? 'ios' : 'android';

      final data = await _supabase
          .from('app_config')
          .select('min_version, latest_version, update_message, store_url')
          .eq('platform', platform)
          .maybeSingle();

      if (data == null || !context.mounted) return false;

      final minVersion = data['min_version'] as String? ?? '0.0.0';
      final latestVersion = data['latest_version'] as String? ?? '0.0.0';
      final updateMessage = data['update_message'] as String? ??
          'يوجد تحديث جديد للتطبيق. يرجى التحديث للاستمرار.';
      final storeUrl = data['store_url'] as String?;

      if (_isVersionLower(currentVersion, minVersion)) {
        // تحديث إجباري — لا يوجد زر إغلاق
        if (context.mounted) {
          _showForceUpdateDialog(
            context,
            message: updateMessage,
            storeUrl: storeUrl,
          );
        }
        return true; // يوقف التنقل إلى الداشبورد
      } else if (_isVersionLower(currentVersion, latestVersion)) {
        // تحديث اختياري — لا يوقف التنقل
        if (context.mounted) {
          _showOptionalUpdateDialog(context, storeUrl: storeUrl);
        }
      }
    } catch (_) {
      // فشل الفحص → نتجاهل الخطأ ولا نوقف المستخدم
    }
    return false;
  }

  /// مقارنة إصدارات semver (1.2.3)
  /// يعيد true إذا كان [current] أصغر من [target]
  bool _isVersionLower(String current, String target) {
    try {
      final c = current.split('.').map(int.parse).toList();
      final t = target.split('.').map(int.parse).toList();

      // نسوّي الطول
      while (c.length < 3) c.add(0);
      while (t.length < 3) t.add(0);

      for (int i = 0; i < 3; i++) {
        if (c[i] < t[i]) return true;
        if (c[i] > t[i]) return false;
      }
      return false; // متساويان
    } catch (_) {
      return false;
    }
  }

  void _showForceUpdateDialog(
    BuildContext context, {
    required String message,
    String? storeUrl,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false, // لا يُغلق بالضغط خارجه
      builder: (ctx) => PopScope(
        canPop: false, // يمنع زر الرجوع
        child: AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.system_update_rounded, color: Color(0xFF8B5CF6)),
              SizedBox(width: 8),
              Text('تحديث مطلوب'),
            ],
          ),
          content: Text(message),
          actions: [
            if (storeUrl != null)
              ElevatedButton.icon(
                onPressed: () => _openStore(storeUrl),
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('تحديث الآن'),
              ),
          ],
        ),
      ),
    );
  }

  void _showOptionalUpdateDialog(BuildContext context, {String? storeUrl}) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.new_releases_outlined, color: Color(0xFF8B5CF6)),
            SizedBox(width: 8),
            Text('تحديث متاح'),
          ],
        ),
        content: const Text(
          'يوجد إصدار جديد من التطبيق. هل تريد التحديث الآن؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('لاحقاً'),
          ),
          if (storeUrl != null)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _openStore(storeUrl);
              },
              child: const Text('تحديث الآن'),
            ),
        ],
      ),
    );
  }

  Future<void> _openStore(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

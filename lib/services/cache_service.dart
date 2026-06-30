import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_constants.dart';

/// طبقة تخزين مؤقت بسيطة باستخدام SharedPreferences
/// تُستخدم لعرض بيانات محفوظة عند انقطاع الاتصال
class CacheService {
  static final CacheService instance = CacheService._();
  CacheService._();

  // مدة صلاحية الكاش
  static const Duration _dashboardTtl = Duration(minutes: 15);
  static const Duration _tasksTtl = Duration(minutes: 30);
  static const Duration _accountTtl = Duration(minutes: 30);

  static Duration ttlFor(String key) {
    if (key == AppConstants.keyCacheDashboard) return _dashboardTtl;
    if (key == AppConstants.keyCacheTasks) return _tasksTtl;
    if (key == AppConstants.keyCacheAccount) return _accountTtl;
    return _dashboardTtl;
  }

  // ─── حفظ ──────────────────────────────────────────────────────────────────

  Future<void> saveJson(
    SharedPreferences prefs,
    String key,
    dynamic data,
  ) async {
    final json = jsonEncode(data);
    await prefs.setString(key, json);
    await prefs.setInt(
      AppConstants.keyCacheTimestamp + key,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  // ─── قراءة ────────────────────────────────────────────────────────────────

  dynamic readJson(SharedPreferences prefs, String key) {
    final raw = prefs.getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  /// يعيد null إذا انتهت صلاحية الكاش
  dynamic readJsonIfFresh(SharedPreferences prefs, String key) {
    if (!isFresh(prefs, key)) return null;
    return readJson(prefs, key);
  }

  // ─── حذاثة الكاش ─────────────────────────────────────────────────────────

  bool isFresh(SharedPreferences prefs, String key) {
    final ts = prefs.getInt(AppConstants.keyCacheTimestamp + key);
    if (ts == null) return false;
    final age =
        DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(ts));
    return age < ttlFor(key);
  }

  /// وقت آخر تحديث بشكل نصي (مثل: "منذ 5 دقائق")
  String? lastUpdatedLabel(SharedPreferences prefs, String key) {
    final ts = prefs.getInt(AppConstants.keyCacheTimestamp + key);
    if (ts == null) return null;
    final dt = DateTime.fromMillisecondsSinceEpoch(ts);
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'للتو';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    return 'منذ ${diff.inDays} يوم';
  }

  // ─── حذف ──────────────────────────────────────────────────────────────────

  Future<void> clear(SharedPreferences prefs, String key) async {
    await prefs.remove(key);
    await prefs.remove(AppConstants.keyCacheTimestamp + key);
  }

  Future<void> clearAll(SharedPreferences prefs) async {
    for (final key in [
      AppConstants.keyCacheDashboard,
      AppConstants.keyCacheTasks,
      AppConstants.keyCacheAccount,
    ]) {
      await clear(prefs, key);
    }
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_constants.dart';
import '../services/cache_service.dart';
import 'locale_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Dashboard cache — يخزّن requestStats
// ─────────────────────────────────────────────────────────────────────────────

/// يحفظ requestStats في الكاش
Future<void> cacheDashboardStats(
  SharedPreferences prefs,
  Map<String, int> stats,
) async {
  await CacheService.instance.saveJson(
    prefs,
    AppConstants.keyCacheDashboard,
    stats,
  );
}

/// يقرأ requestStats من الكاش (إذا كان طازجاً)
Map<String, int>? readDashboardStatsCache(SharedPreferences prefs) {
  final raw = CacheService.instance
      .readJsonIfFresh(prefs, AppConstants.keyCacheDashboard);
  if (raw == null) return null;
  try {
    return Map<String, int>.from(
      (raw as Map).map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
    );
  } catch (_) {
    return null;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Provider لعرض "آخر تحديث: منذ X دقيقة" في الـ UI
// ─────────────────────────────────────────────────────────────────────────────

final dashboardCacheLastUpdatedProvider = Provider<String?>((ref) {
  final prefsAsync = ref.watch(sharedPreferencesProvider);
  return prefsAsync.whenOrNull(
    data: (prefs) => CacheService.instance.lastUpdatedLabel(
      prefs,
      AppConstants.keyCacheDashboard,
    ),
  );
});

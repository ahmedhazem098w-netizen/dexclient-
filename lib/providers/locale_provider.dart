import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_constants.dart';

/// Locale provider — 'ar' أو 'en'
final localeProvider = StateProvider<String>((ref) => 'ar');

/// Theme mode provider — true = dark
final themeModeProvider = StateProvider<bool>((ref) => true);

/// Notifications enabled
final notificationsEnabledProvider = StateProvider<bool>((ref) => true);

/// Notification sound enabled
final notificationSoundProvider = StateProvider<bool>((ref) => true);

/// Biometric auth enabled
final biometricEnabledProvider = StateProvider<bool>((ref) => false);

/// SharedPreferences loader — تُحمَّل مرة واحدة عند بدء التطبيق
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) {
  return SharedPreferences.getInstance();
});

/// تحميل إعدادات المستخدم المحفوظة وتحديث الـ providers الفردية
class SettingsNotifier extends StateNotifier<Map<String, dynamic>> {
  SettingsNotifier(this._ref) : super({});

  final Ref _ref;

  Future<void> load(SharedPreferences prefs) async {
    final locale = prefs.getString(AppConstants.keyLocale) ?? 'ar';
    final isDark = prefs.getBool(AppConstants.keyThemeMode) ?? true;
    final notificationsEnabled =
        prefs.getBool(AppConstants.keyNotificationsEnabled) ?? true;
    final notificationSound =
        prefs.getBool(AppConstants.keyNotificationSound) ?? true;
    final biometricEnabled =
        prefs.getBool(AppConstants.keyBiometricEnabled) ?? false;

    state = {
      AppConstants.keyLocale: locale,
      AppConstants.keyThemeMode: isDark,
      AppConstants.keyNotificationsEnabled: notificationsEnabled,
      AppConstants.keyNotificationSound: notificationSound,
      AppConstants.keyBiometricEnabled: biometricEnabled,
    };

    // تحديث الـ providers الفردية المرتبطة بـ MaterialApp
    _ref.read(localeProvider.notifier).state = locale;
    _ref.read(themeModeProvider.notifier).state = isDark;
    _ref.read(notificationsEnabledProvider.notifier).state =
        notificationsEnabled;
    _ref.read(notificationSoundProvider.notifier).state = notificationSound;
    _ref.read(biometricEnabledProvider.notifier).state = biometricEnabled;
  }

  Future<void> setLocale(SharedPreferences prefs, String locale) async {
    await prefs.setString(AppConstants.keyLocale, locale);
    state = {...state, AppConstants.keyLocale: locale};
    _ref.read(localeProvider.notifier).state = locale;
  }

  Future<void> setThemeMode(SharedPreferences prefs, bool isDark) async {
    await prefs.setBool(AppConstants.keyThemeMode, isDark);
    state = {...state, AppConstants.keyThemeMode: isDark};
    _ref.read(themeModeProvider.notifier).state = isDark;
  }

  Future<void> setNotificationsEnabled(
      SharedPreferences prefs, bool enabled) async {
    await prefs.setBool(AppConstants.keyNotificationsEnabled, enabled);
    state = {...state, AppConstants.keyNotificationsEnabled: enabled};
    _ref.read(notificationsEnabledProvider.notifier).state = enabled;
  }

  Future<void> setNotificationSound(
      SharedPreferences prefs, bool enabled) async {
    await prefs.setBool(AppConstants.keyNotificationSound, enabled);
    state = {...state, AppConstants.keyNotificationSound: enabled};
    _ref.read(notificationSoundProvider.notifier).state = enabled;
  }

  Future<void> setBiometricEnabled(
      SharedPreferences prefs, bool enabled) async {
    await prefs.setBool(AppConstants.keyBiometricEnabled, enabled);
    state = {...state, AppConstants.keyBiometricEnabled: enabled};
    _ref.read(biometricEnabledProvider.notifier).state = enabled;
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, Map<String, dynamic>>(
        (ref) => SettingsNotifier(ref));

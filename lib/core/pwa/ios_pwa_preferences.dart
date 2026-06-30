import 'package:shared_preferences/shared_preferences.dart';

class IosPwaPreferences {
  IosPwaPreferences(
    this._preferences, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static const int currentGuideVersion = 1;
  static const String dismissedAtKey = 'ios_pwa_install_hint_dismissed_at';
  static const String versionKey = 'ios_pwa_install_hint_version';
  static const String _snoozeDaysKey = 'ios_pwa_install_hint_snooze_days';

  static const Duration understoodSnooze = Duration(days: 14);
  static const Duration hideNowSnooze = Duration(days: 30);

  final SharedPreferences _preferences;
  final DateTime Function() _now;

  bool shouldShow() {
    if (_preferences.getInt(versionKey) != currentGuideVersion) {
      return true;
    }

    final dismissedAtMilliseconds = _preferences.getInt(dismissedAtKey);
    final snoozeDays = _preferences.getInt(_snoozeDaysKey);
    if (dismissedAtMilliseconds == null || snoozeDays == null) {
      return true;
    }

    final dismissedAt = DateTime.fromMillisecondsSinceEpoch(
      dismissedAtMilliseconds,
      isUtc: true,
    );
    final showAgainAt = dismissedAt.add(Duration(days: snoozeDays));
    return !_now().toUtc().isBefore(showAgainAt);
  }

  Future<void> dismissFor(Duration duration) async {
    final days = duration.inDays;
    await Future.wait([
      _preferences.setInt(
        dismissedAtKey,
        _now().toUtc().millisecondsSinceEpoch,
      ),
      _preferences.setInt(versionKey, currentGuideVersion),
      _preferences.setInt(_snoozeDaysKey, days),
    ]);
  }
}

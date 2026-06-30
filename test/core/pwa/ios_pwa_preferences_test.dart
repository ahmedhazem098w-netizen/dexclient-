import 'package:dex_client_app/core/pwa/ios_pwa_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('IosPwaPreferences', () {
    late DateTime now;
    late SharedPreferences preferences;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      preferences = await SharedPreferences.getInstance();
      now = DateTime.utc(2026, 7, 1, 12);
    });

    IosPwaPreferences subject() => IosPwaPreferences(
          preferences,
          now: () => now,
        );

    test('shows a guide that has never been dismissed', () {
      expect(subject().shouldShow(), isTrue);
    });

    test('understood action snoozes the guide for fourteen days', () async {
      await subject().dismissFor(IosPwaPreferences.understoodSnooze);

      now = now.add(const Duration(days: 13, hours: 23));
      expect(subject().shouldShow(), isFalse);

      now = now.add(const Duration(hours: 1));
      expect(subject().shouldShow(), isTrue);
    });

    test('hide-now action snoozes the guide for thirty days', () async {
      await subject().dismissFor(IosPwaPreferences.hideNowSnooze);

      now = now.add(const Duration(days: 29));
      expect(subject().shouldShow(), isFalse);

      now = now.add(const Duration(days: 1));
      expect(subject().shouldShow(), isTrue);
    });

    test('a new guide version ignores the old dismissal', () async {
      await preferences.setInt(
        IosPwaPreferences.versionKey,
        IosPwaPreferences.currentGuideVersion - 1,
      );
      await preferences.setInt(
        IosPwaPreferences.dismissedAtKey,
        now.millisecondsSinceEpoch,
      );

      expect(subject().shouldShow(), isTrue);
    });
  });
}

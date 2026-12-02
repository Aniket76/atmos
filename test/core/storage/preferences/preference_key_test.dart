import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/storage/preferences/preference_key.dart';

void main() {
  group('PreferenceKey', () {
    test('stores the documented keys under their exact names, since renaming '
        'one loses what users saved', () {
      expect(PreferenceKey.values.map((key) => key.name), [
        'units',
        'themeMode',
        'locale',
        'onboardingCompleted',
        'homeCity',
      ]);
    });

    test('allows every key, and only those', () {
      expect(PreferenceKey.allowList, {
        'units',
        'themeMode',
        'locale',
        'onboardingCompleted',
        'homeCity',
      });
    });
  });
}

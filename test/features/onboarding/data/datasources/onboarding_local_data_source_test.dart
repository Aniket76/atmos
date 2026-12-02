import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/storage/preferences/preference_key.dart';
import 'package:weather_app/core/storage/preferences/preferences_store.dart';
import 'package:weather_app/features/onboarding/data/datasources/onboarding_local_data_source.dart';

import '../../../../helpers/failing_preferences.dart';

void main() {
  // Built the same way as RegisterModule.preferences, over whatever platform
  // is installed, like a fresh app launch.
  Future<OnboardingLocalDataSource> dataSourceOnPlatform() async =>
      OnboardingLocalDataSource(
        PreferencesStore(
          await SharedPreferencesWithCache.create(
            cacheOptions: SharedPreferencesWithCacheOptions(
              allowList: PreferenceKey.allowList,
            ),
          ),
        ),
      );

  // A fresh store on [saved] values.
  Future<OnboardingLocalDataSource> dataSourceWith(Map<String, Object> saved) {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(saved);
    return dataSourceOnPlatform();
  }

  group('OnboardingLocalDataSource', () {
    test('is false when nothing is saved', () async {
      expect((await dataSourceWith({})).isCompleted(), isFalse);
    });

    test('is true when saved as true', () async {
      final dataSource = await dataSourceWith({'onboardingCompleted': true});

      expect(dataSource.isCompleted(), isTrue);
    });

    test('is false when saved as false', () async {
      final dataSource = await dataSourceWith({'onboardingCompleted': false});

      expect(dataSource.isCompleted(), isFalse);
    });

    test('complete saves onboardingCompleted as true', () async {
      final dataSource = await dataSourceWith({});

      await dataSource.complete();

      expect(dataSource.isCompleted(), isTrue);
      expect((await dataSourceOnPlatform()).isCompleted(), isTrue);
    });

    test('complete throws a CacheException when the write fails', () async {
      SharedPreferencesAsyncPlatform.instance = FailingPreferences();
      final dataSource = await dataSourceOnPlatform();

      await expectLater(dataSource.complete(), throwsA(isA<CacheException>()));
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:weather_app/core/storage/preferences/preference_key.dart';
import 'package:weather_app/core/storage/preferences/preferences_store.dart';
import 'package:weather_app/features/onboarding/data/datasources/onboarding_local_data_source.dart';

void main() {
  // Built the same way as RegisterModule.preferences, on [saved] values.
  Future<OnboardingLocalDataSource> dataSourceWith(
    Map<String, Object> saved,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(saved);
    return OnboardingLocalDataSource(
      PreferencesStore(
        await SharedPreferencesWithCache.create(
          cacheOptions: SharedPreferencesWithCacheOptions(
            allowList: PreferenceKey.allowList,
          ),
        ),
      ),
    );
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
  });
}

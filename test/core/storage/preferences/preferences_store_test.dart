import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/storage/preferences/preference_key.dart';
import 'package:weather_app/core/storage/preferences/preferences_store.dart';

void main() {
  // Built the same way as RegisterModule.preferences.
  Future<PreferencesStore> createStore() async => PreferencesStore(
    await SharedPreferencesWithCache.create(
      cacheOptions: SharedPreferencesWithCacheOptions(
        allowList: PreferenceKey.allowList,
      ),
    ),
  );

  group('PreferencesStore', () {
    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
    });

    test('returns null for keys never saved', () async {
      final store = await createStore();

      for (final key in PreferenceKey.values) {
        expect(store.getString(key), isNull, reason: key.name);
      }
      expect(store.getBool(PreferenceKey.onboardingCompleted), isNull);
    });

    test('reads values saved in an earlier session synchronously', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData({
            'units': 'imperial',
            'onboardingCompleted': true,
            'unrelated': 'not loaded',
          });

      final store = await createStore();

      expect(store.getString(PreferenceKey.units), 'imperial');
      expect(store.getBool(PreferenceKey.onboardingCompleted), isTrue);
    });

    test('saves a string, readable at once and in the next session', () async {
      final store = await createStore();

      await store.setString(PreferenceKey.homeCity, '{"name":"Pune"}');

      expect(store.getString(PreferenceKey.homeCity), '{"name":"Pune"}');
      final next = await createStore();
      expect(next.getString(PreferenceKey.homeCity), '{"name":"Pune"}');
    });

    test('saves a bool, readable at once and in the next session', () async {
      final store = await createStore();

      await store.setBool(PreferenceKey.onboardingCompleted, value: true);

      expect(store.getBool(PreferenceKey.onboardingCompleted), isTrue);
      final next = await createStore();
      expect(next.getBool(PreferenceKey.onboardingCompleted), isTrue);
    });

    test('removes a value, now and in the next session', () async {
      final store = await createStore();
      await store.setString(PreferenceKey.locale, 'hi');

      await store.remove(PreferenceKey.locale);

      expect(store.getString(PreferenceKey.locale), isNull);
      final next = await createStore();
      expect(next.getString(PreferenceKey.locale), isNull);
    });

    test('removes only the given key', () async {
      final store = await createStore();
      await store.setString(PreferenceKey.locale, 'hi');
      await store.setString(PreferenceKey.units, 'metric');

      await store.remove(PreferenceKey.locale);

      expect(store.getString(PreferenceKey.units), 'metric');
    });
  });

  group('PreferencesStore when the platform write fails', () {
    late PreferencesStore store;

    setUp(() async {
      SharedPreferencesAsyncPlatform.instance = _FailingPreferences();
      store = await createStore();
    });

    final cacheException = isA<CacheException>().having(
      (e) => e.message,
      'message',
      allOf(contains('"themeMode"'), contains('disk full')),
    );

    test('setString throws a CacheException naming the key', () {
      expect(
        () => store.setString(PreferenceKey.themeMode, 'dark'),
        throwsA(cacheException),
      );
    });

    test('setBool throws a CacheException', () {
      expect(
        () => store.setBool(PreferenceKey.onboardingCompleted, value: true),
        throwsA(isA<CacheException>()),
      );
    });

    test('remove throws a CacheException', () {
      expect(
        () => store.remove(PreferenceKey.themeMode),
        throwsA(cacheException),
      );
    });

    test('keeps the stack trace of the platform error', () async {
      try {
        await store.setString(PreferenceKey.themeMode, 'dark');
        fail('expected a CacheException');
      } on CacheException catch (_, stackTrace) {
        expect(stackTrace.toString(), contains('_FailingPreferences'));
      }
    });
  });
}

/// Loads like an empty store, then fails every write, like a full disk.
base class _FailingPreferences extends InMemorySharedPreferencesAsync {
  new() : super.empty();

  static Never _fail() =>
      throw PlatformException(code: 'write_failed', message: 'disk full');

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async => _fail();

  @override
  Future<bool> setBool(
    String key,
    bool value,
    SharedPreferencesOptions options,
  ) async => _fail();

  @override
  Future<bool> clear(
    ClearPreferencesParameters parameters,
    SharedPreferencesOptions options,
  ) async => _fail();
}

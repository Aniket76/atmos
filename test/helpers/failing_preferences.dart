import 'package:flutter/services.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/types.dart';

/// A SharedPreferences platform that loads like an empty store, then fails
/// every write, like a full disk.
///
/// Set it as `SharedPreferencesAsyncPlatform.instance` before building a
/// `PreferencesStore` to test how data sources handle a failed save.
base class FailingPreferences extends InMemorySharedPreferencesAsync {
  /// Creates an empty store whose writes always fail.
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

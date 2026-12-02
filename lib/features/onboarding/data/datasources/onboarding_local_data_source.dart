import 'package:injectable/injectable.dart';
import 'package:weather_app/core/storage/preferences/preference_key.dart';
import 'package:weather_app/core/storage/preferences/preferences_store.dart';

/// Reads the onboarding flag from SharedPreferences.
@lazySingleton
class OnboardingLocalDataSource {
  /// Creates a data source on [_store].
  new(this._store);

  final PreferencesStore _store;

  /// True once onboarding is finished. Nothing saved means a fresh install.
  bool isCompleted() =>
      _store.getBool(PreferenceKey.onboardingCompleted) ?? false;
}

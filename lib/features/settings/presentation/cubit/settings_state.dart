import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

part 'settings_state.freezed.dart';

/// One-shot feedback the page shows as a snackbar.
@freezed
sealed class SettingsNotice with _$SettingsNotice {
  /// Clear cache finished.
  const factory cacheCleared() = SettingsCacheClearedNotice;

  /// A save or the cache clear failed with [failure].
  const factory failed(Failure failure) = SettingsFailedNotice;
}

/// State of the Settings page (not the app-wide preferences).
@freezed
abstract class SettingsState with _$SettingsState {
  /// Creates the state; the defaults are "nothing read yet".
  const factory({
    /// The saved home city, or null when none is saved or it can't be read.
    City? homeCity,

    /// False until the first read, so the tile doesn't flash "Not set".
    @Default(false) bool isHomeCityLoaded,

    /// Whether Clear cache is running; a second request is ignored.
    @Default(false) bool isClearingCache,

    /// Feedback to show once, or null. Cleared on the next emission.
    SettingsNotice? notice,
  }) = _SettingsState;
}

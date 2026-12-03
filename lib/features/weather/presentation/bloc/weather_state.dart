import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';

part 'weather_state.freezed.dart';

/// What the Home screen shows.
@freezed
sealed class WeatherState with _$WeatherState {
  /// Nothing has been requested yet.
  const factory initial() = WeatherInitial;

  /// Resolving the location and looking for data; nothing to show yet.
  const factory loading() = WeatherLoading;

  /// Weather to show, possibly cached or stale.
  const factory loaded({
    /// The weather on screen.
    required WeatherBundle bundle,

    /// The moment this state was built, so widgets stay pure about time.
    required DateTime now,

    /// A fetch is running behind the content.
    @Default(false) bool isRefreshing,

    /// Why the last refresh failed. The content stays on screen.
    Failure? refreshFailure,
  }) = WeatherLoaded;

  /// There is no GPS and no saved home city.
  const factory noLocation({
    /// The permission dialog is open.
    @Default(false) bool isRequesting,

    /// Set to `LocationPermanentlyDeniedFailure` or
    /// `LocationServiceDisabledFailure` when only system settings can help.
    Failure? blockedBy,
  }) = WeatherNoLocation;

  /// Nothing could be loaded and there is nothing to fall back on.
  const factory error(Failure failure) = WeatherError;
}

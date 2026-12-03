import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

part 'weather_event.freezed.dart';

/// What the Home screen asks `WeatherBloc` to do.
@freezed
sealed class WeatherEvent with _$WeatherEvent {
  /// Load weather for the current location: first load, Retry, or after a
  /// location change. A newer request replaces one still running.
  const factory requested() = WeatherRequested;

  /// Pull to refresh. Dropped while a refresh is running.
  const factory refreshed() = WeatherRefreshed;

  /// "Enable location" on the empty state. Dropped while one is running.
  const factory locationAccessRequested() = WeatherLocationAccessRequested;

  /// Search returned a [city] to use as the home city.
  const factory homeCityPicked(City city) = WeatherHomeCityPicked;

  /// Open this app's page in system settings.
  const factory appSettingsRequested() = WeatherAppSettingsRequested;

  /// Open the system location settings.
  const factory locationSettingsRequested() = WeatherLocationSettingsRequested;
}

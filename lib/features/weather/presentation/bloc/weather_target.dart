import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

part 'weather_target.freezed.dart';

/// Which place a `WeatherBloc` shows weather for. Fixed for the Bloc's life.
@freezed
sealed class WeatherTarget with _$WeatherTarget {
  /// Home (F3): the device location, else the saved home city.
  const factory currentLocation() = CurrentLocationTarget;

  /// City weather (F4): one chosen [city].
  const factory city(City city) = CityTarget;
}

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/core/error/failures.dart';

part 'result.freezed.dart';

/// The outcome of a repository call: a value or a [Failure], never a thrown
/// exception.
///
/// Read it with an exhaustive `switch`:
///
/// ```dart
/// switch (await fetchWeather(city)) {
///   case Success(:final value):
///     emit(WeatherState.loaded(value));
///   case Err(:final failure):
///     emit(WeatherState.error(failure));
/// }
/// ```
@freezed
sealed class Result<T> with _$Result<T> {
  /// The operation succeeded with [value].
  const factory success(T value) = Success<T>;

  /// The operation failed with [failure].
  const factory err(Failure failure) = Err<T>;
}

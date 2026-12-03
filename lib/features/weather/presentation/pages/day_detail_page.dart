import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';

/// One day's detail (F5).
///
/// Placeholder until F5 builds the screen. It takes entities, not a request:
/// no network and no Bloc. [city] is for the "Tuesday · Pune" subtitle and
/// [utcOffset] is for slot times in the city's time (D4), which
/// [DailyForecast] doesn't carry. F5 may revise this contract.
@RoutePage()
class DayDetailPage extends StatelessWidget {
  /// Creates the day detail page for [day] in [city].
  const new({
    required this.day,
    required this.city,
    required this.utcOffset,
    super.key,
  });

  /// The day to show.
  final DailyForecast day;

  /// The city the day belongs to.
  final City city;

  /// The city's offset from UTC.
  final Duration utcOffset;

  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar());
}

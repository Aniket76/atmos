// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i10;
import 'package:flutter/material.dart' as _i12;
import 'package:weather_app/app/view/main_shell_page.dart' as _i6;
import 'package:weather_app/features/dev_tools/presentation/pages/logs_page.dart'
    as _i5;
import 'package:weather_app/features/favorites/presentation/pages/favorites_page.dart'
    as _i3;
import 'package:weather_app/features/location/domain/entities/city.dart'
    as _i11;
import 'package:weather_app/features/onboarding/presentation/pages/onboarding_page.dart'
    as _i7;
import 'package:weather_app/features/search/domain/entities/search_purpose.dart'
    as _i14;
import 'package:weather_app/features/search/presentation/pages/search_page.dart'
    as _i8;
import 'package:weather_app/features/settings/presentation/pages/settings_page.dart'
    as _i9;
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart'
    as _i13;
import 'package:weather_app/features/weather/presentation/pages/city_weather_page.dart'
    as _i1;
import 'package:weather_app/features/weather/presentation/pages/day_detail_page.dart'
    as _i2;
import 'package:weather_app/features/weather/presentation/pages/home_page.dart'
    as _i4;

/// generated route for
/// [_i1.CityWeatherPage]
class CityWeatherRoute extends _i10.PageRouteInfo<CityWeatherRouteArgs> {
  CityWeatherRoute({
    required double lat,
    required double lon,
    required _i11.City city,
    _i12.Key? key,
    List<_i10.PageRouteInfo>? children,
  }) : super(
         CityWeatherRoute.name,
         args: CityWeatherRouteArgs(lat: lat, lon: lon, city: city, key: key),
         rawPathParams: {'lat': lat, 'lon': lon},
         initialChildren: children,
       );

  static const String name = 'CityWeatherRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CityWeatherRouteArgs>();
      return _i1.CityWeatherPage(
        lat: args.lat,
        lon: args.lon,
        city: args.city,
        key: args.key,
      );
    },
  );
}

class CityWeatherRouteArgs {
  const CityWeatherRouteArgs({
    required this.lat,
    required this.lon,
    required this.city,
    this.key,
  });

  final double lat;

  final double lon;

  final _i11.City city;

  final _i12.Key? key;

  @override
  String toString() {
    return 'CityWeatherRouteArgs{lat: $lat, lon: $lon, city: $city, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CityWeatherRouteArgs) return false;
    return lat == other.lat &&
        lon == other.lon &&
        city == other.city &&
        key == other.key;
  }

  @override
  int get hashCode =>
      lat.hashCode ^ lon.hashCode ^ city.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i2.DayDetailPage]
class DayDetailRoute extends _i10.PageRouteInfo<DayDetailRouteArgs> {
  DayDetailRoute({
    required _i13.DailyForecast day,
    required _i11.City city,
    required Duration utcOffset,
    _i12.Key? key,
    List<_i10.PageRouteInfo>? children,
  }) : super(
         DayDetailRoute.name,
         args: DayDetailRouteArgs(
           day: day,
           city: city,
           utcOffset: utcOffset,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'DayDetailRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<DayDetailRouteArgs>();
      return _i2.DayDetailPage(
        day: args.day,
        city: args.city,
        utcOffset: args.utcOffset,
        key: args.key,
      );
    },
  );
}

class DayDetailRouteArgs {
  const DayDetailRouteArgs({
    required this.day,
    required this.city,
    required this.utcOffset,
    this.key,
  });

  final _i13.DailyForecast day;

  final _i11.City city;

  final Duration utcOffset;

  final _i12.Key? key;

  @override
  String toString() {
    return 'DayDetailRouteArgs{day: $day, city: $city, utcOffset: $utcOffset, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! DayDetailRouteArgs) return false;
    return day == other.day &&
        city == other.city &&
        utcOffset == other.utcOffset &&
        key == other.key;
  }

  @override
  int get hashCode =>
      day.hashCode ^ city.hashCode ^ utcOffset.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i3.FavoritesPage]
class FavoritesRoute extends _i10.PageRouteInfo<void> {
  const FavoritesRoute({List<_i10.PageRouteInfo>? children})
    : super(FavoritesRoute.name, initialChildren: children);

  static const String name = 'FavoritesRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      return const _i3.FavoritesPage();
    },
  );
}

/// generated route for
/// [_i4.HomePage]
class HomeRoute extends _i10.PageRouteInfo<void> {
  const HomeRoute({List<_i10.PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      return const _i4.HomePage();
    },
  );
}

/// generated route for
/// [_i5.LogsPage]
class LogsRoute extends _i10.PageRouteInfo<void> {
  const LogsRoute({List<_i10.PageRouteInfo>? children})
    : super(LogsRoute.name, initialChildren: children);

  static const String name = 'LogsRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      return const _i5.LogsPage();
    },
  );
}

/// generated route for
/// [_i6.MainShellPage]
class MainShellRoute extends _i10.PageRouteInfo<void> {
  const MainShellRoute({List<_i10.PageRouteInfo>? children})
    : super(MainShellRoute.name, initialChildren: children);

  static const String name = 'MainShellRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      return const _i6.MainShellPage();
    },
  );
}

/// generated route for
/// [_i7.OnboardingPage]
class OnboardingRoute extends _i10.PageRouteInfo<OnboardingRouteArgs> {
  OnboardingRoute({
    required _i12.VoidCallback onComplete,
    _i12.Key? key,
    List<_i10.PageRouteInfo>? children,
  }) : super(
         OnboardingRoute.name,
         args: OnboardingRouteArgs(onComplete: onComplete, key: key),
         initialChildren: children,
       );

  static const String name = 'OnboardingRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<OnboardingRouteArgs>();
      return _i7.OnboardingPage(onComplete: args.onComplete, key: args.key);
    },
  );
}

class OnboardingRouteArgs {
  const OnboardingRouteArgs({required this.onComplete, this.key});

  final _i12.VoidCallback onComplete;

  final _i12.Key? key;

  @override
  String toString() {
    return 'OnboardingRouteArgs{onComplete: $onComplete, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OnboardingRouteArgs) return false;
    return onComplete == other.onComplete && key == other.key;
  }

  @override
  int get hashCode => onComplete.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i8.SearchPage]
class SearchRoute extends _i10.PageRouteInfo<SearchRouteArgs> {
  SearchRoute({
    _i14.SearchPurpose purpose = _i14.SearchPurpose.browse,
    _i12.Key? key,
    List<_i10.PageRouteInfo>? children,
  }) : super(
         SearchRoute.name,
         args: SearchRouteArgs(purpose: purpose, key: key),
         initialChildren: children,
       );

  static const String name = 'SearchRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SearchRouteArgs>(
        orElse: () => const SearchRouteArgs(),
      );
      return _i8.SearchPage(purpose: args.purpose, key: args.key);
    },
  );
}

class SearchRouteArgs {
  const SearchRouteArgs({this.purpose = _i14.SearchPurpose.browse, this.key});

  final _i14.SearchPurpose purpose;

  final _i12.Key? key;

  @override
  String toString() {
    return 'SearchRouteArgs{purpose: $purpose, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SearchRouteArgs) return false;
    return purpose == other.purpose && key == other.key;
  }

  @override
  int get hashCode => purpose.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i9.SettingsPage]
class SettingsRoute extends _i10.PageRouteInfo<void> {
  const SettingsRoute({List<_i10.PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      return const _i9.SettingsPage();
    },
  );
}

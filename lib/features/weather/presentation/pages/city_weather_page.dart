import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/app_snack_bar.dart';
import 'package:weather_app/core/widgets/error_action.dart';
import 'package:weather_app/core/widgets/failure_copy.dart';
import 'package:weather_app/features/favorites/domain/usecases/add_favorite_use_case.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_event.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_state.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_target.dart';
import 'package:weather_app/features/weather/presentation/cubit/favorite_toggle_cubit.dart';
import 'package:weather_app/features/weather/presentation/cubit/favorite_toggle_state.dart';
import 'package:weather_app/features/weather/presentation/widgets/favorite_star_button.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_state_view.dart';

/// City weather: the weather for one city opened from Search or Favourites
/// (F4, DESIGN.md §6.5).
///
/// The same body as Home, driven by a city instead of the device location.
/// [lat] and [lon] fill the `/city/:lat/:lon` path. [city] carries the name,
/// country and state, so the page can't be opened from a URL (no deep links
/// in v1).
@RoutePage()
class CityWeatherPage extends StatelessWidget {
  /// Creates the page for [city].
  const new({
    @PathParam('lat') required this.lat,
    @PathParam('lon') required this.lon,
    required this.city,
    super.key,
  });

  /// Latitude from the path. Matches [city].
  final double lat;

  /// Longitude from the path. Matches [city].
  final double lon;

  /// The city to show.
  final City city;

  @override
  Widget build(BuildContext context) {
    assert(lat == city.lat && lon == city.lon, 'path and city disagree');
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              getIt<WeatherBloc>(param1: WeatherTarget.city(city))
                ..add(const WeatherEvent.requested()),
        ),
        BlocProvider(
          create: (_) => getIt<FavoriteToggleCubit>(param1: city)..start(),
        ),
      ],
      child: _CityWeatherView(city: city),
    );
  }
}

class _CityWeatherView extends StatefulWidget {
  const new({required this.city});

  final City city;

  @override
  State<_CityWeatherView> createState() => _CityWeatherViewState();
}

class _CityWeatherViewState extends State<_CityWeatherView> {
  bool _heroVisible = true;

  void _onHeroVisibilityChanged(bool visible) {
    if (visible != _heroVisible) setState(() => _heroVisible = visible);
  }

  void _onErrorAction(ErrorAction action) {
    switch (action) {
      case ErrorAction.retry:
        context.read<WeatherBloc>().add(const WeatherEvent.requested());
      case ErrorAction.search:
        unawaited(context.router.push(SearchRoute()));
      // A city target never produces location failures.
      case ErrorAction.requestLocationPermission ||
          ErrorAction.enableLocationService ||
          ErrorAction.openAppSettings:
        break;
    }
  }

  void _onFavoriteNotice(BuildContext context, FavoriteToggleState state) {
    if (state case FavoriteToggleReady(notice: final notice?)) {
      final l10n = context.l10n;
      showAppSnackBar(context, switch (notice) {
        FavoriteLimitReachedNotice() => l10n.favoritesLimitReached(
          max: AddFavorite.maxFavorites,
        ),
        FavoriteFailedNotice(:final failure) => FailureCopy.of(
          failure,
          l10n,
        ).title,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FavoriteToggleCubit, FavoriteToggleState>(
      listenWhen: (previous, current) =>
          previous != current &&
          switch (current) {
            FavoriteToggleReady(:final notice) => notice != null,
            FavoriteToggleLoading() => false,
          },
      listener: _onFavoriteNotice,
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(
            onPressed: () => unawaited(context.router.maybePop()),
          ),
          title: BlocBuilder<WeatherBloc, WeatherState>(
            builder: (context, state) => _CollapsingTitle(
              name: widget.city.name,
              visible: switch (state) {
                WeatherInitial() ||
                WeatherLoading() ||
                WeatherNoLocation() => false,
                WeatherLoaded() => !_heroVisible,
                WeatherError() => true,
              },
            ),
          ),
          actions: [
            BlocBuilder<FavoriteToggleCubit, FavoriteToggleState>(
              builder: (context, state) => switch (state) {
                FavoriteToggleLoading() => const FavoriteStarButton(
                  isFavorite: false,
                  isAtLimit: false,
                  onPressed: null,
                ),
                FavoriteToggleReady(:final isFavorite, :final isAtLimit) =>
                  FavoriteStarButton(
                    isFavorite: isFavorite,
                    isAtLimit: isAtLimit,
                    onPressed: () =>
                        unawaited(context.read<FavoriteToggleCubit>().toggle()),
                  ),
              },
            ),
          ],
        ),
        body: WeatherStateView(
          onErrorAction: _onErrorAction,
          onHeroVisibilityChanged: _onHeroVisibilityChanged,
        ),
      ),
    );
  }
}

/// The city name in the app bar: hidden while the hero shows it, and kept out
/// of semantics so a screen reader doesn't hear it twice.
class _CollapsingTitle extends StatelessWidget {
  const new({required this.name, required this.visible});

  final String name;
  final bool visible;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: visible ? 1 : 0,
    duration: AppDurations.resolve(context, AppDurations.fast),
    curve: AppDurations.fastCurve,
    child: ExcludeSemantics(
      excluding: !visible,
      child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
  );
}

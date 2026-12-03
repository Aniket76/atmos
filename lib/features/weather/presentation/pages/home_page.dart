import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/core/widgets/app_error_view.dart';
import 'package:weather_app/core/widgets/app_icon_button.dart';
import 'package:weather_app/core/widgets/app_loader.dart';
import 'package:weather_app/core/widgets/app_snack_bar.dart';
import 'package:weather_app/core/widgets/empty_state_view.dart';
import 'package:weather_app/core/widgets/error_action.dart';
import 'package:weather_app/core/widgets/failure_copy.dart';
import 'package:weather_app/core/widgets/location_access_sheet.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/domain/entities/search_purpose.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_event.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_state.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_view.dart';

/// Home: the weather for the current or home city (F3, DESIGN.md §6.4).
@RoutePage()
class HomePage extends StatelessWidget {
  /// Creates the Home page.
  const new({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<WeatherBloc>()..add(const WeatherEvent.requested()),
    child: const _HomeView(),
  );
}

class _HomeView extends StatefulWidget {
  const new();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  void _add(WeatherEvent event) => context.read<WeatherBloc>().add(event);

  /// Shows why a refresh failed. The Bloc clears the failure before every
  /// refresh, so this fires once per failed refresh.
  void _onRefreshFailure(BuildContext context, WeatherState state) {
    if (state case WeatherLoaded(refreshFailure: final failure?)) {
      final l10n = context.l10n;
      showAppSnackBar(context, switch (failure) {
        NetworkFailure() => l10n.noConnectionShowingSaved,
        ServerFailure() ||
        UnauthorizedFailure() ||
        NotFoundFailure() ||
        RateLimitFailure() ||
        CacheFailure() ||
        LocationPermissionDeniedFailure() ||
        LocationPermanentlyDeniedFailure() ||
        LocationServiceDisabledFailure() ||
        UnknownFailure() => FailureCopy.of(failure, l10n).title,
      });
    }
  }

  void _onBlocked(BuildContext context, WeatherState state) {
    if (state case WeatherNoLocation(blockedBy: final failure?)) {
      unawaited(_showSheet(failure));
    }
  }

  Future<void> _showSheet(Failure failure) async {
    final bloc = context.read<WeatherBloc>();
    final action = await showLocationAccessSheet(context, failure: failure);
    if (!mounted) return;
    switch (action) {
      case ErrorAction.openAppSettings:
        bloc.add(const WeatherEvent.appSettingsRequested());
      case ErrorAction.enableLocationService:
        bloc.add(const WeatherEvent.locationSettingsRequested());
      case ErrorAction.search:
        await _pickHomeCity();
      // This sheet never offers retry or a new permission request; null
      // means it was dismissed.
      case ErrorAction.retry || ErrorAction.requestLocationPermission || null:
        break;
    }
  }

  Future<void> _pickHomeCity() async {
    final bloc = context.read<WeatherBloc>();
    final city = await context.router.push<City>(
      SearchRoute(purpose: SearchPurpose.pickHomeCity),
    );
    if (city != null && mounted) {
      bloc.add(WeatherEvent.homeCityPicked(city));
    }
  }

  void _onErrorAction(ErrorAction action) {
    switch (action) {
      case ErrorAction.retry:
        _add(const WeatherEvent.requested());
      case ErrorAction.search:
        unawaited(context.router.push(SearchRoute()));
      case ErrorAction.requestLocationPermission:
        _add(const WeatherEvent.locationAccessRequested());
      case ErrorAction.enableLocationService:
        _add(const WeatherEvent.locationSettingsRequested());
      case ErrorAction.openAppSettings:
        _add(const WeatherEvent.appSettingsRequested());
    }
  }

  void _openDay(WeatherBundle bundle, DailyForecast day) {
    unawaited(
      context.router.push(
        DayDetailRoute(
          day: day,
          city: bundle.city,
          utcOffset: bundle.current.timezoneOffset,
        ),
      ),
    );
  }

  /// Completes when the refresh settles, which ends the pull indicator.
  Future<void> _onRefresh() async {
    final bloc = context.read<WeatherBloc>()
      ..add(const WeatherEvent.refreshed());
    await bloc.stream.firstWhere(
      (state) => switch (state) {
        WeatherLoaded(:final isRefreshing) => !isRefreshing,
        WeatherInitial() ||
        WeatherLoading() ||
        WeatherNoLocation() ||
        WeatherError() => true,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final units = context.select<AppSettingsCubit, Units>((c) => c.state.units);

    return MultiBlocListener(
      listeners: [
        BlocListener<WeatherBloc, WeatherState>(
          listenWhen: (previous, current) =>
              previous != current &&
              switch (current) {
                WeatherLoaded(:final refreshFailure) => refreshFailure != null,
                WeatherInitial() ||
                WeatherLoading() ||
                WeatherNoLocation() ||
                WeatherError() => false,
              },
          listener: _onRefreshFailure,
        ),
        BlocListener<WeatherBloc, WeatherState>(
          listenWhen: (previous, current) =>
              previous != current &&
              switch (current) {
                WeatherNoLocation(:final blockedBy) => blockedBy != null,
                WeatherInitial() ||
                WeatherLoading() ||
                WeatherLoaded() ||
                WeatherError() => false,
              },
          listener: _onBlocked,
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          actions: [
            AppIconButton(
              icon: Icons.search_rounded,
              tooltip: l10n.searchHint,
              onPressed: () => unawaited(context.router.push(SearchRoute())),
            ),
          ],
        ),
        body: BlocBuilder<WeatherBloc, WeatherState>(
          builder: (context, state) => switch (state) {
            WeatherInitial() || WeatherLoading() => _Skeleton(units: units),
            WeatherLoaded(:final bundle, :final now) => WeatherView(
              bundle: bundle,
              units: units,
              now: now,
              onRefresh: _onRefresh,
              onDayTap: (day) => _openDay(bundle, day),
            ),
            WeatherNoLocation(:final isRequesting) => EmptyStateView(
              icon: Icons.location_off_rounded,
              title: l10n.homeNoLocationTitle,
              body: l10n.homeNoLocationBody,
              primaryAction: (
                label: l10n.enableLocation,
                onPressed: () =>
                    _add(const WeatherEvent.locationAccessRequested()),
              ),
              secondaryAction: (
                label: l10n.searchCity,
                onPressed: () => unawaited(_pickHomeCity()),
              ),
              isPrimaryLoading: isRequesting,
            ),
            WeatherError(:final failure) => AppErrorView(
              failure: failure,
              onAction: _onErrorAction,
            ),
          },
        ),
      ),
    );
  }
}

/// The loading state: the real layout over placeholder data, drawn as bones.
class _Skeleton extends StatelessWidget {
  const new({required this.units});

  final Units units;

  @override
  Widget build(BuildContext context) {
    final placeholder = WeatherBundle.placeholder();
    return AppLoader(
      child: WeatherView(
        bundle: placeholder,
        units: units,
        now: placeholder.fetchedAt,
        onDayTap: (_) {},
      ),
    );
  }
}

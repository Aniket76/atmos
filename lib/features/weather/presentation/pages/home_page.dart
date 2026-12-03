import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/app_icon_button.dart';
import 'package:weather_app/core/widgets/empty_state_view.dart';
import 'package:weather_app/core/widgets/error_action.dart';
import 'package:weather_app/core/widgets/location_access_sheet.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/domain/entities/search_purpose.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_event.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_state.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_target.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_state_view.dart';

/// Home: the weather for the current or home city (F3, DESIGN.md §6.4).
@RoutePage()
class HomePage extends StatelessWidget {
  /// Creates the Home page.
  const new({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        getIt<WeatherBloc>(param1: const WeatherTarget.currentLocation())
          ..add(const WeatherEvent.requested()),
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocListener<WeatherBloc, WeatherState>(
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
        body: WeatherStateView(
          onErrorAction: _onErrorAction,
          noLocationBuilder: (context, state) => EmptyStateView(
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
            isPrimaryLoading: state.isRequesting,
          ),
        ),
      ),
    );
  }
}

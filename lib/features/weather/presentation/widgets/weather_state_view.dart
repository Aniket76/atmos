import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/core/widgets/app_error_view.dart';
import 'package:weather_app/core/widgets/app_loader.dart';
import 'package:weather_app/core/widgets/app_snack_bar.dart';
import 'package:weather_app/core/widgets/error_action.dart';
import 'package:weather_app/core/widgets/failure_copy.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_event.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_state.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_view.dart';

/// The body Home and City weather share: the skeleton, the content with pull
/// to refresh, the refresh-failure snackbar and the error view.
///
/// Reads `WeatherBloc` and `AppSettingsCubit` from the context. A
/// [noLocationBuilder] of null draws the skeleton for `noLocation`, which a
/// city target never reaches.
class WeatherStateView extends StatelessWidget {
  /// Creates the body. [onErrorAction] handles the error view's buttons.
  const new({
    required this.onErrorAction,
    this.noLocationBuilder,
    this.onHeroVisibilityChanged,
    super.key,
  });

  /// Called with the button the user chose on the error view.
  final ValueChanged<ErrorAction> onErrorAction;

  /// Builds the `noLocation` state. Only Home has one.
  final Widget Function(BuildContext context, WeatherNoLocation state)?
  noLocationBuilder;

  /// Passed to [WeatherView.onHeroVisibilityChanged].
  final ValueChanged<bool>? onHeroVisibilityChanged;

  @override
  Widget build(BuildContext context) {
    final units = context.select<AppSettingsCubit, Units>((c) => c.state.units);
    return BlocListener<WeatherBloc, WeatherState>(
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
      child: BlocBuilder<WeatherBloc, WeatherState>(
        builder: (context, state) => switch (state) {
          WeatherInitial() || WeatherLoading() => _Skeleton(units: units),
          WeatherLoaded(:final bundle, :final now) => WeatherView(
            bundle: bundle,
            units: units,
            now: now,
            onRefresh: () => _onRefresh(context),
            onDayTap: (day) => _openDay(context, bundle, day),
            onHeroVisibilityChanged: onHeroVisibilityChanged,
          ),
          final WeatherNoLocation noLocation =>
            noLocationBuilder?.call(context, noLocation) ??
                _Skeleton(units: units),
          WeatherError(:final failure) => AppErrorView(
            failure: failure,
            onAction: onErrorAction,
          ),
        },
      ),
    );
  }
}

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

void _openDay(BuildContext context, WeatherBundle bundle, DailyForecast day) {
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
Future<void> _onRefresh(BuildContext context) async {
  final bloc = context.read<WeatherBloc>()..add(const WeatherEvent.refreshed());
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

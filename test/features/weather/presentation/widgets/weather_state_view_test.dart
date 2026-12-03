import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/widgets/app_error_view.dart';
import 'package:weather_app/core/widgets/error_action.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_event.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_state.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_state_view.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_view.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockWeatherBloc extends MockBloc<WeatherEvent, WeatherState>
    implements WeatherBloc;

class _MockStackRouter extends Mock implements StackRouter;

void main() {
  final now = DateTime.utc(2026, 12, 3, 12);
  late _MockWeatherBloc bloc;
  late AppSettingsCubit settings;

  setUp(() {
    bloc = _MockWeatherBloc();
    settings = AppSettingsCubit(AppSettings.defaults);
  });

  tearDown(() => settings.close());

  Future<void> pumpView(
    WidgetTester tester,
    WeatherState state, {
    ValueChanged<ErrorAction>? onErrorAction,
    Widget Function(BuildContext, WeatherNoLocation)? noLocationBuilder,
    ValueChanged<bool>? onHeroVisibilityChanged,
  }) async {
    whenListen(bloc, const Stream<WeatherState>.empty(), initialState: state);
    tester.view
      ..physicalSize = const Size(390, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      MultiBlocProvider(
        providers: [
          BlocProvider<WeatherBloc>.value(value: bloc),
          BlocProvider<AppSettingsCubit>.value(value: settings),
        ],
        child: StackRouterScope(
          controller: _MockStackRouter(),
          stateHash: 0,
          child: WeatherStateView(
            onErrorAction: onErrorAction ?? (_) {},
            noLocationBuilder: noLocationBuilder,
            onHeroVisibilityChanged: onHeroVisibilityChanged,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('renders the skeleton for noLocation when no builder is given', (
    tester,
  ) async {
    await pumpView(tester, const WeatherState.noLocation());

    expect(find.byType(WeatherView), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsNothing);
  });

  testWidgets('uses the noLocation builder when given', (tester) async {
    await pumpView(
      tester,
      const WeatherState.noLocation(),
      noLocationBuilder: (_, _) => const Text('custom empty'),
    );

    expect(find.text('custom empty'), findsOneWidget);
    expect(find.byType(WeatherView), findsNothing);
  });

  testWidgets('passes onHeroVisibilityChanged to WeatherView', (tester) async {
    final reports = <bool>[];
    await pumpView(
      tester,
      WeatherState.loaded(
        bundle: WeatherBundle.placeholder().copyWith(
          city: pune,
          fetchedAt: now,
        ),
        now: now,
      ),
      onHeroVisibilityChanged: reports.add,
    );

    expect(
      tester
          .widget<WeatherView>(find.byType(WeatherView))
          .onHeroVisibilityChanged,
      reports.add,
    );
  });

  testWidgets('calls onErrorAction from the error view', (tester) async {
    final actions = <ErrorAction>[];
    await pumpView(
      tester,
      const WeatherState.error(Failure.network()),
      onErrorAction: actions.add,
    );

    expect(find.byType(AppErrorView), findsOneWidget);
    await tester.tap(find.text('Retry'));

    expect(actions, [ErrorAction.retry]);
  });
}

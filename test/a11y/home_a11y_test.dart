import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_state.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_event.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_state.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_target.dart';
import 'package:weather_app/features/weather/presentation/pages/home_page.dart';

import '../helpers/a11y.dart';
import '../helpers/app_settings_cubit_helper.dart';
import '../helpers/pump_app.dart';
import '../helpers/weather_fixtures.dart';

class _MockWeatherBloc extends MockBloc<WeatherEvent, WeatherState>
    implements WeatherBloc;

class _MockStackRouter extends Mock implements StackRouter;

void main() {
  final now = DateTime.utc(2026, 12, 3, 12);
  final bundle = WeatherBundle.placeholder().copyWith(
    city: pune,
    fetchedAt: now,
  );

  late _MockWeatherBloc bloc;
  late AppSettingsCubit settings;

  setUpAll(() => registerFallbackValue(const WeatherEvent.requested()));

  setUp(() {
    bloc = _MockWeatherBloc();
    settings = testAppSettingsCubit();
    getIt.registerFactoryParam<WeatherBloc, WeatherTarget, void>(
      (_, _) => bloc,
    );
  });

  tearDown(() async {
    await settings.close();
    await getIt.reset();
  });

  Future<void> pumpHome(
    WidgetTester tester, {
    required WeatherState state,
    required ThemeData theme,
    Size size = phone,
    Flavor flavor = Flavor.dev,
    double textScale = 1,
    ConnectivityState? connectivity,
    bool settle = true,
  }) async {
    whenListen(bloc, const Stream<WeatherState>.empty(), initialState: state);
    setSurface(tester, size);
    await tester.pumpApp(
      BlocProvider<AppSettingsCubit>.value(
        value: settings,
        child: StackRouterScope(
          controller: _MockStackRouter(),
          stateHash: 0,
          child: const HomePage(),
        ),
      ),
      theme: theme,
      flavor: flavor,
      textScale: textScale,
      connectivity: connectivity,
    );
    // The loading skeleton's shimmer never settles.
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  WeatherState loaded({bool stale = false}) => WeatherState.loaded(
    bundle: stale ? bundle.copyWith(isStale: true) : bundle,
    now: now,
  );

  final themes = {'light': AppTheme.light, 'dark': AppTheme.dark};
  final states = <String, ({WeatherState state, ConnectivityState? net})>{
    'loaded': (state: loaded(), net: null),
    'stale': (state: loaded(stale: true), net: null),
    'offline with cache': (
      state: loaded(stale: true),
      net: const ConnectivityState.offline(),
    ),
    'offline without cache': (
      state: const WeatherState.error(Failure.network()),
      net: const ConnectivityState.offline(),
    ),
    'no location': (state: const WeatherState.noLocation(), net: null),
    'rate limited': (
      state: const WeatherState.error(Failure.rateLimit()),
      net: null,
    ),
  };

  group('Home accessibility', () {
    for (final theme in themes.entries) {
      for (final size in [phone, tablet]) {
        for (final entry in states.entries) {
          testWidgets('${entry.key} meets the tap target, label and contrast '
              'guidelines (${theme.key}, ${size.width})', (tester) async {
            await pumpHome(
              tester,
              state: entry.value.state,
              theme: theme.value(),
              size: size,
              connectivity: entry.value.net,
            );

            await expectAccessible(tester);
          });
        }
      }

      testWidgets('a dev setup error shows its hint and meets the guidelines '
          '(${theme.key})', (tester) async {
        await pumpHome(
          tester,
          state: const WeatherState.error(Failure.unauthorized()),
          theme: theme.value(),
        );

        await expectAccessible(tester);
      });

      testWidgets('a prod error meets the guidelines (${theme.key})', (
        tester,
      ) async {
        await pumpHome(
          tester,
          state: const WeatherState.error(Failure.unauthorized()),
          theme: theme.value(),
          flavor: Flavor.prod,
        );

        await expectAccessible(tester);
      });

      testWidgets('loading is announced and meets the target guidelines '
          '(${theme.key})', (tester) async {
        await pumpHome(
          tester,
          state: const WeatherState.loading(),
          theme: theme.value(),
          settle: false,
        );

        await expectAccessible(tester, contrast: false);
        final handle = tester.ensureSemantics();
        expect(find.bySemanticsLabel('Loading'), findsWidgets);
        handle.dispose();
      });
    }

    testWidgets('offline with cache shows the strip, the content and the '
        'stale note', (tester) async {
      await pumpHome(
        tester,
        state: loaded(stale: true),
        theme: AppTheme.light(),
        connectivity: const ConnectivityState.offline(),
      );

      expect(find.text("You're offline · Showing saved weather"), findsOne);
      expect(find.text('Pune'), findsWidgets);
    });

    testWidgets(
      'offline without cache shows the strip, the message and Retry',
      (tester) async {
        await pumpHome(
          tester,
          state: const WeatherState.error(Failure.network()),
          theme: AppTheme.light(),
          connectivity: const ConnectivityState.offline(),
        );

        expect(find.text("You're offline · Showing saved weather"), findsOne);
        expect(find.text('Retry'), findsOneWidget);
      },
    );

    for (final (name, state) in [
      ('no location', const WeatherState.noLocation()),
      ('rate limited', const WeatherState.error(Failure.rateLimit())),
    ]) {
      for (final (size, scale) in textScaleSweep) {
        testWidgets('$name does not overflow at text scale $scale on '
            '${size.width}', (tester) async {
          await pumpHome(
            tester,
            state: state,
            theme: AppTheme.light(),
            size: size,
            textScale: scale,
          );

          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}

import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_event.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_state.dart';
import 'package:weather_app/features/weather/presentation/bloc/weather_target.dart';
import 'package:weather_app/features/weather/presentation/cubit/favorite_toggle_cubit.dart';
import 'package:weather_app/features/weather/presentation/cubit/favorite_toggle_state.dart';
import 'package:weather_app/features/weather/presentation/pages/city_weather_page.dart';

import '../helpers/a11y.dart';
import '../helpers/app_settings_cubit_helper.dart';
import '../helpers/pump_app.dart';
import '../helpers/weather_fixtures.dart';

class _MockWeatherBloc extends MockBloc<WeatherEvent, WeatherState>
    implements WeatherBloc;

class _MockFavoriteToggleCubit extends MockCubit<FavoriteToggleState>
    implements FavoriteToggleCubit;

class _MockStackRouter extends Mock implements StackRouter;

void main() {
  final now = DateTime.utc(2026, 12, 3, 12);
  final bundle = WeatherBundle.placeholder().copyWith(
    city: pune,
    fetchedAt: now,
  );

  late _MockWeatherBloc bloc;
  late _MockFavoriteToggleCubit toggle;
  late _MockStackRouter router;
  late AppSettingsCubit settings;
  late StreamController<FavoriteToggleState> toggleStates;

  setUpAll(() {
    registerFallbackValue(const WeatherEvent.requested());
    registerFallbackValue(pune);
  });

  setUp(() {
    bloc = _MockWeatherBloc();
    toggle = _MockFavoriteToggleCubit();
    router = _MockStackRouter();
    settings = testAppSettingsCubit();
    toggleStates = StreamController<FavoriteToggleState>.broadcast();
    when(() => router.maybePop()).thenAnswer((_) async => true);
    when(toggle.start).thenReturn(null);
    when(toggle.toggle).thenAnswer((_) async {});
    getIt
      ..registerFactoryParam<WeatherBloc, WeatherTarget, void>((_, _) => bloc)
      ..registerFactoryParam<FavoriteToggleCubit, City, void>((_, _) => toggle);
  });

  tearDown(() async {
    await toggleStates.close();
    await settings.close();
    await getIt.reset();
  });

  Future<void> pumpCity(
    WidgetTester tester, {
    required ThemeData theme,
    WeatherState? state,
    FavoriteToggleState? favorite,
    Size size = phone,
  }) async {
    whenListen(
      bloc,
      const Stream<WeatherState>.empty(),
      initialState: state ?? WeatherState.loaded(bundle: bundle, now: now),
    );
    whenListen(
      toggle,
      toggleStates.stream,
      initialState:
          favorite ??
          const FavoriteToggleState.ready(isFavorite: false, isAtLimit: false),
    );
    setSurface(tester, size);
    await tester.pumpApp(
      BlocProvider<AppSettingsCubit>.value(
        value: settings,
        child: StackRouterScope(
          controller: router,
          stateHash: 0,
          child: CityWeatherPage(lat: pune.lat, lon: pune.lon, city: pune),
        ),
      ),
      theme: theme,
    );
    await tester.pumpAndSettle();
  }

  final themes = {'light': AppTheme.light, 'dark': AppTheme.dark};
  final cases = <String, ({WeatherState? state, FavoriteToggleState? star})>{
    'loaded with the star off': (state: null, star: null),
    'loaded with the star on': (
      state: null,
      star: const FavoriteToggleState.ready(isFavorite: true, isAtLimit: false),
    ),
    'loaded at the favourites limit': (
      state: null,
      star: const FavoriteToggleState.ready(isFavorite: false, isAtLimit: true),
    ),
    'error': (state: const WeatherState.error(Failure.network()), star: null),
  };

  group('City weather accessibility', () {
    for (final theme in themes.entries) {
      for (final size in [phone, tablet]) {
        for (final entry in cases.entries) {
          testWidgets('${entry.key} meets the tap target, label and contrast '
              'guidelines (${theme.key}, ${size.width})', (tester) async {
            await pumpCity(
              tester,
              theme: theme.value(),
              state: entry.value.state,
              favorite: entry.value.star,
              size: size,
            );

            await expectAccessible(tester);
          });
        }
      }

      testWidgets('the limit snackbar meets the guidelines (${theme.key})', (
        tester,
      ) async {
        await pumpCity(tester, theme: theme.value());

        toggleStates.add(
          const FavoriteToggleState.ready(
            isFavorite: false,
            isAtLimit: true,
            notice: FavoriteToggleNotice.limitReached(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('You can save up to 10 cities'), findsOneWidget);
        await expectAccessible(tester);
      });
    }
  });
}

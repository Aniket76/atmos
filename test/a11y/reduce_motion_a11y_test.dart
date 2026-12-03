import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/view/offline_banner_host.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/widgets/offline_banner.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_cubit.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_state.dart';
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
import 'package:weather_app/features/weather/presentation/widgets/favorite_star_button.dart';

import '../helpers/a11y.dart';
import '../helpers/app_settings_cubit_helper.dart';
import '../helpers/connectivity_helper.dart';
import '../helpers/pump_app.dart';
import '../helpers/weather_fixtures.dart';

class _MockWeatherBloc extends MockBloc<WeatherEvent, WeatherState>
    implements WeatherBloc;

class _MockFavoriteToggleCubit extends MockCubit<FavoriteToggleState>
    implements FavoriteToggleCubit;

class _MockStackRouter extends Mock implements StackRouter;

/// With reduce motion on, every explicit animation settles in the frame that
/// starts it (DESIGN.md §3.9, §7). The theme fade is covered in
/// `app_test.dart`.
void main() {
  final now = DateTime.utc(2026, 12, 3, 12);
  final bundle = WeatherBundle.placeholder().copyWith(
    city: pune,
    fetchedAt: now,
  );

  setUpAll(() {
    registerFallbackValue(const WeatherEvent.requested());
    registerFallbackValue(pune);
  });

  tearDown(getIt.reset);

  testWidgets('the offline strip appears and leaves in one frame', (
    tester,
  ) async {
    final states = StreamController<ConnectivityState>.broadcast();
    addTearDown(states.close);
    final cubit = connectivityCubitWith(
      const ConnectivityState.online(),
      changes: states.stream,
    );
    await tester.pumpApp(
      BlocProvider<ConnectivityCubit>.value(
        value: cubit,
        child: const OfflineBannerHost(child: SizedBox.expand()),
      ),
      disableAnimations: true,
    );
    double height() => tester.getSize(find.byType(OfflineBanner)).height;

    states.add(const ConnectivityState.offline());
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(height(), greaterThanOrEqualTo(OfflineBanner.minHeight));

    states.add(const ConnectivityState.online());
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(height(), 0);
  });

  testWidgets('the favourite star settles in one frame when toggled', (
    tester,
  ) async {
    Widget star({required bool isFavorite}) => Center(
      child: FavoriteStarButton(
        isFavorite: isFavorite,
        isAtLimit: false,
        onPressed: () {},
      ),
    );
    await tester.pumpApp(star(isFavorite: false), disableAnimations: true);

    await tester.pumpApp(star(isFavorite: true), disableAnimations: true);
    await tester.pump();

    // No bounce, and the scale animation itself has no duration.
    final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
    expect(scale.scale, 1);
    expect(scale.duration, Duration.zero);
  });

  testWidgets('the City weather title settles in one frame after scrolling '
      'past the hero', (tester) async {
    final bloc = _MockWeatherBloc();
    final toggle = _MockFavoriteToggleCubit();
    final settings = testAppSettingsCubit();
    addTearDown(settings.close);
    final router = _MockStackRouter();
    when(router.maybePop).thenAnswer((_) async => true);
    when(toggle.start).thenReturn(null);
    getIt
      ..registerFactoryParam<WeatherBloc, WeatherTarget, void>((_, _) => bloc)
      ..registerFactoryParam<FavoriteToggleCubit, City, void>((_, _) => toggle);
    whenListen(
      bloc,
      const Stream<WeatherState>.empty(),
      initialState: WeatherState.loaded(bundle: bundle, now: now),
    );
    whenListen(
      toggle,
      const Stream<FavoriteToggleState>.empty(),
      initialState: const FavoriteToggleState.ready(
        isFavorite: false,
        isAtLimit: false,
      ),
    );
    setSurface(tester, phone);
    await tester.pumpApp(
      BlocProvider<AppSettingsCubit>.value(
        value: settings,
        child: StackRouterScope(
          controller: router,
          stateHash: 0,
          child: CityWeatherPage(lat: pune.lat, lon: pune.lon, city: pune),
        ),
      ),
      disableAnimations: true,
    );
    await tester.pump();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pump();
    await tester.pump();

    final fade = tester.widget<AnimatedOpacity>(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(fade.opacity, 1);
    expect(fade.duration, Duration.zero);
  });
}

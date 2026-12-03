import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/usecases/update_locale_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/update_theme_mode_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/update_units_use_case.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:weather_app/features/settings/presentation/cubit/settings_state.dart';
import 'package:weather_app/features/settings/presentation/pages/settings_page.dart';

import '../helpers/a11y.dart';
import '../helpers/pump_app.dart';
import '../helpers/weather_fixtures.dart';

class _MockSettingsCubit extends MockCubit<SettingsState>
    implements SettingsCubit;

class _MockStackRouter extends Mock implements StackRouter;

class _MockUpdateUnits extends Mock implements UpdateUnits;

class _MockUpdateThemeMode extends Mock implements UpdateThemeMode;

class _MockUpdateLocale extends Mock implements UpdateLocale;

void main() {
  late _MockSettingsCubit cubit;

  setUp(() {
    cubit = _MockSettingsCubit();
    when(cubit.start).thenAnswer((_) async {});
    when(cubit.homeCityReloaded).thenAnswer((_) async {});
    getIt.registerFactory<SettingsCubit>(() => cubit);
  });

  tearDown(getIt.reset);

  Future<void> pumpSettings(
    WidgetTester tester, {
    required ThemeData theme,
    required Size size,
    Flavor flavor = Flavor.dev,
    Locale locale = const Locale('en'),
    bool withHomeCity = true,
  }) async {
    whenListen(
      cubit,
      const Stream<SettingsState>.empty(),
      initialState: SettingsState(
        homeCity: withHomeCity ? pune : null,
        isHomeCityLoaded: true,
      ),
    );
    setSurface(tester, size);
    final appCubit = AppSettingsCubit(
      AppSettings.defaults,
      _MockUpdateUnits(),
      _MockUpdateThemeMode(),
      _MockUpdateLocale(),
    );
    addTearDown(appCubit.close);
    await tester.pumpApp(
      StackRouterScope(
        controller: _MockStackRouter(),
        stateHash: 0,
        child: BlocProvider<AppSettingsCubit>.value(
          value: appCubit,
          child: const SettingsPage(),
        ),
      ),
      theme: theme,
      flavor: flavor,
      locale: locale,
    );
    await tester.pumpAndSettle();
  }

  const tallPhone = Size(390, 1400);
  final variants = <String, ({Flavor flavor, Locale locale})>{
    'dev': (flavor: Flavor.dev, locale: const Locale('en')),
    'prod': (flavor: Flavor.prod, locale: const Locale('en')),
    'Hindi': (flavor: Flavor.prod, locale: const Locale('hi')),
  };

  group('Settings accessibility', () {
    for (final theme in {
      'light': AppTheme.light,
      'dark': AppTheme.dark,
    }.entries) {
      for (final size in [phone, tallPhone, tablet]) {
        for (final entry in variants.entries) {
          testWidgets('${entry.key} meets the tap target, label and contrast '
              'guidelines (${theme.key}, ${size.width} × ${size.height})', (
            tester,
          ) async {
            await pumpSettings(
              tester,
              theme: theme.value(),
              size: size,
              flavor: entry.value.flavor,
              locale: entry.value.locale,
            );

            await expectAccessible(tester);
          });
        }
      }

      testWidgets('with no home city meets the guidelines (${theme.key})', (
        tester,
      ) async {
        await pumpSettings(
          tester,
          theme: theme.value(),
          size: phone,
          withHomeCity: false,
        );

        await expectAccessible(tester);
      });

      testWidgets('the units sheet meets the guidelines (${theme.key})', (
        tester,
      ) async {
        await pumpSettings(tester, theme: theme.value(), size: phone);

        await tester.tap(find.text('Units'));
        await tester.pumpAndSettle();

        expect(find.text('Imperial'), findsOneWidget);
        await expectAccessible(tester);
      });
    }
  });
}

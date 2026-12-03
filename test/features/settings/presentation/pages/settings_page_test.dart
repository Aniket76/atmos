import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/monitoring/forced_test_crash.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/core/widgets/option_sheet.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/domain/entities/search_purpose.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/domain/usecases/update_locale_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/update_theme_mode_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/update_units_use_case.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:weather_app/features/settings/presentation/cubit/settings_state.dart';
import 'package:weather_app/features/settings/presentation/pages/settings_page.dart';

import '../../../../helpers/favorites_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockSettingsCubit extends MockCubit<SettingsState>
    implements SettingsCubit;

class _MockStackRouter extends Mock implements StackRouter;

class _MockUpdateUnits extends Mock implements UpdateUnits;

class _MockUpdateThemeMode extends Mock implements UpdateThemeMode;

class _MockUpdateLocale extends Mock implements UpdateLocale;

void main() {
  const ok = Result<void>.success(null);

  late _MockSettingsCubit cubit;
  late _MockStackRouter router;
  late _MockUpdateUnits updateUnits;
  late _MockUpdateThemeMode updateThemeMode;
  late _MockUpdateLocale updateLocale;
  late StreamController<SettingsState> states;

  setUpAll(() {
    registerFallbackValue(Units.metric);
    registerFallbackValue(AppThemeMode.system);
    registerFallbackValue(AppLanguage.en);
    registerFallbackValue(pune);
    registerFallbackValue(SearchRoute());
  });

  setUp(() {
    cubit = _MockSettingsCubit();
    router = _MockStackRouter();
    states = StreamController<SettingsState>.broadcast();
    updateUnits = _MockUpdateUnits();
    updateThemeMode = _MockUpdateThemeMode();
    updateLocale = _MockUpdateLocale();
    when(() => updateUnits(any())).thenAnswer((_) async => ok);
    when(() => updateThemeMode(any())).thenAnswer((_) async => ok);
    when(() => updateLocale(any())).thenAnswer((_) async => ok);
    when(cubit.start).thenAnswer((_) async {});
    when(cubit.homeCityReloaded).thenAnswer((_) async {});
    when(() => cubit.homeCityPicked(any())).thenAnswer((_) async {});
    when(cubit.clearCacheRequested).thenAnswer((_) async {});
    when(() => router.push<City>(any())).thenAnswer((_) async => null);
    when(() => router.push<Object?>(any())).thenAnswer((_) async => null);
    getIt.registerFactory<SettingsCubit>(() => cubit);
  });

  // very_good test runs every file in one isolate, so getIt must be empty
  // again for the next file.
  tearDown(() async {
    await states.close();
    await getIt.reset();
  });

  AppSettingsCubit appSettings([AppSettings initial = AppSettings.defaults]) =>
      AppSettingsCubit(initial, updateUnits, updateThemeMode, updateLocale);

  Future<AppSettingsCubit> pumpPage(
    WidgetTester tester, {
    AppSettings settings = AppSettings.defaults,
    SettingsState state = const SettingsState(isHomeCityLoaded: true),
    Flavor flavor = Flavor.dev,
    Locale locale = const Locale('en'),
    double textScale = 1,
    Size size = const Size(390, 1400),
    ThemeData? theme,
    Widget? probe,
  }) async {
    whenListen(cubit, states.stream, initialState: state);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final appCubit = appSettings(settings);
    addTearDown(appCubit.close);
    await tester.pumpApp(
      StackRouterScope(
        controller: router,
        stateHash: 0,
        child: BlocProvider<AppSettingsCubit>.value(
          value: appCubit,
          child: probe == null
              ? const SettingsPage()
              : Column(
                  children: [
                    probe,
                    const Expanded(child: SettingsPage()),
                  ],
                ),
        ),
      ),
      flavor: flavor,
      locale: locale,
      textScale: textScale,
      theme: theme,
      disableAnimations: true,
    );
    await tester.pump();
    return appCubit;
  }

  // The sheet's rows, found inside it so a tile with the same text doesn't
  // match too.
  Finder inSheet(Finder finder) =>
      find.descendant(of: find.byType(OptionSheet<Units>), matching: finder);

  group('creation', () {
    testWidgets('calls start when it is created', (tester) async {
      await pumpPage(tester);

      verify(cubit.start).called(1);
    });
  });

  group('sections', () {
    testWidgets('shows four sections with the DEV chip in dev', (tester) async {
      await pumpPage(tester);

      for (final text in [
        'Settings',
        'PREFERENCES',
        'LOCATION',
        'ABOUT',
        'DEVELOPER',
        'DEV',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.text('Logs'), findsOneWidget);
      expect(find.text('Force crash'), findsOneWidget);
      expect(find.text('Clear cache'), findsOneWidget);
    });

    testWidgets('builds no Developer section in prod', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpPage(tester, flavor: Flavor.prod);

      for (final text in [
        'DEVELOPER',
        'DEV',
        'Logs',
        'Force crash',
        'Clear cache',
      ]) {
        expect(find.text(text), findsNothing, reason: text);
      }
      expect(
        find.bySemanticsLabel(RegExp('Developer|Logs|Force crash|Clear cache')),
        findsNothing,
      );
      handle.dispose();
    });
  });

  group('values', () {
    testWidgets(
      'shows "Metric (°C)", "System" and "English" for the defaults',
      (tester) async {
        await pumpPage(tester);

        expect(find.text('Metric (°C)'), findsOneWidget);
        expect(find.text('System'), findsOneWidget);
        expect(find.text('English'), findsOneWidget);
      },
    );

    testWidgets('shows "Imperial (°F)", "Dark" and "हिन्दी"', (tester) async {
      await pumpPage(
        tester,
        settings: const AppSettings(
          units: Units.imperial,
          themeMode: AppThemeMode.dark,
          language: AppLanguage.hi,
        ),
      );

      expect(find.text('Imperial (°F)'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('हिन्दी'), findsOneWidget);
    });

    testWidgets('shows "Light" for the light theme', (tester) async {
      await pumpPage(
        tester,
        settings: AppSettings.defaults.copyWith(themeMode: AppThemeMode.light),
      );

      expect(find.text('Light'), findsOneWidget);
    });

    testWidgets('shows the device language when none is saved', (tester) async {
      await pumpPage(tester, locale: const Locale('hi'));

      expect(find.text('हिन्दी'), findsOneWidget);
    });

    testWidgets('shows English when the device language is not supported', (
      tester,
    ) async {
      await pumpPage(tester, locale: const Locale('fr'));

      expect(find.text('English'), findsOneWidget);
    });

    testWidgets('shows the home city name', (tester) async {
      await pumpPage(
        tester,
        state: const SettingsState(homeCity: pune, isHomeCityLoaded: true),
      );

      expect(find.text('Pune'), findsOneWidget);
    });

    testWidgets('shows "Not set" when no home city is saved', (tester) async {
      await pumpPage(tester);

      expect(find.text('Not set'), findsOneWidget);
    });

    testWidgets('shows nothing for the home city before the first read', (
      tester,
    ) async {
      await pumpPage(tester, state: const SettingsState());

      expect(find.text('Not set'), findsNothing);
      expect(find.text('Home city'), findsOneWidget);
    });

    testWidgets('shows "1.0.0 (1)" and "dev"', (tester) async {
      await pumpPage(tester);

      expect(find.text('1.0.0 (1)'), findsOneWidget);
      expect(find.text('dev'), findsOneWidget);
    });

    testWidgets('shows "prod" under the prod flavor', (tester) async {
      await pumpPage(tester, flavor: Flavor.prod);

      expect(find.text('prod'), findsOneWidget);
    });
  });

  group('units', () {
    testWidgets('opens the units sheet with both rows and subtitles', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(find.text('Units'));
      await tester.pumpAndSettle();

      expect(inSheet(find.text('Units')), findsOneWidget);
      expect(inSheet(find.text('Metric')), findsOneWidget);
      expect(inSheet(find.text('°C · km/h · hPa · km')), findsOneWidget);
      expect(inSheet(find.text('Imperial')), findsOneWidget);
      expect(inSheet(find.text('°F · mph · inHg · mi')), findsOneWidget);
    });

    testWidgets('picking Imperial changes the units and saves them', (
      tester,
    ) async {
      final settings = await pumpPage(tester);

      await tester.tap(find.text('Units'));
      await tester.pumpAndSettle();
      await tester.tap(inSheet(find.text('Imperial')));
      await tester.pumpAndSettle();

      expect(settings.state.units, Units.imperial);
      verify(() => updateUnits(Units.imperial)).called(1);
      expect(find.text('Imperial (°F)'), findsOneWidget);
      expect(find.byType(OptionSheet<Units>), findsNothing);
    });

    testWidgets('dismissing the sheet changes nothing', (tester) async {
      final settings = await pumpPage(tester);

      await tester.tap(find.text('Units'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(settings.state.units, Units.metric);
      verifyNever(() => updateUnits(any()));
    });

    testWidgets('picking the selected value changes nothing', (tester) async {
      await pumpPage(tester);

      await tester.tap(find.text('Units'));
      await tester.pumpAndSettle();
      await tester.tap(inSheet(find.text('Metric')));
      await tester.pumpAndSettle();

      verifyNever(() => updateUnits(any()));
    });

    testWidgets('re-renders a temperature elsewhere on screen in °F after '
        'picking Imperial', (tester) async {
      await pumpPage(
        tester,
        probe: Builder(
          builder: (context) {
            final units = context.select<AppSettingsCubit, Units>(
              (c) => c.state.units,
            );
            return Text(
              context.l10n.degreesValue(
                value: UnitFormatter(
                  units: units,
                  locale: 'en',
                ).temperature(20),
              ),
            );
          },
        ),
      );
      expect(find.text('20°'), findsOneWidget);

      await tester.tap(find.text('Units'));
      await tester.pumpAndSettle();
      await tester.tap(inSheet(find.text('Imperial')));
      await tester.pumpAndSettle();

      expect(find.text('68°'), findsOneWidget);
    });
  });

  group('theme', () {
    testWidgets('opens the theme sheet with System default and its subtitle', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();

      final sheet = find.byType(OptionSheet<AppThemeMode>);
      for (final text in [
        'Theme',
        'System default',
        'Follows your device setting',
        'Light',
        'Dark',
      ]) {
        expect(
          find.descendant(of: sheet, matching: find.text(text)),
          findsOneWidget,
          reason: text,
        );
      }
    });

    testWidgets('picking Dark changes the theme and saves it', (tester) async {
      final settings = await pumpPage(tester);

      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(OptionSheet<AppThemeMode>),
          matching: find.text('Dark'),
        ),
      );
      await tester.pumpAndSettle();

      expect(settings.state.themeMode, AppThemeMode.dark);
      verify(() => updateThemeMode(AppThemeMode.dark)).called(1);
    });
  });

  group('language', () {
    Finder inLanguageSheet(Finder finder) => find.descendant(
      of: find.byType(OptionSheet<AppLanguage>),
      matching: finder,
    );

    testWidgets('shows endonyms with the subtitle only when it differs, in '
        'English', (tester) async {
      await pumpPage(tester);

      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();

      expect(inLanguageSheet(find.text('English')), findsOneWidget);
      expect(inLanguageSheet(find.text('हिन्दी')), findsOneWidget);
      expect(inLanguageSheet(find.text('Hindi')), findsOneWidget);
    });

    testWidgets('shows endonyms with the subtitle only when it differs, in '
        'Hindi', (tester) async {
      await pumpPage(tester, locale: const Locale('hi'));

      await tester.tap(find.text('भाषा'));
      await tester.pumpAndSettle();

      expect(inLanguageSheet(find.text('English')), findsOneWidget);
      expect(inLanguageSheet(find.text('अंग्रेज़ी')), findsOneWidget);
      expect(inLanguageSheet(find.text('हिन्दी')), findsOneWidget);
    });

    testWidgets('picking हिन्दी changes the language and saves it', (
      tester,
    ) async {
      final settings = await pumpPage(tester);

      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      await tester.tap(inLanguageSheet(find.text('हिन्दी')));
      await tester.pumpAndSettle();

      expect(settings.state.language, AppLanguage.hi);
      verify(() => updateLocale(AppLanguage.hi)).called(1);
    });

    testWidgets('selects the resolved language when none is saved', (
      tester,
    ) async {
      await pumpPage(tester, locale: const Locale('hi'));

      await tester.tap(find.text('भाषा'));
      await tester.pumpAndSettle();

      final group = tester.widget<RadioGroup<AppLanguage>>(
        find.byType(RadioGroup<AppLanguage>),
      );
      expect(group.groupValue, AppLanguage.hi);
    });

    testWidgets('picking the saved language changes nothing', (tester) async {
      await pumpPage(
        tester,
        settings: AppSettings.defaults.copyWith(language: AppLanguage.en),
      );

      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      await tester.tap(inLanguageSheet(find.text('English')));
      await tester.pumpAndSettle();

      verifyNever(() => updateLocale(any()));
    });
  });

  group('home city', () {
    SearchRoute searchPushed() =>
        verify(() => router.push<City>(captureAny())).captured.single
            as SearchRoute;

    testWidgets('pushes Search in pick mode and saves the returned city', (
      tester,
    ) async {
      when(() => router.push<City>(any())).thenAnswer((_) async => mumbai);
      await pumpPage(tester);

      await tester.tap(find.text('Home city'));
      await tester.pumpAndSettle();

      expect(searchPushed().args?.purpose, SearchPurpose.pickHomeCity);
      verify(() => cubit.homeCityPicked(mumbai)).called(1);
    });

    testWidgets('saves nothing when Search returns no city', (tester) async {
      await pumpPage(tester);

      await tester.tap(find.text('Home city'));
      await tester.pumpAndSettle();

      searchPushed();
      verifyNever(() => cubit.homeCityPicked(any()));
    });
  });

  group('about', () {
    testWidgets('opens the licence page', (tester) async {
      await pumpPage(tester);

      await tester.tap(find.text('Open-source licences'));
      // Not pumpAndSettle: the licence page's spinner never settles.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(LicensePage), findsOneWidget);
      expect(find.text('Weather'), findsWidgets);
      expect(find.textContaining('1.0.0 (1)'), findsWidgets);
    });

    testWidgets('has no tap action on Version and Flavor', (tester) async {
      await pumpPage(tester);

      await tester.tap(find.text('Version'));
      await tester.tap(find.text('Flavor'));
      await tester.pumpAndSettle();

      expect(find.byType(LicensePage), findsNothing);
    });
  });

  group('developer', () {
    testWidgets('pushes LogsRoute from Logs', (tester) async {
      await pumpPage(tester);

      await tester.tap(find.text('Logs'));
      await tester.pumpAndSettle();

      final pushed = verify(() => router.push<Object?>(captureAny())).captured;
      expect(pushed.single, isA<LogsRoute>());
    });

    testWidgets('asks before clearing, and Cancel does nothing', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(find.text('Clear cache'));
      await tester.pumpAndSettle();

      expect(find.text('Clear cached weather?'), findsOneWidget);
      expect(
        find.text(
          'Saved forecasts are removed. Favourites, recent searches and '
          'settings stay.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      verifyNever(cubit.clearCacheRequested);
    });

    testWidgets('Clear calls clearCacheRequested', (tester) async {
      await pumpPage(tester);

      await tester.tap(find.text('Clear cache'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();

      verify(cubit.clearCacheRequested).called(1);
    });

    testWidgets('asks before crashing, and Cancel throws nothing', (
      tester,
    ) async {
      final errors = <Object>[];
      await runZonedGuarded(() async {
        await pumpPage(tester);
        await tester.tap(find.text('Force crash'));
        await tester.pumpAndSettle();

        expect(find.text('Force a test crash?'), findsOneWidget);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
      }, (error, _) => errors.add(error));

      expect(errors, isEmpty);
    });

    testWidgets('"Crash now" throws ForcedTestCrash outside the tap', (
      tester,
    ) async {
      final errors = <Object>[];
      await runZonedGuarded(() async {
        await pumpPage(tester);
        await tester.tap(find.text('Force crash'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Crash now'));
        await tester.pumpAndSettle();
      }, (error, _) => errors.add(error));

      expect(errors.single, isA<ForcedTestCrash>());
    });
  });

  group('notices', () {
    testWidgets('shows "Cache cleared" once for a cacheCleared notice', (
      tester,
    ) async {
      await pumpPage(tester);

      states
        ..add(
          const SettingsState(
            isHomeCityLoaded: true,
            notice: SettingsNotice.cacheCleared(),
          ),
        )
        // An unrelated change that keeps the same notice must not repeat it.
        ..add(
          const SettingsState(
            homeCity: pune,
            isHomeCityLoaded: true,
            notice: SettingsNotice.cacheCleared(),
          ),
        );
      await tester.pump();
      await tester.pump();

      expect(find.text('Cache cleared'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('shows "Something went wrong" for a failed notice', (
      tester,
    ) async {
      await pumpPage(tester);

      states.add(
        const SettingsState(
          isHomeCityLoaded: true,
          notice: SettingsNotice.failed(Failure.cache()),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('Something went wrong'), findsOneWidget);
    });
  });

  group('semantics', () {
    testWidgets('reads each tile as one labelled node', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpPage(tester);

      expect(
        tester.getSemantics(find.bySemanticsLabel('Units, Metric (°C)')),
        matchesSemantics(
          label: 'Units, Metric (°C)',
          isButton: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Version, 1.0.0 (1)')),
        isNot(matchesSemantics(isButton: true)),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Force crash')),
        matchesSemantics(
          label: 'Force crash',
          isButton: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('reads the title and section headers as headers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpPage(tester);

      for (final label in ['Settings', 'Preferences', 'Location', 'About']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label).first),
          matchesSemantics(label: label, isHeader: true),
          reason: label,
        );
      }
      expect(
        tester.getSemantics(find.bySemanticsLabel('Developer, DEV')),
        matchesSemantics(label: 'Developer, DEV', isHeader: true),
      );
      handle.dispose();
    });
  });

  group('layout', () {
    testWidgets('uses 16 padding at 390 wide', (tester) async {
      await pumpPage(tester);

      final card = tester.getRect(find.byType(Card).first);
      expect(card.left, 16);
      expect(card.right, 390 - 16);
    });

    for (final width in [700.0, 1194.0]) {
      testWidgets('centres a column of at most 640 at $width wide', (
        tester,
      ) async {
        await pumpPage(tester, size: Size(width, 1400));

        final card = tester.getRect(find.byType(Card).first);
        expect(card.width, lessThanOrEqualTo(640));
        expect(card.left, closeTo(width - card.right, 1));
      });
    }

    for (final size in [const Size(390, 844), const Size(320, 568)]) {
      testWidgets('does not overflow at text scale 2.0 on $size', (
        tester,
      ) async {
        await pumpPage(tester, textScale: 2, size: size);

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('renders in the dark theme', (tester) async {
      await pumpPage(tester, theme: AppTheme.dark());

      expect(find.text('Settings'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows Hindi copy', (tester) async {
      await pumpPage(tester, locale: const Locale('hi'));

      expect(find.text('सेटिंग्स'), findsOneWidget);
      expect(find.text('प्राथमिकताएँ'), findsOneWidget);
    });
  });
}

import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/app_button.dart';
import 'package:weather_app/core/widgets/app_loader.dart';
import 'package:weather_app/core/widgets/empty_state_view.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/domain/entities/search_purpose.dart';
import 'package:weather_app/features/search/presentation/bloc/search_bloc.dart';
import 'package:weather_app/features/search/presentation/bloc/search_event.dart';
import 'package:weather_app/features/search/presentation/bloc/search_state.dart';
import 'package:weather_app/features/search/presentation/pages/search_page.dart';
import 'package:weather_app/features/search/presentation/widgets/city_result_tile.dart';
import 'package:weather_app/features/search/presentation/widgets/city_search_field.dart';
import 'package:weather_app/features/search/presentation/widgets/recent_search_tile.dart';
import 'package:weather_app/features/search/presentation/widgets/search_offline_notice.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/search_fixtures.dart';

class _MockSearchBloc extends MockBloc<SearchEvent, SearchState>
    implements SearchBloc;

class _MockStackRouter extends Mock implements StackRouter;

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final hi = lookupAppLocalizations(const Locale('hi'));

  late _MockSearchBloc bloc;
  late _MockStackRouter router;
  late StreamController<SearchState> states;

  setUpAll(() {
    registerFallbackValue(london);
    registerFallbackValue(const SearchEvent.started());
    registerFallbackValue(CityWeatherRoute(lat: 0, lon: 0, city: london));
  });

  setUp(() {
    bloc = _MockSearchBloc();
    router = _MockStackRouter();
    states = StreamController<SearchState>.broadcast();
    when(() => router.push(any())).thenAnswer((_) async => null);
    when(() => router.maybePop<Object?>()).thenAnswer((_) async => true);
    when(() => router.maybePop<City>(any())).thenAnswer((_) async => true);
    getIt.registerFactory<SearchBloc>(() => bloc);
  });

  // very_good test runs every file in one isolate, so getIt must be empty
  // again for the next file.
  tearDown(() async {
    await states.close();
    await getIt.reset();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    SearchPurpose purpose = SearchPurpose.browse,
    SearchState state = const SearchState.idle(recents: []),
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
    double textScale = 1,
    ThemeData? theme,
    Flavor flavor = Flavor.dev,
  }) async {
    whenListen(bloc, states.stream, initialState: state);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      StackRouterScope(
        controller: router,
        stateHash: 0,
        child: SearchPage(purpose: purpose),
      ),
      locale: locale,
      textScale: textScale,
      theme: theme,
      flavor: flavor,
      disableAnimations: true,
    );
    await tester.pump();
  }

  test('defaults to the browse purpose', () {
    expect(const SearchPage().purpose, SearchPurpose.browse);
  });

  group('opening', () {
    testWidgets('adds started when it is created', (tester) async {
      await pumpPage(tester);

      verify(() => bloc.add(const SearchEvent.started())).called(1);
    });

    testWidgets('focuses the field on open', (tester) async {
      await pumpPage(tester);

      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
    });

    testWidgets('shows only the field before recents load', (tester) async {
      await pumpPage(tester, state: const SearchState.initial());

      expect(find.byType(CitySearchField), findsOneWidget);
      expect(find.byType(EmptyStateView), findsNothing);
      expect(find.byType(ListTile), findsNothing);
    });
  });

  group('states', () {
    testWidgets('shows the recents newest first with Clear all', (
      tester,
    ) async {
      await pumpPage(
        tester,
        state: SearchState.idle(
          recents: [recentSearch(london), recentSearch(singapore)],
        ),
      );

      expect(find.text('RECENT SEARCHES'), findsOneWidget);
      expect(find.text('Clear all'), findsOneWidget);
      final tiles = tester
          .widgetList<RecentSearchTile>(find.byType(RecentSearchTile))
          .toList();
      expect([for (final t in tiles) t.recent.city], [london, singapore]);
    });

    testWidgets('shows the empty state when there are no recents', (
      tester,
    ) async {
      await pumpPage(tester);

      expect(find.text('Search any city in the world'), findsOneWidget);
      expect(find.text(en.searchEmptyBody), findsOneWidget);
      expect(find.byType(AppButton), findsNothing);
    });

    testWidgets('shows three skeleton tiles while loading', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpPage(tester, state: const SearchState.loading(query: 'Lon'));

      expect(find.byType(AppLoader), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppLoader),
          matching: find.byType(CityResultTile),
        ),
        findsNWidgets(3),
      );
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      handle.dispose();
    });

    testWidgets('shows one result tile per city in order', (tester) async {
      await pumpPage(
        tester,
        state: const SearchState.results(
          query: 'Lon',
          cities: [london, londonOntario, singapore],
        ),
      );

      final tiles = tester
          .widgetList<CityResultTile>(find.byType(CityResultTile))
          .toList();
      expect(
        [for (final t in tiles) t.city],
        [london, londonOntario, singapore],
      );
      expect(tiles.every((t) => t.query == 'Lon'), isTrue);
    });

    testWidgets('shows no results with the quoted query', (tester) async {
      await pumpPage(
        tester,
        state: const SearchState.noResults(query: 'Londn'),
      );

      expect(find.text('No cities match “Londn”'), findsOneWidget);
      expect(find.text(en.searchNoResultsBody), findsOneWidget);
    });

    testWidgets('shows the offline notice above the recents, without Clear '
        'all', (tester) async {
      await pumpPage(
        tester,
        state: SearchState.offline(
          query: 'Lon',
          recents: [recentSearch(london)],
        ),
      );

      expect(find.byType(SearchOfflineNotice), findsOneWidget);
      expect(find.text('RECENT SEARCHES'), findsOneWidget);
      expect(find.text('Clear all'), findsNothing);
      expect(find.byType(RecentSearchTile), findsOneWidget);
    });

    testWidgets('shows only the notice when offline with no recents', (
      tester,
    ) async {
      await pumpPage(
        tester,
        state: const SearchState.offline(query: 'Lon', recents: []),
      );

      expect(find.byType(SearchOfflineNotice), findsOneWidget);
      expect(find.text('RECENT SEARCHES'), findsNothing);
    });

    testWidgets('shows the weather copy and the dev hint for a 401', (
      tester,
    ) async {
      await pumpPage(
        tester,
        state: const SearchState.failure(
          query: 'Lon',
          failure: Failure.unauthorized(),
        ),
      );

      expect(find.text(en.errorUnauthorizedTitle), findsOneWidget);
      expect(find.text(en.errorUnauthorizedDevHint), findsOneWidget);
    });

    testWidgets('shows the search error copy for a server failure', (
      tester,
    ) async {
      await pumpPage(
        tester,
        state: const SearchState.failure(
          query: 'Lon',
          failure: Failure.server(statusCode: 500),
        ),
      );

      expect(
        find.text("We couldn't search right now. Please try again."),
        findsOneWidget,
      );
    });

    testWidgets('retries the failed query', (tester) async {
      await pumpPage(
        tester,
        state: const SearchState.failure(
          query: 'Lon',
          failure: Failure.server(statusCode: 500),
        ),
      );
      clearInteractions(bloc);

      await tester.tap(find.text('Retry'));

      verify(() => bloc.add(const SearchEvent.queryChanged('Lon'))).called(1);
    });
  });

  group('error actions', () {
    testWidgets('focuses the field for Search again', (tester) async {
      await pumpPage(
        tester,
        state: const SearchState.failure(
          query: 'Lon',
          failure: Failure.notFound(),
        ),
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      clearInteractions(bloc);

      await tester.tap(find.text('Search again'));
      await tester.pump();

      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
      verifyNever(() => bloc.add(any()));
    });

    for (final label in ['Allow location', 'Search a city']) {
      testWidgets('ignores the location action "$label"', (tester) async {
        await pumpPage(
          tester,
          state: const SearchState.failure(
            query: 'Lon',
            failure: Failure.locationPermissionDenied(),
          ),
        );
        clearInteractions(bloc);

        await tester.tap(find.text(label));
        await tester.pump();

        expect(tester.takeException(), isNull);
        verifyNever(() => bloc.add(any()));
      });
    }

    for (final failure in <Failure>[
      const Failure.locationPermanentlyDenied(),
      const Failure.locationServiceDisabled(),
    ]) {
      testWidgets('ignores the primary action of $failure', (tester) async {
        await pumpPage(
          tester,
          state: SearchState.failure(query: 'Lon', failure: failure),
        );
        clearInteractions(bloc);

        await tester.tap(find.byType(AppButton).first);
        await tester.pump();

        expect(tester.takeException(), isNull);
        verifyNever(() => bloc.add(any()));
      });
    }
  });

  group('typing', () {
    testWidgets('adds queryChanged as the user types', (tester) async {
      await pumpPage(tester);

      await tester.enterText(find.byType(TextField), 'Lon');

      verify(() => bloc.add(const SearchEvent.queryChanged('Lon'))).called(1);
    });

    testWidgets('clears the field, keeps focus and adds an empty query', (
      tester,
    ) async {
      await pumpPage(tester);
      await tester.enterText(find.byType(TextField), 'Lon');
      await tester.pump();
      clearInteractions(bloc);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
      verify(() => bloc.add(const SearchEvent.queryChanged(''))).called(1);
    });
  });

  group('browse mode', () {
    testWidgets('saves and opens City weather when a result is tapped', (
      tester,
    ) async {
      await pumpPage(
        tester,
        state: const SearchState.results(query: 'Lon', cities: [london]),
      );
      clearInteractions(bloc);

      await tester.tap(find.byType(CityResultTile));

      verify(() => bloc.add(const SearchEvent.resultSelected(london)))
          .called(1);
      final route =
          verify(() => router.push(captureAny())).captured.single
              as CityWeatherRoute;
      final args = route.args!;
      expect(args.city, london);
      expect(args.lat, london.lat);
      expect(args.lon, london.lon);
    });

    testWidgets('saves and opens City weather when a recent is tapped', (
      tester,
    ) async {
      await pumpPage(
        tester,
        state: SearchState.idle(recents: [recentSearch(london)]),
      );
      clearInteractions(bloc);

      await tester.tap(find.byType(RecentSearchTile));

      verify(() => bloc.add(const SearchEvent.resultSelected(london)))
          .called(1);
      final route =
          verify(() => router.push(captureAny())).captured.single
              as CityWeatherRoute;
      expect(route.args!.city, london);
    });

    testWidgets('hides the header in browse mode', (tester) async {
      await pumpPage(tester);

      expect(find.text('Choose your city'), findsNothing);
    });
  });

  group('pick mode', () {
    testWidgets('shows the Choose your city header', (tester) async {
      await pumpPage(tester, purpose: SearchPurpose.pickHomeCity);

      expect(find.text('Choose your city'), findsOneWidget);
      expect(find.text(en.chooseCityHelper), findsOneWidget);
    });

    testWidgets('saves and pops with the city when a result is tapped', (
      tester,
    ) async {
      await pumpPage(
        tester,
        purpose: SearchPurpose.pickHomeCity,
        state: const SearchState.results(query: 'Lon', cities: [london]),
      );
      clearInteractions(bloc);

      await tester.tap(find.byType(CityResultTile));

      verify(() => bloc.add(const SearchEvent.resultSelected(london)))
          .called(1);
      verify(() => router.maybePop<City>(london)).called(1);
      verifyNever(() => router.push(any()));
    });

    testWidgets('saves and pops with the city when a recent is tapped', (
      tester,
    ) async {
      await pumpPage(
        tester,
        purpose: SearchPurpose.pickHomeCity,
        state: SearchState.idle(recents: [recentSearch(london)]),
      );
      clearInteractions(bloc);

      await tester.tap(find.byType(RecentSearchTile));

      verify(() => bloc.add(const SearchEvent.resultSelected(london)))
          .called(1);
      verify(() => router.maybePop<City>(london)).called(1);
      verifyNever(() => router.push(any()));
    });
  });

  testWidgets('pops with no result when back is tapped', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.byType(BackButton));

    verify(() => router.maybePop<Object?>()).called(1);
  });

  group('clearing the recents', () {
    Future<void> openDialog(WidgetTester tester, int count) async {
      await pumpPage(
        tester,
        state: SearchState.idle(
          recents: [
            for (var i = 0; i < count; i++)
              recentSearch(
                City(name: 'City$i', country: 'IN', lat: i.toDouble(), lon: 0),
              ),
          ],
        ),
      );
      clearInteractions(bloc);
      await tester.tap(find.text('Clear all'));
      await tester.pumpAndSettle();
    }

    testWidgets('asks first, naming one recent city', (tester) async {
      await openDialog(tester, 1);

      expect(find.text('Clear recent searches?'), findsOneWidget);
      expect(find.text('This removes 1 recent city.'), findsOneWidget);
    });

    testWidgets('asks first, naming all recent cities', (tester) async {
      await openDialog(tester, 5);

      expect(find.text('This removes all 5 recent cities.'), findsOneWidget);
    });

    testWidgets('adds recentsCleared when confirmed', (tester) async {
      await openDialog(tester, 2);

      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();

      verify(() => bloc.add(const SearchEvent.recentsCleared())).called(1);
    });

    testWidgets('adds nothing when cancelled', (tester) async {
      await openDialog(tester, 2);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      verifyNever(() => bloc.add(any()));
    });

    testWidgets('shows no snackbar for other state changes', (tester) async {
      await pumpPage(tester);

      states.add(const SearchState.results(query: 'Lon', cities: [london]));
      await tester.pump();
      for (final other in const [
        SearchState.initial(),
        SearchState.loading(query: 'Par'),
        SearchState.noResults(query: 'Zzz'),
        SearchState.offline(query: 'Lon', recents: []),
        SearchState.failure(query: 'Lon', failure: Failure.unknown()),
      ]) {
        states.add(other);
        await tester.pump();
      }

      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('shows the clear failure once', (tester) async {
      final recents = [recentSearch(london)];
      await pumpPage(tester, state: SearchState.idle(recents: recents));

      states.add(
        SearchState.idle(recents: recents, notice: SearchNotice.clearFailed),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text(en.errorGenericTitle), findsOneWidget);

      states.add(
        SearchState.idle(recents: recents, notice: SearchNotice.clearFailed),
      );
      await tester.pump();

      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('layout', () {
    testWidgets('fills the width on a phone', (tester) async {
      await pumpPage(tester);

      expect(tester.getSize(find.byType(CitySearchField)).width, 390);
    });

    for (final size in const [Size(700, 1000), Size(1194, 834)]) {
      testWidgets('centres a 640 column at ${size.width}', (tester) async {
        await pumpPage(tester, size: size);

        final field = find.byType(CitySearchField);
        expect(tester.getSize(field).width, lessThanOrEqualTo(640));
        expect(tester.getCenter(field).dx, closeTo(size.width / 2, 1));
      });
    }

    final states = <String, SearchState>{
      'idle with recents': SearchState.idle(
        recents: [recentSearch(london), recentSearch(singapore)],
      ),
      'empty': const SearchState.idle(recents: []),
      'loading': const SearchState.loading(query: 'Lon'),
      'results': const SearchState.results(
        query: 'Lon',
        cities: [london, londonOntario],
      ),
      'no results': const SearchState.noResults(query: 'Londn'),
      'offline': SearchState.offline(
        query: 'Lon',
        recents: [recentSearch(london)],
      ),
      'failure': const SearchState.failure(
        query: 'Lon',
        failure: Failure.server(statusCode: 500),
      ),
    };
    for (final size in const [Size(390, 844), Size(320, 568)]) {
      for (final locale in const [Locale('en'), Locale('hi')]) {
        for (final entry in states.entries) {
          testWidgets('does not overflow at text scale 2.0: ${entry.key}, '
              '${size.width.toInt()}x${size.height.toInt()}, $locale', (
            tester,
          ) async {
            await pumpPage(
              tester,
              state: entry.value,
              size: size,
              locale: locale,
              textScale: 2,
            );

            expect(tester.takeException(), isNull);
          });
        }

        testWidgets('does not overflow at text scale 2.0 in pick mode, '
            '${size.width.toInt()}x${size.height.toInt()}, $locale', (
          tester,
        ) async {
          await pumpPage(
            tester,
            purpose: SearchPurpose.pickHomeCity,
            size: size,
            locale: locale,
            textScale: 2,
          );

          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('themes and languages', () {
    testWidgets('renders in Hindi', (tester) async {
      await pumpPage(
        tester,
        purpose: SearchPurpose.pickHomeCity,
        locale: const Locale('hi'),
      );

      expect(find.text(hi.searchEmptyTitle), findsOneWidget);
      expect(find.text(hi.chooseYourCity), findsOneWidget);
    });

    testWidgets('renders in dark', (tester) async {
      await pumpPage(tester, theme: AppTheme.dark());

      expect(find.text(en.searchEmptyTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

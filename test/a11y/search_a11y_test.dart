import 'package:auto_route/auto_route.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_state.dart';
import 'package:weather_app/features/search/domain/entities/search_purpose.dart';
import 'package:weather_app/features/search/presentation/bloc/search_bloc.dart';
import 'package:weather_app/features/search/presentation/bloc/search_event.dart';
import 'package:weather_app/features/search/presentation/bloc/search_state.dart';
import 'package:weather_app/features/search/presentation/pages/search_page.dart';

import '../helpers/a11y.dart';
import '../helpers/pump_app.dart';
import '../helpers/search_fixtures.dart';

class _MockSearchBloc extends MockBloc<SearchEvent, SearchState>
    implements SearchBloc;
class _MockStackRouter extends Mock implements StackRouter;
void main() {
  late _MockSearchBloc bloc;
  setUpAll(() {
    registerFallbackValue(london);
    registerFallbackValue(const SearchEvent.started());
    registerFallbackValue(CityWeatherRoute(lat: 0, lon: 0, city: london));
  });
  setUp(() {
    bloc = _MockSearchBloc();
    getIt.registerFactory<SearchBloc>(() => bloc);
  });
  tearDown(getIt.reset);
  Future<void> pumpSearch(
    WidgetTester tester, {
    required SearchState state,
    required ThemeData theme,
    SearchPurpose purpose = SearchPurpose.browse,
    ConnectivityState? connectivity,
    bool settle = true,
  }) async {
    whenListen(bloc, const Stream<SearchState>.empty(), initialState: state);
    setSurface(tester, phone);
    await tester.pumpApp(
      StackRouterScope(
        controller: _MockStackRouter(),
        stateHash: 0,
        child: SearchPage(purpose: purpose),
      ),
      theme: theme,
      connectivity: connectivity,
    );
    // The loading skeleton's shimmer never settles.
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  final recents = [recentSearch(london), recentSearch(singapore)];
  final states = <String, ({SearchState state, SearchPurpose purpose})>{
    'recents': (
      state: SearchState.idle(recents: recents),
      purpose: SearchPurpose.browse,
    ),
    'empty recents': (
      state: const SearchState.idle(recents: []),
      purpose: SearchPurpose.browse,
    ),
    'results': (
      state: const SearchState.results(
        query: 'lon',
        cities: [london, londonOntario],
      ),
      purpose: SearchPurpose.browse,
    ),
    'no results': (
      state: const SearchState.noResults(query: 'zzzz'),
      purpose: SearchPurpose.browse,
    ),
    'error': (
      state: const SearchState.failure(query: 'lon', failure: Failure.server()),
      purpose: SearchPurpose.browse,
    ),
    'pick mode': (
      state: SearchState.idle(recents: recents),
      purpose: SearchPurpose.pickHomeCity,
    ),
  };
  group('Search accessibility', () {
    for (final theme in {
      'light': AppTheme.light,
      'dark': AppTheme.dark,
    }.entries) {
      for (final entry in states.entries) {
        testWidgets(
          '${entry.key} meets the tap target, label and contrast guidelines '
          '(${theme.key})',
          (tester) async {
            await pumpSearch(
              tester,
              state: entry.value.state,
              purpose: entry.value.purpose,
              theme: theme.value(),
            );
            await expectAccessible(tester);
          },
        );
      }
      testWidgets(
        'the offline notice meets the guidelines under the offline strip '
        '(${theme.key})',
        (tester) async {
          await pumpSearch(
            tester,
            state: SearchState.offline(query: 'lon', recents: recents),
            theme: theme.value(),
            connectivity: const ConnectivityState.offline(),
          );
          await expectAccessible(tester);
        },
      );
      testWidgets('loading meets the target guidelines (${theme.key})', (
        tester,
      ) async {
        await pumpSearch(
          tester,
          state: const SearchState.loading(query: 'lon'),
          theme: theme.value(),
          settle: false,
        );
        await expectAccessible(tester, contrast: false);
      });
    }
  });
}

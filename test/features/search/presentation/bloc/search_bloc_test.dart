import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/domain/entities/recent_search.dart';
import 'package:weather_app/features/search/domain/usecases/clear_recent_searches_use_case.dart';
import 'package:weather_app/features/search/domain/usecases/get_recent_searches_use_case.dart';
import 'package:weather_app/features/search/domain/usecases/save_recent_search_use_case.dart';
import 'package:weather_app/features/search/domain/usecases/search_cities_use_case.dart';
import 'package:weather_app/features/search/presentation/bloc/search_bloc.dart';
import 'package:weather_app/features/search/presentation/bloc/search_event.dart';
import 'package:weather_app/features/search/presentation/bloc/search_state.dart';

import '../../../../helpers/search_fixtures.dart';

class _MockSearchCities extends Mock implements SearchCities;

class _MockGetRecents extends Mock implements GetRecentSearches;

class _MockSaveRecent extends Mock implements SaveRecentSearch;

class _MockClearRecents extends Mock implements ClearRecentSearches;

void main() {
  const wait = Duration(milliseconds: 450);
  final recent = recentSearch(london);

  late _MockSearchCities searchCities;
  late _MockGetRecents getRecents;
  late _MockSaveRecent saveRecent;
  late _MockClearRecents clearRecents;

  setUpAll(() => registerFallbackValue(london));

  setUp(() {
    searchCities = _MockSearchCities();
    getRecents = _MockGetRecents();
    saveRecent = _MockSaveRecent();
    clearRecents = _MockClearRecents();
    when(() => getRecents())
        .thenAnswer((_) async => Result<List<RecentSearch>>.success([recent]));
    when(() => saveRecent(any()))
        .thenAnswer((_) async => const Result<void>.success(null));
    when(() => clearRecents())
        .thenAnswer((_) async => const Result<void>.success(null));
  });

  SearchBloc build() =>
      SearchBloc(searchCities, getRecents, saveRecent, clearRecents);

  void stubSearch(String query, Result<List<City>> result) =>
      when(() => searchCities(query)).thenAnswer((_) async => result);

  test('debounce is 400 ms', () {
    expect(SearchBloc.debounce, const Duration(milliseconds: 400));
  });

  test('starts in initial', () {
    expect(build().state, const SearchState.initial());
  });

  group('started', () {
    blocTest<SearchBloc, SearchState>(
      'emits [idle(recents)] when started',
      build: build,
      act: (bloc) => bloc.add(const SearchEvent.started()),
      expect: () => [
        SearchState.idle(recents: [recent]),
      ],
    );

    blocTest<SearchBloc, SearchState>(
      'emits [idle([])] when started and recents fail to load',
      setUp: () => when(() => getRecents()).thenAnswer(
        (_) async => const Result<List<RecentSearch>>.err(Failure.cache()),
      ),
      build: build,
      act: (bloc) => bloc.add(const SearchEvent.started()),
      expect: () => [const SearchState.idle(recents: [])],
    );

    blocTest<SearchBloc, SearchState>(
      'does not overwrite a search with late recents from started',
      setUp: () {
        final completer = Completer<Result<List<RecentSearch>>>();
        when(() => getRecents()).thenAnswer((_) => completer.future);
        stubSearch('Lon', const Result.success([london]));
        Future<void>.delayed(
          wait * 2,
          () =>
              completer.complete(Result<List<RecentSearch>>.success([recent])),
        );
      },
      build: build,
      act: (bloc) {
        bloc
          ..add(const SearchEvent.started())
          ..add(const SearchEvent.queryChanged('Lon'));
      },
      wait: wait * 3,
      expect: () => [
        const SearchState.loading(query: 'Lon'),
        const SearchState.results(query: 'Lon', cities: [london]),
      ],
    );
  });

  group('queryChanged', () {
    blocTest<SearchBloc, SearchState>(
      'emits [loading, results] when a query settles',
      setUp: () =>
          stubSearch('Lon', const Result.success([london, londonOntario])),
      build: build,
      act: (bloc) => bloc.add(const SearchEvent.queryChanged('Lon')),
      wait: wait,
      expect: () => [
        const SearchState.loading(query: 'Lon'),
        const SearchState.results(
          query: 'Lon',
          cities: [london, londonOntario],
        ),
      ],
      verify: (_) => verify(() => searchCities('Lon')).called(1),
    );

    blocTest<SearchBloc, SearchState>(
      'searches once, for the last query, when typing within 400 ms',
      setUp: () => stubSearch('Lon', const Result.success([london])),
      build: build,
      act: (bloc) {
        bloc
          ..add(const SearchEvent.queryChanged('L'))
          ..add(const SearchEvent.queryChanged('Lo'))
          ..add(const SearchEvent.queryChanged('Lon'));
      },
      wait: wait,
      expect: () => [
        const SearchState.loading(query: 'Lon'),
        const SearchState.results(query: 'Lon', cities: [london]),
      ],
      verify: (_) {
        verify(() => searchCities('Lon')).called(1);
        verifyNever(() => searchCities('L'));
        verifyNever(() => searchCities('Lo'));
      },
    );

    blocTest<SearchBloc, SearchState>(
      'trims the query',
      setUp: () => stubSearch('Lon', const Result.success([london])),
      build: build,
      act: (bloc) => bloc.add(const SearchEvent.queryChanged('  Lon ')),
      wait: wait,
      expect: () => [
        const SearchState.loading(query: 'Lon'),
        const SearchState.results(query: 'Lon', cities: [london]),
      ],
    );

    blocTest<SearchBloc, SearchState>(
      'never emits a result for a search a newer query replaced',
      setUp: () {
        final slow = Completer<Result<List<City>>>();
        when(() => searchCities('Lon')).thenAnswer((_) => slow.future);
        stubSearch('Par', const Result.success([singapore]));
        Future<void>.delayed(
          wait * 3,
          () => slow.complete(const Result.success([london])),
        );
      },
      build: build,
      act: (bloc) async {
        bloc.add(const SearchEvent.queryChanged('Lon'));
        await Future<void>.delayed(wait);
        bloc.add(const SearchEvent.queryChanged('Par'));
      },
      wait: wait * 4,
      expect: () => [
        const SearchState.loading(query: 'Lon'),
        const SearchState.loading(query: 'Par'),
        const SearchState.results(query: 'Par', cities: [singapore]),
      ],
    );

    blocTest<SearchBloc, SearchState>(
      'keeps the running search when the same query arrives with a trailing '
      'space',
      setUp: () {
        final slow = Completer<Result<List<City>>>();
        when(() => searchCities('Lon')).thenAnswer((_) => slow.future);
        Future<void>.delayed(
          wait * 3,
          () => slow.complete(const Result.success([london])),
        );
      },
      build: build,
      act: (bloc) async {
        bloc.add(const SearchEvent.queryChanged('Lon'));
        await Future<void>.delayed(wait);
        bloc.add(const SearchEvent.queryChanged('Lon '));
      },
      wait: wait * 4,
      expect: () => [
        const SearchState.loading(query: 'Lon'),
        const SearchState.results(query: 'Lon', cities: [london]),
      ],
      verify: (_) => verify(() => searchCities('Lon')).called(1),
    );

    for (final blank in ['', '   ']) {
      blocTest<SearchBloc, SearchState>(
        'emits [idle(recents)] for the query "$blank", without searching',
        build: build,
        seed: () => const SearchState.results(query: 'Lon', cities: [london]),
        act: (bloc) => bloc.add(SearchEvent.queryChanged(blank)),
        wait: wait,
        expect: () => [
          SearchState.idle(recents: [recent]),
        ],
        verify: (_) => verifyNever(() => searchCities(any())),
      );
    }

    blocTest<SearchBloc, SearchState>(
      'does nothing when the query equals the current results query',
      build: build,
      seed: () => const SearchState.results(query: 'Lon', cities: [london]),
      act: (bloc) => bloc.add(const SearchEvent.queryChanged('Lon ')),
      wait: wait,
      expect: () => <SearchState>[],
      verify: (_) => verifyNever(() => searchCities(any())),
    );

    blocTest<SearchBloc, SearchState>(
      'does nothing when the query equals the current no-results query',
      build: build,
      seed: () => const SearchState.noResults(query: 'Zzz'),
      act: (bloc) => bloc.add(const SearchEvent.queryChanged('Zzz')),
      wait: wait,
      expect: () => <SearchState>[],
    );

    blocTest<SearchBloc, SearchState>(
      'searches again for the same query after a failure (Retry)',
      setUp: () => stubSearch('Lon', const Result.success([london])),
      build: build,
      seed: () => const SearchState.failure(
        query: 'Lon',
        failure: Failure.server(statusCode: 500),
      ),
      act: (bloc) => bloc.add(const SearchEvent.queryChanged('Lon')),
      wait: wait,
      expect: () => [
        const SearchState.loading(query: 'Lon'),
        const SearchState.results(query: 'Lon', cities: [london]),
      ],
    );

    blocTest<SearchBloc, SearchState>(
      'searches again for the same query while offline',
      setUp: () => stubSearch('Lon', const Result.success([london])),
      build: build,
      seed: () => const SearchState.offline(query: 'Lon', recents: []),
      act: (bloc) => bloc.add(const SearchEvent.queryChanged('Lon')),
      wait: wait,
      expect: () => [
        const SearchState.loading(query: 'Lon'),
        const SearchState.results(query: 'Lon', cities: [london]),
      ],
    );

    blocTest<SearchBloc, SearchState>(
      'emits noResults for Success([])',
      setUp: () => stubSearch('Zzz', const Result.success([])),
      build: build,
      act: (bloc) => bloc.add(const SearchEvent.queryChanged('Zzz')),
      wait: wait,
      expect: () => [
        const SearchState.loading(query: 'Zzz'),
        const SearchState.noResults(query: 'Zzz'),
      ],
    );

    blocTest<SearchBloc, SearchState>(
      'emits noResults for NotFoundFailure',
      setUp: () => stubSearch('Zzz', const Result.err(Failure.notFound())),
      build: build,
      act: (bloc) => bloc.add(const SearchEvent.queryChanged('Zzz')),
      wait: wait,
      expect: () => [
        const SearchState.loading(query: 'Zzz'),
        const SearchState.noResults(query: 'Zzz'),
      ],
    );

    blocTest<SearchBloc, SearchState>(
      'emits offline with the recents for NetworkFailure',
      setUp: () => stubSearch('Lon', const Result.err(Failure.network())),
      build: build,
      act: (bloc) => bloc.add(const SearchEvent.queryChanged('Lon')),
      wait: wait,
      expect: () => [
        const SearchState.loading(query: 'Lon'),
        SearchState.offline(query: 'Lon', recents: [recent]),
      ],
    );

    blocTest<SearchBloc, SearchState>(
      'emits offline with no recents when they fail to load',
      setUp: () {
        stubSearch('Lon', const Result.err(Failure.network()));
        when(() => getRecents()).thenAnswer(
          (_) async => const Result<List<RecentSearch>>.err(Failure.cache()),
        );
      },
      build: build,
      act: (bloc) => bloc.add(const SearchEvent.queryChanged('Lon')),
      wait: wait,
      expect: () => [
        const SearchState.loading(query: 'Lon'),
        const SearchState.offline(query: 'Lon', recents: []),
      ],
    );

    for (final failure in <Failure>[
      const Failure.unauthorized(),
      const Failure.rateLimit(),
      const Failure.server(statusCode: 500),
      const Failure.unknown(),
      const Failure.cache(),
      const Failure.locationPermissionDenied(),
      const Failure.locationPermanentlyDenied(),
      const Failure.locationServiceDisabled(),
    ]) {
      blocTest<SearchBloc, SearchState>(
        'emits failure for $failure',
        setUp: () => stubSearch('Lon', Result<List<City>>.err(failure)),
        build: build,
        act: (bloc) => bloc.add(const SearchEvent.queryChanged('Lon')),
        wait: wait,
        expect: () => [
          const SearchState.loading(query: 'Lon'),
          SearchState.failure(query: 'Lon', failure: failure),
        ],
      );
    }
  });

  group('resultSelected', () {
    blocTest<SearchBloc, SearchState>(
      'saves the selected city and emits nothing',
      build: build,
      act: (bloc) => bloc.add(const SearchEvent.resultSelected(london)),
      expect: () => <SearchState>[],
      verify: (_) => verify(() => saveRecent(london)).called(1),
    );

    blocTest<SearchBloc, SearchState>(
      'emits nothing when saving fails',
      setUp: () =>
          when(() => saveRecent(any()))
              .thenAnswer((_) async => const Result<void>.err(Failure.cache())),
      build: build,
      act: (bloc) => bloc.add(const SearchEvent.resultSelected(london)),
      expect: () => <SearchState>[],
      verify: (_) => verify(() => saveRecent(london)).called(1),
    );
  });

  group('recentsCleared', () {
    blocTest<SearchBloc, SearchState>(
      'emits [idle([])] when recents are cleared',
      build: build,
      seed: () => SearchState.idle(recents: [recent]),
      act: (bloc) => bloc.add(const SearchEvent.recentsCleared()),
      expect: () => [const SearchState.idle(recents: [])],
      verify: (_) => verify(() => clearRecents()).called(1),
    );

    blocTest<SearchBloc, SearchState>(
      'keeps the recents and sets clearFailed when clearing fails',
      setUp: () =>
          when(() => clearRecents())
              .thenAnswer((_) async => const Result<void>.err(Failure.cache())),
      build: build,
      seed: () => SearchState.idle(recents: [recent]),
      act: (bloc) => bloc.add(const SearchEvent.recentsCleared()),
      expect: () => [
        SearchState.idle(recents: [recent], notice: SearchNotice.clearFailed),
      ],
    );

    blocTest<SearchBloc, SearchState>(
      'shows a second clear failure as a new state',
      setUp: () =>
          when(() => clearRecents())
              .thenAnswer((_) async => const Result<void>.err(Failure.cache())),
      build: build,
      seed: () =>
          SearchState.idle(recents: [recent], notice: SearchNotice.clearFailed),
      act: (bloc) => bloc.add(const SearchEvent.recentsCleared()),
      expect: () => [
        SearchState.idle(recents: [recent]),
        SearchState.idle(recents: [recent], notice: SearchNotice.clearFailed),
      ],
    );

    for (final other in <SearchState>[
      const SearchState.initial(),
      const SearchState.loading(query: 'Lon'),
      const SearchState.results(query: 'Lon', cities: [london]),
      const SearchState.noResults(query: 'Zzz'),
      const SearchState.offline(query: 'Lon', recents: []),
      const SearchState.failure(query: 'Lon', failure: Failure.unknown()),
    ]) {
      blocTest<SearchBloc, SearchState>(
        'ignores recentsCleared in ${other.runtimeType}',
        build: build,
        seed: () => other,
        act: (bloc) => bloc.add(const SearchEvent.recentsCleared()),
        expect: () => <SearchState>[],
        verify: (_) => verifyNever(() => clearRecents()),
      );
    }
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/search/domain/entities/recent_search.dart';
import 'package:weather_app/features/search/domain/repositories/recent_searches_repository.dart';
import 'package:weather_app/features/search/domain/usecases/get_recent_searches_use_case.dart';

import '../../../../helpers/search_fixtures.dart';

class _MockRecentSearchesRepository extends Mock
    implements RecentSearchesRepository;

void main() {
  late _MockRecentSearchesRepository repository;
  late GetRecentSearches useCase;

  setUp(() {
    repository = _MockRecentSearchesRepository();
    useCase = GetRecentSearches(repository);
  });

  test('asks for the newest 10', () async {
    when(() => repository.recent(limit: any(named: 'limit')))
        .thenAnswer((_) async => const Result<List<RecentSearch>>.success([]));

    await useCase();

    verify(() => repository.recent(limit: 10)).called(1);
  });

  test('passes the list through', () async {
    final recents = [recentSearch(london), recentSearch(singapore)];
    when(() => repository.recent(limit: any(named: 'limit')))
        .thenAnswer((_) async => Result<List<RecentSearch>>.success(recents));

    expect(await useCase(), Result<List<RecentSearch>>.success(recents));
  });

  test('passes CacheFailure through', () async {
    when(() => repository.recent(limit: any(named: 'limit'))).thenAnswer(
      (_) async => const Result<List<RecentSearch>>.err(Failure.cache()),
    );

    expect(
      await useCase(),
      const Result<List<RecentSearch>>.err(Failure.cache()),
    );
  });
}

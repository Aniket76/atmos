import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/search/domain/repositories/recent_searches_repository.dart';
import 'package:weather_app/features/search/domain/usecases/save_recent_search_use_case.dart';

import '../../../../helpers/search_fixtures.dart';

class _MockRecentSearchesRepository extends Mock
    implements RecentSearchesRepository;

void main() {
  setUpAll(() => registerFallbackValue(london));

  late _MockRecentSearchesRepository repository;
  late SaveRecentSearch useCase;

  setUp(() {
    repository = _MockRecentSearchesRepository();
    useCase = SaveRecentSearch(repository);
  });

  test('keeps at most 10', () {
    expect(SaveRecentSearch.maxRecents, 10);
  });

  test('saves the city with keep: 10', () async {
    when(() => repository.save(any(), keep: any(named: 'keep')))
        .thenAnswer((_) async => const Result<void>.success(null));

    final result = await useCase(london);

    expect(result, const Result<void>.success(null));
    verify(() => repository.save(london, keep: 10)).called(1);
  });

  test('passes CacheFailure through', () async {
    when(() => repository.save(any(), keep: any(named: 'keep')))
        .thenAnswer((_) async => const Result<void>.err(Failure.cache()));

    expect(await useCase(london), const Result<void>.err(Failure.cache()));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/search/domain/repositories/recent_searches_repository.dart';
import 'package:weather_app/features/search/domain/usecases/clear_recent_searches_use_case.dart';

class _MockRecentSearchesRepository extends Mock
    implements RecentSearchesRepository;

void main() {
  late _MockRecentSearchesRepository repository;
  late ClearRecentSearches useCase;

  setUp(() {
    repository = _MockRecentSearchesRepository();
    useCase = ClearRecentSearches(repository);
  });

  test('clears through the repository', () async {
    when(repository.clear)
        .thenAnswer((_) async => const Result<void>.success(null));

    expect(await useCase(), const Result<void>.success(null));
    verify(repository.clear).called(1);
  });

  test('passes CacheFailure through', () async {
    when(repository.clear)
        .thenAnswer((_) async => const Result<void>.err(Failure.cache()));

    expect(await useCase(), const Result<void>.err(Failure.cache()));
  });
}

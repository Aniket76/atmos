import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/favorites/domain/entities/add_favorite_outcome.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:weather_app/features/favorites/domain/usecases/add_favorite_use_case.dart';

import '../../../../helpers/weather_fixtures.dart';

class _MockFavoritesRepository extends Mock implements FavoritesRepository;

void main() {
  setUpAll(() => registerFallbackValue(pune));

  late _MockFavoritesRepository repository;
  late AddFavorite useCase;

  setUp(() {
    repository = _MockFavoritesRepository();
    useCase = AddFavorite(repository);
    when(() => repository.add(pune))
        .thenAnswer((_) async => const Result<void>.success(null));
  });

  void stubCount(int count) =>
      when(repository.count)
          .thenAnswer((_) async => Result<int>.success(count));

  test('adds the city and returns added under the limit', () async {
    stubCount(3);

    final result = await useCase(pune);

    expect(
      result,
      const Result<AddFavoriteOutcome>.success(AddFavoriteOutcome.added),
    );
    verify(() => repository.add(pune)).called(1);
  });

  test('adds the 10th city at a count of 9', () async {
    stubCount(9);

    final result = await useCase(pune);

    expect(
      result,
      const Result<AddFavoriteOutcome>.success(AddFavoriteOutcome.added),
    );
  });

  test('returns limitReached and writes nothing at 10', () async {
    stubCount(10);

    final result = await useCase(pune);

    expect(
      result,
      const Result<AddFavoriteOutcome>.success(AddFavoriteOutcome.limitReached),
    );
    verifyNever(() => repository.add(any()));
  });

  test('returns limitReached and writes nothing above 10', () async {
    stubCount(11);

    final result = await useCase(pune);

    expect(
      result,
      const Result<AddFavoriteOutcome>.success(AddFavoriteOutcome.limitReached),
    );
    verifyNever(() => repository.add(any()));
  });

  test('returns the failure and writes nothing when counting fails', () async {
    when(repository.count)
        .thenAnswer((_) async => const Result<int>.err(Failure.cache()));

    final result = await useCase(pune);

    expect(result, const Result<AddFavoriteOutcome>.err(Failure.cache()));
    verifyNever(() => repository.add(any()));
  });

  test('returns the failure when adding fails', () async {
    stubCount(2);
    when(() => repository.add(pune))
        .thenAnswer((_) async => const Result<void>.err(Failure.cache()));

    final result = await useCase(pune);

    expect(result, const Result<AddFavoriteOutcome>.err(Failure.cache()));
  });

  test('exposes a limit of 10', () {
    expect(AddFavorite.maxFavorites, 10);
  });
}

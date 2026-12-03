import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/favorites/domain/entities/add_favorite_outcome.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:weather_app/features/favorites/domain/usecases/restore_favorite_use_case.dart';

import '../../../../helpers/favorites_fixtures.dart';

class _MockFavoritesRepository extends Mock implements FavoritesRepository;

void main() {
  late _MockFavoritesRepository repository;
  late RestoreFavorite useCase;
  final removed = favorite(mumbai, sortOrder: 2);

  setUpAll(() => registerFallbackValue(removed));

  setUp(() {
    repository = _MockFavoritesRepository();
    useCase = RestoreFavorite(repository);
    when(() => repository.restore(any()))
        .thenAnswer((_) async => const Result<void>.success(null));
  });

  void stubCount(int count) =>
      when(repository.count)
          .thenAnswer((_) async => Result<int>.success(count));

  test('restores and returns added under the limit', () async {
    stubCount(9);

    final result = await useCase(removed);

    expect(
      result,
      const Result<AddFavoriteOutcome>.success(AddFavoriteOutcome.added),
    );
    verify(() => repository.restore(removed)).called(1);
  });

  test('returns limitReached at 10 and writes nothing', () async {
    stubCount(10);

    final result = await useCase(removed);

    expect(
      result,
      const Result<AddFavoriteOutcome>.success(AddFavoriteOutcome.limitReached),
    );
    verifyNever(() => repository.restore(any()));
  });

  test('returns limitReached above 10', () async {
    stubCount(11);

    final result = await useCase(removed);

    expect(
      result,
      const Result<AddFavoriteOutcome>.success(AddFavoriteOutcome.limitReached),
    );
    verifyNever(() => repository.restore(any()));
  });

  test('returns the count failure and writes nothing', () async {
    when(repository.count)
        .thenAnswer((_) async => const Result<int>.err(CacheFailure()));

    final result = await useCase(removed);

    expect(result, const Result<AddFavoriteOutcome>.err(CacheFailure()));
    verifyNever(() => repository.restore(any()));
  });

  test('returns the restore failure', () async {
    stubCount(3);
    when(() => repository.restore(any()))
        .thenAnswer((_) async => const Result<void>.err(CacheFailure()));

    final result = await useCase(removed);

    expect(result, const Result<AddFavoriteOutcome>.err(CacheFailure()));
  });
}

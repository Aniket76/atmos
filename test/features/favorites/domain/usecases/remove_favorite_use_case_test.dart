import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:weather_app/features/favorites/domain/usecases/remove_favorite_use_case.dart';

import '../../../../helpers/weather_fixtures.dart';

class _MockFavoritesRepository extends Mock implements FavoritesRepository;

void main() {
  late _MockFavoritesRepository repository;
  late RemoveFavorite useCase;

  setUp(() {
    repository = _MockFavoritesRepository();
    useCase = RemoveFavorite(repository);
  });

  test('removes the city through the repository', () async {
    when(() => repository.remove(pune))
        .thenAnswer((_) async => const Result<void>.success(null));

    final result = await useCase(pune);

    expect(result, const Result<void>.success(null));
    verify(() => repository.remove(pune)).called(1);
  });

  test('returns the repository failure', () async {
    when(() => repository.remove(pune))
        .thenAnswer((_) async => const Result<void>.err(Failure.cache()));

    expect(await useCase(pune), const Result<void>.err(Failure.cache()));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:weather_app/features/favorites/domain/usecases/reorder_favorites_use_case.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

import '../../../../helpers/favorites_fixtures.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockFavoritesRepository extends Mock implements FavoritesRepository;

void main() {
  late _MockFavoritesRepository repository;
  late ReorderFavorites useCase;

  setUp(() {
    repository = _MockFavoritesRepository();
    useCase = ReorderFavorites(repository);
  });

  test('passes the cities to reorder and returns its result', () async {
    final ordered = <City>[mumbai, pune];
    when(() => repository.reorder(ordered))
        .thenAnswer((_) async => const Result<void>.success(null));

    final result = await useCase(ordered);

    expect(result, const Result<void>.success(null));
    verify(() => repository.reorder(ordered)).called(1);
  });

  test('returns the failure when reorder fails', () async {
    when(() => repository.reorder(any()))
        .thenAnswer((_) async => const Result<void>.err(CacheFailure()));

    final result = await useCase([pune]);

    expect(result, const Result<void>.err(CacheFailure()));
  });
}

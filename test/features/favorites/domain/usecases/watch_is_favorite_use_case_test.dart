import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:weather_app/features/favorites/domain/usecases/watch_is_favorite_use_case.dart';

import '../../../../helpers/weather_fixtures.dart';

class _MockFavoritesRepository extends Mock implements FavoritesRepository;

void main() {
  test('passes the repository stream through for the city', () async {
    final repository = _MockFavoritesRepository();
    final controller = StreamController<bool>();
    when(() => repository.watchIsFavorite(pune))
        .thenAnswer((_) => controller.stream);

    final expectation = expectLater(
      WatchIsFavorite(repository)(pune),
      emitsInOrder([false, true, false]),
    );
    controller
      ..add(false)
      ..add(true)
      ..add(false);
    await expectation;
    await controller.close();

    verify(() => repository.watchIsFavorite(pune)).called(1);
  });
}

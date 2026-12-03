import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:weather_app/features/favorites/domain/usecases/watch_favorites_use_case.dart';

import '../../../../helpers/favorites_fixtures.dart';
import '../../../../helpers/weather_fixtures.dart';

class _MockFavoritesRepository extends Mock implements FavoritesRepository;

void main() {
  test('emits what the repository watchAll emits', () {
    final repository = _MockFavoritesRepository();
    final list = [favorite(pune), favorite(mumbai, sortOrder: 1)];
    when(repository.watchAll).thenAnswer((_) => Stream.value(list));

    expect(WatchFavorites(repository)(), emits(list));
  });
}

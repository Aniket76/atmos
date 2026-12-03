import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:weather_app/features/favorites/domain/usecases/watch_favorites_count_use_case.dart';

class _MockFavoritesRepository extends Mock implements FavoritesRepository;

void main() {
  test('passes the count stream through in order', () async {
    final repository = _MockFavoritesRepository();
    final controller = StreamController<int>();
    when(repository.watchCount).thenAnswer((_) => controller.stream);

    final expectation = expectLater(
      WatchFavoritesCount(repository)(),
      emitsInOrder([0, 1, 10]),
    );
    controller
      ..add(0)
      ..add(1)
      ..add(10);
    await expectation;
    await controller.close();
  });
}

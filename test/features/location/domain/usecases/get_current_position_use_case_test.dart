import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/features/location/domain/repositories/location_repository.dart';
import 'package:weather_app/features/location/domain/usecases/get_current_position_use_case.dart';

class _MockLocationRepository extends Mock implements LocationRepository;

void main() {
  late _MockLocationRepository repository;
  late GetCurrentPosition useCase;

  setUp(() {
    repository = _MockLocationRepository();
    useCase = GetCurrentPosition(repository);
  });

  test('returns the position', () async {
    const position = Coordinates(lat: 1, lon: 2);
    when(repository.getCurrentPosition)
        .thenAnswer((_) async => const Result.success(position));

    expect(await useCase(), const Result<Coordinates>.success(position));
  });

  test('passes on the failure', () async {
    when(repository.getCurrentPosition).thenAnswer(
      (_) async => const Result.err(Failure.locationPermissionDenied()),
    );

    expect(
      await useCase(),
      const Result<Coordinates>.err(Failure.locationPermissionDenied()),
    );
  });
}

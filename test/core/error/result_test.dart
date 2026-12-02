import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';

String describe(Result<int> result) => switch (result) {
  Success(:final value) => 'value $value',
  Err(:final failure) => 'failure $failure',
};

void main() {
  group('Result', () {
    test('Success holds its value and reads through an exhaustive switch', () {
      const result = Result<int>.success(42);

      expect(result, isA<Success<int>>());
      expect(describe(result), 'value 42');
    });

    test('Err holds its failure and reads through an exhaustive switch', () {
      const result = Result<int>.err(Failure.notFound());

      expect(result, isA<Err<int>>());
      expect((result as Err<int>).failure, const Failure.notFound());
      expect(describe(result), startsWith('failure'));
    });

    test('compares by value, so Bloc states holding results stay equal', () {
      expect(const Result.success(1), const Result.success(1));
      expect(const Result.success(1), isNot(const Result.success(2)));
      expect(
        const Result<int>.err(Failure.network()),
        const Result<int>.err(Failure.network()),
      );
      expect(
        const Result<int>.err(Failure.network()),
        isNot(const Result<int>.err(Failure.cache())),
      );
    });

    test('a Success and an Err are never equal', () {
      expect(
        const Result<Object?>.success(null),
        isNot(const Result<Object?>.err(Failure.unknown())),
      );
    });

    test('toString shows the value or failure', () {
      expect(const Result.success(7).toString(), contains('7'));
      expect(
        const Result<int>.err(Failure.rateLimit()).toString(),
        contains('rateLimit'),
      );
    });
  });
}

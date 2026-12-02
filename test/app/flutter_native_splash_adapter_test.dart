import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/flutter_native_splash_adapter.dart';

class _MockWidgetsBinding extends Mock implements WidgetsBinding;

void main() {
  late _MockWidgetsBinding binding;

  setUp(() => binding = _MockWidgetsBinding());

  group('FlutterNativeSplashAdapter', () {
    test('preserve defers the first frame', () {
      const FlutterNativeSplashAdapter().preserve(binding);

      verify(binding.deferFirstFrame).called(1);
      verifyNever(binding.allowFirstFrame);
    });

    test('remove allows the first frame', () {
      const FlutterNativeSplashAdapter()
        ..preserve(binding)
        ..remove();

      verify(binding.allowFirstFrame).called(1);
    });
  });
}

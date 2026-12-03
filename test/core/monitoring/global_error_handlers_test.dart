import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/monitoring/crash_reporter.dart';
import 'package:weather_app/core/monitoring/forced_test_crash.dart';
import 'package:weather_app/core/monitoring/global_error_handlers.dart';

class _MockCrashReporter extends Mock implements CrashReporter;

void main() {
  late Talker talker;
  late CrashReporter crashReporter;

  setUp(() {
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    crashReporter = _MockCrashReporter();
    when(
      () => crashReporter.recordError(any(), any(), fatal: any(named: 'fatal')),
    ).thenAnswer((_) async {});

    // The test framework owns these handlers; put them back afterwards.
    final flutterOnError = FlutterError.onError;
    final platformOnError = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = flutterOnError;
      PlatformDispatcher.instance.onError = platformOnError;
    });

    installGlobalErrorHandlers(
      logger: AppLogger(talker),
      crashReporter: crashReporter,
    );
  });

  group('installGlobalErrorHandlers', () {
    test('logs a Flutter framework error and reports it as fatal', () {
      final error = StateError('build failed');
      final stackTrace = StackTrace.current;

      FlutterError.onError!(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );

      verify(() => crashReporter.recordError(error, stackTrace, fatal: true))
          .called(1);
      final entry = talker.history.single;
      expect(entry.logLevel, LogLevel.error);
      expect(entry.exception, same(error));
    });

    test('logs any other uncaught error, reports it as fatal and marks it '
        'handled', () {
      final error = StateError('async failure');
      final stackTrace = StackTrace.current;

      final handled = PlatformDispatcher.instance.onError!(error, stackTrace);

      expect(handled, isTrue);
      verify(() => crashReporter.recordError(error, stackTrace, fatal: true))
          .called(1);
      final entry = talker.history.single;
      expect(entry.logLevel, LogLevel.error);
      expect(entry.exception, same(error));
    });

    test('logs a ForcedTestCrash and reports it as fatal', () {
      final error = ForcedTestCrash();
      final stackTrace = StackTrace.current;

      final handled = PlatformDispatcher.instance.onError!(error, stackTrace);

      expect(handled, isTrue);
      verify(() => crashReporter.recordError(error, stackTrace, fatal: true))
          .called(1);
      expect(talker.history.single.exception, same(error));
    });
  });
}

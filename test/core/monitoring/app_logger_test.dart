import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';

void main() {
  group('AppLogger', () {
    late Talker talker;
    late AppLogger logger;

    setUp(() {
      talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
      logger = AppLogger(talker);
    });

    test('exposes the Talker it writes to', () {
      expect(logger.talker, same(talker));
    });

    test('writes each method at its own level', () {
      logger
        ..debug('d')
        ..info('i')
        ..warning('w')
        ..error('e');

      expect(talker.history.map((entry) => (entry.logLevel, entry.message)), [
        (LogLevel.debug, 'd'),
        (LogLevel.info, 'i'),
        (LogLevel.warning, 'w'),
        (LogLevel.error, 'e'),
      ]);
    });

    test('keeps the error and stack trace passed to error', () {
      final error = StateError('boom');
      final stackTrace = StackTrace.current;

      logger.error('Failed', error, stackTrace);

      final entry = talker.history.single;
      expect(entry.exception, same(error));
      expect(entry.stackTrace, same(stackTrace));
    });
  });

  group('AppLogger.levelFor', () {
    test('keeps everything in dev and errors only in prod', () {
      expect(AppLogger.levelFor(Flavor.dev), LogLevel.verbose);
      expect(AppLogger.levelFor(Flavor.prod), LogLevel.error);
    });
  });

  group('AppLogger.createTalker', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('keeps debug entries in dev', () {
      final talker = AppLogger.createTalker(Flavor.dev)..debug('detail');

      expect(talker.history.map((entry) => entry.message), ['detail']);
    });

    test('keeps only errors in prod', () {
      final talker = AppLogger.createTalker(Flavor.prod)
        ..debug('detail')
        ..info('event')
        ..warning('odd')
        ..error('failed');

      expect(talker.history.map((entry) => entry.message), ['failed']);
    });

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      test('writes to the console on ${platform.name}', () {
        debugDefaultTargetPlatformOverride = platform;
        final printed = <String?>[];
        final originalDebugPrint = debugPrint;
        debugPrint = (message, {wrapWidth}) => printed.add(message);
        addTearDown(() => debugPrint = originalDebugPrint);

        AppLogger.createTalker(Flavor.dev).info('hello');

        // Apple platforms log through dart:developer, which tests can't
        // capture; everything else goes through debugPrint.
        expect(
          printed.any((line) => line?.contains('hello') ?? false),
          platform == TargetPlatform.android,
        );
      });
    }
  });
}

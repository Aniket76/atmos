import 'package:flutter_test/flutter_test.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/monitoring/log_only_crash_reporter.dart';

void main() {
  late Talker talker;
  late LogOnlyCrashReporter reporter;

  List<String?> messages() =>
      talker.history.map((entry) => entry.message).toList();

  setUp(() {
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    reporter = LogOnlyCrashReporter(AppLogger(talker));
  });

  group('LogOnlyCrashReporter', () {
    test('notes a non-fatal report at debug level', () async {
      await reporter.recordError(StateError('boom'), StackTrace.current);

      final entry = talker.history.single;
      expect(entry.logLevel, LogLevel.debug);
      expect(
        entry.message,
        'Crash report not sent (non-fatal): Bad state: boom',
      );
    });

    test('marks a fatal report as fatal', () async {
      await reporter.recordError(StateError('boom'), null, fatal: true);

      expect(messages(), ['Crash report not sent (fatal): Bad state: boom']);
    });

    test('notes breadcrumbs', () async {
      await reporter.log('Opened Home');

      expect(messages(), ['Crash breadcrumb: Opened Home']);
    });

    test('notes nothing while collection is off, and again once it is back '
        'on', () async {
      await reporter.setCollectionEnabled(enabled: false);
      await reporter.recordError(StateError('hidden'), null);
      await reporter.log('hidden');

      expect(talker.history, isEmpty);

      await reporter.setCollectionEnabled(enabled: true);
      await reporter.log('visible');

      expect(messages(), ['Crash breadcrumb: visible']);
    });
  });
}

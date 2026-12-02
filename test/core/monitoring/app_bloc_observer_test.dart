import 'package:bloc/bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/core/monitoring/app_bloc_observer.dart';
import 'package:weather_app/core/monitoring/crash_reporter.dart';

class _MockCrashReporter extends Mock implements CrashReporter;

class _CounterCubit extends Cubit<int> {
  new() : super(0);

  void increment() => emit(state + 1);

  void fail(Object error, StackTrace stackTrace) => addError(error, stackTrace);
}

void main() {
  late Talker talker;
  late CrashReporter crashReporter;
  late BlocObserver previousObserver;

  setUp(() {
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    crashReporter = _MockCrashReporter();
    when(
      () => crashReporter.recordError(any(), any(), fatal: any(named: 'fatal')),
    ).thenAnswer((_) async {});
    previousObserver = Bloc.observer;
    Bloc.observer = AppBlocObserver(talker, crashReporter);
  });

  tearDown(() => Bloc.observer = previousObserver);

  group('AppBlocObserver', () {
    test('logs a Bloc error and reports it as non-fatal', () async {
      final cubit = _CounterCubit();
      final error = StateError('boom');
      final stackTrace = StackTrace.current;

      cubit.fail(error, stackTrace);
      await cubit.close();

      verify(() => crashReporter.recordError(error, stackTrace)).called(1);
      final logged = talker.history.where((e) => e.logLevel == LogLevel.error);
      expect(logged.single.exception, same(error));
    });

    test('does not report ordinary state changes', () async {
      final cubit = _CounterCubit()..increment();
      await cubit.close();

      verifyNever(
        () =>
            crashReporter.recordError(any(), any(), fatal: any(named: 'fatal')),
      );
    });
  });
}

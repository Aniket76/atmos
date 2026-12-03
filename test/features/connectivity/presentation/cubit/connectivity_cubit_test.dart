import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/features/connectivity/domain/entities/connectivity_status.dart';
import 'package:weather_app/features/connectivity/domain/usecases/watch_connectivity_use_case.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_cubit.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_state.dart';

class _MockWatchConnectivity extends Mock implements WatchConnectivity;

void main() {
  late _MockWatchConnectivity watch;
  late StreamController<ConnectivityStatus> statuses;

  setUp(() {
    watch = _MockWatchConnectivity();
    statuses = StreamController<ConnectivityStatus>();
    when(() => watch()).thenAnswer((_) => statuses.stream);
  });

  // Not awaited: close() of a never-listened controller never completes.
  tearDown(() => unawaited(statuses.close()));

  ConnectivityCubit build() => ConnectivityCubit(watch);

  test('starts as unknown', () {
    expect(build().state, const ConnectivityState.unknown());
  });

  blocTest<ConnectivityCubit, ConnectivityState>(
    'emits nothing before start',
    build: build,
    expect: () => <ConnectivityState>[],
  );

  blocTest<ConnectivityCubit, ConnectivityState>(
    'emits [online] when the first status is online',
    build: build,
    act: (cubit) {
      cubit.start();
      statuses.add(ConnectivityStatus.online);
    },
    expect: () => [const ConnectivityState.online()],
  );

  blocTest<ConnectivityCubit, ConnectivityState>(
    'emits [offline] when the first status is offline',
    build: build,
    act: (cubit) {
      cubit.start();
      statuses.add(ConnectivityStatus.offline);
    },
    expect: () => [const ConnectivityState.offline()],
  );

  blocTest<ConnectivityCubit, ConnectivityState>(
    'emits [online, offline, online] as the network drops and returns',
    build: build,
    act: (cubit) async {
      cubit.start();
      statuses.add(ConnectivityStatus.online);
      await pumpEventQueue();
      statuses.add(ConnectivityStatus.offline);
      await pumpEventQueue();
      statuses.add(ConnectivityStatus.online);
    },
    expect: () => [
      const ConnectivityState.online(),
      const ConnectivityState.offline(),
      const ConnectivityState.online(),
    ],
  );

  blocTest<ConnectivityCubit, ConnectivityState>(
    'emits nothing more for a repeated status',
    build: build,
    act: (cubit) async {
      cubit.start();
      statuses.add(ConnectivityStatus.online);
      await pumpEventQueue();
      statuses.add(ConnectivityStatus.online);
    },
    expect: () => [const ConnectivityState.online()],
  );

  blocTest<ConnectivityCubit, ConnectivityState>(
    'emits [online, unknown] and reports the error when the status stream '
    'fails',
    build: build,
    act: (cubit) async {
      cubit.start();
      statuses.add(ConnectivityStatus.online);
      await pumpEventQueue();
      statuses.addError(StateError('x'));
    },
    expect: () => [
      const ConnectivityState.online(),
      const ConnectivityState.unknown(),
    ],
    errors: () => [isA<StateError>()],
  );

  blocTest<ConnectivityCubit, ConnectivityState>(
    'emits [unknown, offline] when an error is followed by offline',
    build: build,
    act: (cubit) async {
      cubit.start();
      statuses.addError(StateError('x'));
      await pumpEventQueue();
      statuses.add(ConnectivityStatus.offline);
    },
    expect: () => [
      const ConnectivityState.unknown(),
      const ConnectivityState.offline(),
    ],
    errors: () => [isA<StateError>()],
  );

  test('subscribes once when start is called twice', () async {
    final cubit = build()
      ..start()
      ..start();
    verify(() => watch()).called(1);
    await cubit.close();
  });

  test('cancels the subscription on close', () async {
    final cubit = build()..start();
    expect(statuses.hasListener, isTrue);
    await cubit.close();
    expect(statuses.hasListener, isFalse);
  });
}

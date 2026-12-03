import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/network/network_info.dart';
import 'package:weather_app/features/connectivity/domain/entities/connectivity_status.dart';
import 'package:weather_app/features/connectivity/domain/usecases/watch_connectivity_use_case.dart';

class _FakeNetworkInfo implements NetworkInfo {
  final changes = StreamController<bool>.broadcast();
  final check = Completer<bool>();
  final order = <String>[];

  @override
  Future<bool> get isConnected {
    order.add('check');
    return check.future;
  }

  @override
  Stream<bool> get onStatusChange {
    order.add('changes');
    return changes.stream;
  }
}

void main() {
  late _FakeNetworkInfo network;
  late WatchConnectivity watch;
  late List<ConnectivityStatus> events;
  late List<Object> errors;
  late StreamSubscription<ConnectivityStatus> sub;

  setUp(() {
    network = _FakeNetworkInfo();
    watch = WatchConnectivity(network);
    events = [];
    errors = [];
    sub = watch().listen(events.add, onError: errors.add);
  });

  tearDown(() async {
    await sub.cancel();
    await network.changes.close();
  });

  test('emits online first when the device is connected', () async {
    network.check.complete(true);
    await pumpEventQueue();
    expect(events, [ConnectivityStatus.online]);
  });

  test('emits offline first when it is not', () async {
    network.check.complete(false);
    await pumpEventQueue();
    expect(events, [ConnectivityStatus.offline]);
  });

  test('emits each change after the initial status', () async {
    network.check.complete(true);
    await pumpEventQueue();
    network.changes
      ..add(false)
      ..add(true);
    await pumpEventQueue();
    expect(events, [
      ConnectivityStatus.online,
      ConnectivityStatus.offline,
      ConnectivityStatus.online,
    ]);
  });

  test('drops a change equal to the initial status', () async {
    network.check.complete(true);
    await pumpEventQueue();
    network.changes.add(true);
    await pumpEventQueue();
    expect(events, [ConnectivityStatus.online]);
  });

  test('drops repeated changes', () async {
    network.check.complete(true);
    await pumpEventQueue();
    network.changes
      ..add(false)
      ..add(false);
    await pumpEventQueue();
    expect(events, [ConnectivityStatus.online, ConnectivityStatus.offline]);
  });

  test('keeps a change that arrives before the check and discards the stale '
      'check', () async {
    network.changes.add(false);
    await pumpEventQueue();
    network.check.complete(true);
    await pumpEventQueue();
    expect(events, [ConnectivityStatus.offline]);
  });

  test('forwards an error from isConnected', () async {
    network.check.completeError(StateError('x'));
    await pumpEventQueue();
    expect(errors.single, isA<StateError>());
    expect(events, isEmpty);
  });

  test('ignores a late check error once a change has arrived', () async {
    network.changes.add(true);
    await pumpEventQueue();
    network.check.completeError(StateError('late'));
    await pumpEventQueue();
    expect(errors, isEmpty);
    expect(events, [ConnectivityStatus.online]);
  });

  test(
    'forwards an error from the change stream and keeps listening',
    () async {
      network.changes.addError(StateError('boom'));
      await pumpEventQueue();
      network.changes.add(true);
      await pumpEventQueue();
      expect(errors.single, isA<StateError>());
      expect(events, [ConnectivityStatus.online]);
    },
  );

  test('closes when the change stream closes', () async {
    var done = false;
    final other = watch().listen((_) {}, onDone: () => done = true);
    await pumpEventQueue();
    await network.changes.close();
    await pumpEventQueue();
    expect(done, isTrue);
    await other.cancel();
  });

  test('cancelling the stream cancels the change subscription', () async {
    await pumpEventQueue();
    expect(network.changes.hasListener, isTrue);
    await sub.cancel();
    expect(network.changes.hasListener, isFalse);
  });

  test('subscribes to changes before it checks', () async {
    await pumpEventQueue();
    expect(network.order.take(2), ['changes', 'check']);
  });
}

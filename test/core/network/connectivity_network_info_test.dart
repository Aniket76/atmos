import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/network/connectivity_network_info.dart';

class _MockConnectivity extends Mock implements Connectivity;

void main() {
  late _MockConnectivity connectivity;
  late ConnectivityNetworkInfo networkInfo;

  setUp(() {
    connectivity = _MockConnectivity();
    networkInfo = ConnectivityNetworkInfo(connectivity);
  });

  group('isConnected', () {
    final cases = <List<ConnectivityResult>, bool>{
      [ConnectivityResult.wifi]: true,
      [ConnectivityResult.mobile]: true,
      [ConnectivityResult.ethernet]: true,
      [ConnectivityResult.vpn]: true,
      [ConnectivityResult.bluetooth]: true,
      [ConnectivityResult.other]: true,
      [ConnectivityResult.wifi, ConnectivityResult.vpn]: true,
      [ConnectivityResult.none]: false,
      []: false,
    };

    for (final MapEntry(key: results, value: expected) in cases.entries) {
      test('is $expected for $results', () async {
        when(() => connectivity.checkConnectivity())
            .thenAnswer((_) async => results);

        expect(await networkInfo.isConnected, expected);
      });
    }
  });

  group('onStatusChange', () {
    test('maps each change to connected or not, skipping repeats', () async {
      final changes = StreamController<List<ConnectivityResult>>();
      when(() => connectivity.onConnectivityChanged)
          .thenAnswer((_) => changes.stream);

      final emitted = networkInfo.onStatusChange.toList();
      changes
        ..add([ConnectivityResult.wifi])
        ..add([ConnectivityResult.wifi, ConnectivityResult.vpn])
        ..add([ConnectivityResult.none])
        ..add([])
        ..add([ConnectivityResult.mobile]);
      await changes.close();

      expect(await emitted, [true, false, true]);
    });
  });
}

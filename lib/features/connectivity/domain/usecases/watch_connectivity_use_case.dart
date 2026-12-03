import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:weather_app/core/network/network_info.dart';
import 'package:weather_app/features/connectivity/domain/entities/connectivity_status.dart';

/// Watches whether the device has a network, for the offline banner (F9).
///
/// Wraps core's [NetworkInfo] directly, with no repository: it has no data to
/// map (like `LocationRepositoryImpl` over `LocationService`).
@injectable
class WatchConnectivity {
  /// Creates the use case.
  const new(this._networkInfo);

  final NetworkInfo _networkInfo;

  /// Emits the current status first, then every change, never the same value
  /// twice in a row.
  Stream<ConnectivityStatus> call() {
    StreamSubscription<bool>? changes;
    var changed = false;
    late final StreamController<ConnectivityStatus> controller;
    controller = StreamController<ConnectivityStatus>(
      onListen: () {
        // Subscribe before checking, so a change during the check isn't
        // lost; once a change has arrived, the check's answer is stale.
        changes = _networkInfo.onStatusChange.listen(
          (connected) {
            changed = true;
            controller.add(_statusOf(connected));
          },
          onError: controller.addError,
          onDone: controller.close,
        );
        unawaited(
          _networkInfo.isConnected.then(
            (connected) {
              if (!changed) controller.add(_statusOf(connected));
            },
            onError: (Object error, StackTrace stackTrace) {
              if (!changed) controller.addError(error, stackTrace);
            },
          ),
        );
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream.distinct();
  }

  static ConnectivityStatus _statusOf(bool connected) =>
      connected ? ConnectivityStatus.online : ConnectivityStatus.offline;
}

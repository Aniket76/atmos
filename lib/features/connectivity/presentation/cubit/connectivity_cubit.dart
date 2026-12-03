import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/features/connectivity/domain/entities/connectivity_status.dart';
import 'package:weather_app/features/connectivity/domain/usecases/watch_connectivity_use_case.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_state.dart';

/// App-wide connectivity for the offline banner (F9, §10).
///
/// `App` creates it once and starts it. It only shows status: no Bloc listens
/// to it, and it never triggers a fetch.
@injectable
class ConnectivityCubit extends Cubit<ConnectivityState> {
  /// Creates the cubit on [_watchConnectivity]; it starts as unknown.
  new(this._watchConnectivity) : super(const ConnectivityState.unknown());

  final WatchConnectivity _watchConnectivity;
  StreamSubscription<ConnectivityStatus>? _subscription;

  /// Starts following the device. A second call does nothing.
  void start() {
    if (_subscription != null) return;
    _subscription = _watchConnectivity().listen(
      (status) => emit(switch (status) {
        ConnectivityStatus.online => const ConnectivityState.online(),
        ConnectivityStatus.offline => const ConnectivityState.offline(),
      }),
      // Reported through AppBlocObserver (logged, non-fatal). The
      // subscription stays, so a later status still arrives. Bloc emits the
      // first state even when it equals the initial one, so "error, then
      // offline" yields [unknown, offline].
      onError: (Object error, StackTrace stackTrace) {
        addError(error, stackTrace);
        emit(const ConnectivityState.unknown());
      },
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}

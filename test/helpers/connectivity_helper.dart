import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_cubit.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_state.dart';

/// A ConnectivityCubit stand-in for widget tests.
class MockConnectivityCubit extends MockCubit<ConnectivityState>
    implements ConnectivityCubit;

/// A mock that starts at [initial] and then emits [changes]. `start` is
/// stubbed.
MockConnectivityCubit connectivityCubitWith(
  ConnectivityState initial, {
  Stream<ConnectivityState>? changes,
}) {
  final cubit = MockConnectivityCubit();
  whenListen(
    cubit,
    changes ?? const Stream<ConnectivityState>.empty(),
    initialState: initial,
  );
  when(cubit.start).thenReturn(null);
  return cubit;
}

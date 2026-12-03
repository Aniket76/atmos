import 'package:freezed_annotation/freezed_annotation.dart';

part 'connectivity_state.freezed.dart';

/// What the app knows about the device's network (F9 offline banner).
@freezed
sealed class ConnectivityState with _$ConnectivityState {
  /// Before the first status, or after the status stream failed. The banner
  /// stays hidden, so an online start never flashes it.
  const factory unknown() = ConnectivityUnknown;

  /// The device has a network interface.
  const factory online() = ConnectivityOnline;

  /// The device has no network interface.
  const factory offline() = ConnectivityOffline;
}

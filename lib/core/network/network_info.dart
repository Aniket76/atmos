/// Whether the device has a network connection.
///
/// This reports the network interface, not internet access: a captive Wi-Fi
/// portal counts as connected. Requests still fail with `NetworkException`
/// when the internet can't be reached, so treat this as a hint for the UI
/// (the offline banner, skipping a refresh), never as a guarantee.
abstract interface class NetworkInfo {
  /// Whether any network (Wi-Fi, mobile, ethernet, VPN…) is connected now.
  Future<bool> get isConnected;

  /// Emits whenever [isConnected] would change, never the same value twice in
  /// a row.
  Stream<bool> get onStatusChange;
}

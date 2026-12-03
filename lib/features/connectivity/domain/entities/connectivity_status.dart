/// Whether the device has a network interface (F9 offline banner).
///
/// This is a hint for the UI, not proof that the internet is reachable.
enum ConnectivityStatus {
  /// At least one network (Wi-Fi, mobile, ethernet, VPN…) is connected.
  online,

  /// No network is connected.
  offline,
}

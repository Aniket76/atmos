/// The app's location permission, as far as the app needs to know.
enum LocationPermissionStatus {
  /// Location can be read (while in use, or always).
  granted,

  /// Not granted yet, or declined; asking again shows the system prompt.
  denied,

  /// Declined for good: only system settings can change it.
  deniedForever,
}

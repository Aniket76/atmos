/// What the user asked for from an `AppErrorView` button.
///
/// The view picks the button labels from the failure (DESIGN.md §8.3); the
/// screen that shows it decides what each action does, usually with an
/// exhaustive `switch`.
enum ErrorAction {
  /// Try the failed request again.
  retry,

  /// Open city search.
  search,

  /// Ask for location permission again.
  requestLocationPermission,

  /// Open the system location settings to turn location services on.
  enableLocationService,

  /// Open this app's page in the system settings.
  openAppSettings,
}

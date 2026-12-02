/// Why the Search screen was opened, which decides what picking a city does.
enum SearchPurpose {
  /// Save the city as a recent search and open its weather (F6).
  browse,

  /// Pop with the picked `City`. The caller saves it as the home city, so
  /// Search never needs to know about onboarding or settings.
  pickHomeCity,
}

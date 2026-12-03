/// Where a failure is shown, which picks wording that fits the screen
/// (DESIGN.md §8.3).
enum FailureContext {
  /// Weather screens (the default).
  weather,

  /// City search: talks about searching, not the forecast.
  search,
}

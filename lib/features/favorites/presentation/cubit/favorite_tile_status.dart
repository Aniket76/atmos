/// What a favourite tile shows besides the city name.
enum FavoriteTileStatus {
  /// Fresh weather: "Country · condition".
  fresh,

  /// Cached weather older than ten minutes: "Saved 25 min ago".
  stale,

  /// The last refresh failed but old weather is shown: "Couldn't refresh ·
  /// saved 3 h ago".
  refreshFailed,

  /// No weather yet and a fetch is running.
  loading,

  /// No weather and nothing is running: "Couldn't load weather".
  unavailable,
}

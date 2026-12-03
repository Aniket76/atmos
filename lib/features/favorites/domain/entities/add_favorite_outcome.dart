/// What `AddFavorite` did, so the limit is a business outcome and not a
/// `Failure`.
enum AddFavoriteOutcome {
  /// The city is saved. Also returned when it was already saved.
  added,

  /// Nothing was written because the maximum number of cities is saved (D6).
  limitReached,
}

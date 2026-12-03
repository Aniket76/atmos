import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/core/error/failures.dart';

part 'favorite_toggle_state.freezed.dart';

/// One-shot feedback the page shows as a snackbar.
@freezed
sealed class FavoriteToggleNotice with _$FavoriteToggleNotice {
  /// The maximum number of favourites is saved, so nothing was added (D6).
  const factory limitReached() = FavoriteLimitReachedNotice;

  /// Saving or removing failed with [failure].
  const factory failed(Failure failure) = FavoriteFailedNotice;
}

/// State of the City weather star.
@freezed
sealed class FavoriteToggleState with _$FavoriteToggleState {
  /// Before both database streams have emitted. The star is disabled.
  const factory loading() = FavoriteToggleLoading;

  /// The star can show and be tapped.
  const factory ready({
    /// Whether the city is saved. Follows the database, never a tap.
    required bool isFavorite,

    /// Whether the maximum number of favourites is saved.
    required bool isAtLimit,

    /// Whether an add or remove is running. Taps are ignored meanwhile.
    @Default(false) bool isUpdating,

    /// Feedback to show once, or null.
    FavoriteToggleNotice? notice,
  }) = FavoriteToggleReady;
}

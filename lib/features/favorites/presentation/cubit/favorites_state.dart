import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/features/favorites/domain/entities/favorite_city.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorite_item.dart';

part 'favorites_state.freezed.dart';

/// One-shot feedback the page shows as a snackbar.
@freezed
sealed class FavoritesNotice with _$FavoritesNotice {
  /// [favorite] was removed: "Mumbai removed" with Undo.
  const factory removed(FavoriteCity favorite) = FavoriteRemovedNotice;

  /// Every refresh failed because there is no connection.
  const factory offline() = FavoritesOfflineNotice;

  /// The maximum number of favourites is saved, so Undo restored nothing (D6).
  const factory limitReached() = FavoritesLimitReachedNotice;

  /// A write failed with [failure].
  const factory failed(Failure failure) = FavoritesFailedNotice;
}

/// State of the Favourites tab.
@freezed
sealed class FavoritesState with _$FavoritesState {
  /// Before the database has emitted the first list.
  const factory loading() = FavoritesLoading;

  /// The list can show; [items] may be empty.
  const factory loaded({
    /// The saved cities in the user's order.
    required List<FavoriteItem> items,

    /// The time the list was built, so tiles judge age the same way.
    required DateTime now,

    /// Whether a pull to refresh is running.
    @Default(false) bool isRefreshing,

    /// Feedback to show once, or null.
    FavoritesNotice? notice,
  }) = FavoritesLoaded;
}

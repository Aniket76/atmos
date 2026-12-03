# Spec F7-favorites: Favorites (tab)

> Source: project-overview.md §1, §4 F7 (+ F4, F6, F9 where they touch it), §5, §6 (flows 3, 6), §7 (D1, D2, D3, D6, D7), §8, §9, §10, §11, §13, §14, §15 (Phase 7) · DESIGN.md §3.1, §3.2, §3.5–§3.7, §3.9, §3.10, §5.1 (`AppLoader`, `EmptyStateView`, `AppIconButton`, `AppSnackBar`), §5.4, §6.3, §6.8, §6.11, §7, §8.1–§8.4, §9 · CLAUDE.md "Architecture rules", "State management", "Routing", "Product decisions", "UI rules", "Accessibility & localization", "Testing" · Specs F4-city-weather.md, F6-search.md (and their plans) · Canvas artboards `Favorites`, `FavoritesInteract`, `FavoritesEmpty`, `FavoritesFull`, `FavoritesOffline`, `FavoritesTablet` (read from the "Weather App — UI" canvas files; `FavoritesDark` and `FavoritesInteractDark` not opened) · Status: draft · Written: 2026-12-03

## 1. Goal

The Favourites tab lists the cities the user saved, in an order they choose. Each tile shows the city, "Country · condition", the condition icon in a tinted well, and the current temperature, all from the **cached** weather (D1). Pull to refresh fetches fresh weather for every favourite. A swipe from the end removes a city and shows "Mumbai removed" with **Undo**. Dragging the handle reorders the list, and the order is saved. The header shows "5 of 10" and turns `warning` at the cap (D6). Tapping a tile opens City weather (F4). With no favourites, an empty state offers "Search a city". In the template, F7 demonstrates two §1 patterns: **"Local database with migrations"** (the `favorites.sortOrder` column arrives in a real Drift **v1 → v2 migration** with a backfill and a migration test) and **"Reactive streams from the database"** (the list follows `WatchFavorites`, so a star tapped on City weather shows up here live).

## 2. Scope

**In:**
- **Drift v2:** `sortOrder` on `favorites`, `schemaVersion` 2, a `stepByStep` `from1To2` step that adds the column and backfills existing rows, the v2 schema snapshot, regenerated test helpers, and an upgrade test (§7).
- **Favourites domain:** `FavoriteCity` entity (overview §8), `FavoritesRepository` extended (`watchAll`, `reorder`, `restore`), and use cases `WatchFavorites`, `ReorderFavorites`, `RefreshFavoritesWeather` (§9), plus **`RestoreFavorite`** for Undo (new vs §9; Open question 1).
- **Favourites data:** `FavoritesLocalDataSource` gains `watchAll`, `reorder`, `restore` and appends new rows at the end of the order; `favorite_mapper.dart` (`FavoriteRow` → `FavoriteCity`); `FavoritesRepositoryImpl` extended.
- **Favourites presentation:** `FavoritesCubit` (§10) + `FavoritesState`; `FavoritesPage` replaces the placeholder at the existing `/favorites` tab; widgets `FavoriteCityTile`, `FavoritesHeader`, the swipe background and the skeleton.
- **Core:** `DateFormatter.age` (the "25 min ago" phrase) for the tile status lines (Open question 9).
- New ARB keys (en + hi) in §10, the `FavoriteCityTile` golden (DESIGN.md §9), and all tests in §14. The placeholder `favorites_page_test.dart` is rewritten.

**Out (deferred / not built):**
- The app-wide `OfflineBanner` strip shown on `FavoritesOffline` and `ConnectivityCubit`: **Phase 8**. F7 shows offline only after a refresh fails with `NetworkFailure` (snackbar + per-tile "Saved … ago").
- Tablet polish beyond the centred 640 column, Lottie in the empty state: **Phase 8**.
- Integration test (§14's flow "add favourite") and CI: **Phase 9**.
- Settings "Clear cache" (it would empty every tile's weather): **F8**.
- Renaming a favourite, a favourites widget, background refresh, a "home" badge on a favourite. Not asked for.
- Full country names (F6 Open question 1 answer: ISO code).
- Changes to City weather's star (F4). It keeps working through the same use cases; only `add`'s ordering changes underneath.

## 3. Dependencies

Already built and assumed (verified in `lib/` and `test/` on 2026-12-03):
- **Phase 2:** tokens (`AppSpacing`, `AppRadius.borderMd` / `borderSm`, `AppBreakpoints.windowSizeOf` / `pagePadding` / `maxContentWidth`), `context.colors` (`warning`, `inkFaint`), `context.conditions.of(key)`, `context.shadows.float`, `AppDurations` (`fast`, `base`, `resolve`, `snackBarWithAction`), `cardTheme`, `snackBarTheme`, `appBarTheme`. Core widgets `AppLoader`, `EmptyStateView(icon:, title:, body:, primaryAction:)`, `AppIconButton`, `showAppSnackBar(context, message, actionLabel:, onAction:)` (replaces, never queues), `FailureCopy.of(failure, l10n)`. `Result` / `Failure` / `guardResult` / `CacheException`, `AppLogger`, `Clock`, `UnitFormatter`, `WeatherIconMapper.iconFor(code:, isDay:)`, `ConditionTintMapper.keyFor(code:, isDay:)`, `ConditionLabel.of(code, l10n)`, `DateFormatter.updated`, `PlaceLabel` (F6). Test helpers `pumpApp`, `GoldenFrame` / `GoldenDevice`, `FakeClock`, `weather_fixtures.dart`.
- **Phase 3:** `AppDatabase` v1 (`favorites`: `id`, `name`, `state?`, `country`, `lat`, `lon`, `addedAt`, unique `{lat, lon}`; dates as ISO text), `drift_schemas/app_database/drift_schema_v1.json`, `test/core/storage/database/app_database/generated/schema.dart` + `schema_v1.dart`, `migration_test.dart` (snapshot checks only). `build.yaml` already configures `make-migrations` (`databases`, `schema_dir`, `test_dir`). `AppDatabase.migration` has only `onCreate`, with a comment reserving `onUpgrade: stepByStep(from1To2: …)` for this phase.
- **F1 / shell:** `MainShellPage` (`AutoTabsRouter` with `HomeRoute`, `FavoritesRoute`, `SettingsRoute`), `AdaptiveScaffold` (bottom bar < 600, rail ≥ 600), route `favorites` under `/`. `FavoritesPage` is a placeholder `Scaffold`.
- **F3 / F4:** `GetCachedWeather(Coordinates)` → `Result<WeatherBundle?>` (with `isStale`), `FetchWeather(City)` → `Result<WeatherBundle>` (caches under the D7 key). `CityWeatherRoute({lat, lon, city})` at `/city/:lat/:lon`. Favourites slice: `FavoritesRepository` (`watchIsFavorite`, `watchCount`, `count`, `add`, `remove`), `FavoritesRepositoryImpl` (stream errors logged and swallowed), `FavoritesLocalDataSource` (`_guard` → `CacheException`, `insertOrIgnore`), `AddFavoriteOutcome`, `AddFavorite` (`maxFavorites = 10`), `RemoveFavorite`, `WatchIsFavorite`, `WatchFavoritesCount`, `FavoriteToggleCubit`. `AppSettingsCubit` (`state.units`).
- **F6:** `SearchRoute()` (browse) pushes City weather on a pick. `PlaceLabel`. The F6 decision to show ISO country codes.

Missing from the codebase, and needed by F7:
- Everything under **In** in §2.
- No ARB keys for the empty state, the swipe label, the tile subtitle and status lines, the reorder handle, or the tile and counter semantics (§10). `favoritesCount`, `cityRemoved`, `undo`, `favoritesLimitReached`, `searchCity`, `searchHint`, `noConnectionShowingSaved` already exist.
- The artboard PNGs (`.claude/docs/design/screens/*.png`) are not in the repo. This spec was checked against the canvas files listed in the header. Differences from DESIGN.md are in §16.

## 4. User stories and acceptance criteria

**US-1: See my saved cities.**
- AC-1.1 Given favourites exist, when the Favourites tab opens, then one `FavoriteCityTile` per favourite shows, ordered by `sortOrder` ascending (ties: `addedAt`, then `id`).
- AC-1.2 Each tile shows: drag handle (`drag_indicator_rounded`, 24, `ink-faint`), city name (`title`), subtitle "IN · Rain" (`body`, `ink-muted`; ISO code · `ConditionLabel`), a 44 × 44 `radius-sm` well filled with the condition tint `container` holding the 32 weather icon, and the temperature (Anek 500, 28, tabular, `UnitFormatter.temperature`, "26°").
- AC-1.3 The weather comes from the cache (`GetCachedWeather`) only; opening the tab never blocks on the network.
- AC-1.4 Units come from `AppSettingsCubit`; switching °C/°F re-renders the temperatures with no fetch (D2). Switching language re-renders labels with no fetch (D3). City names are shown as saved.
- AC-1.5 A favourite added or removed elsewhere (City weather star) appears or disappears in the list without a reload, because the list follows `WatchFavorites`.

**US-2: Header and limit (D6).**
- AC-2.1 Above the list: "Favourites" (`headline`) and a counter "5 of 10" (`caption` w600, `ink-muted`) from `favoritesCount(count, AddFavorite.maxFavorites)`.
- AC-2.2 Given 10 favourites, then the counter turns `warning` with a 14 `info_outline_rounded` icon before it (artboard `FavoritesFull`). Under 10 it is `ink-muted` with no icon.
- AC-2.3 Screen readers hear "5 of 10 cities saved" (new key), not "5 of 10".

**US-3: Open a city.**
- AC-3.1 Tapping a tile pushes `CityWeatherRoute(lat: city.lat, lon: city.lon, city: city)` with the favourite's `City`. Back returns to the Favourites tab with its scroll position.
- AC-3.2 When that push completes (the user comes back), the cubit re-reads the cached weather (`cacheReloaded()`), so a fresher fetch made by City weather shows on the tile (Open question 6).

**US-4: Pull to refresh.**
- AC-4.1 Pulling down runs `RefreshFavoritesWeather` for every favourite in the current order. The indicator stays until every fetch has finished. A second pull while one runs is ignored.
- AC-4.2 Each successful fetch replaces that tile's weather. The cache row is written by `FetchWeather` (D7 key).
- AC-4.3 Given every fetch fails with `NetworkFailure`, then the tiles keep their cached weather, a snackbar "No connection. Showing saved weather" shows once, and stale tiles show "Saved 25 min ago" (`warning`, clock icon 14; artboard `FavoritesOffline`).
- AC-4.4 Given a fetch fails with any other failure, then that tile keeps its weather and shows "Couldn't refresh · saved 3 h ago" (`warning`, clock icon; artboard `FavoritesFull`, "Reykjavík"). No snackbar for per-tile failures (Open question 4).
- AC-4.5 Given some fetches fail with `NetworkFailure` and others succeed, the failed tiles show their status line; no snackbar (connectivity flickered).

**US-5: Automatic fill on open (D1).**
- AC-5.1 Given the tab opens and a favourite has **no** cached weather or **stale** cached weather (> 10 min), then `RefreshFavoritesWeather` runs for those favourites only, once per cubit lifetime, after the cache read (Open question 3).
- AC-5.2 While a favourite with no cached weather is being fetched, its tile shows the loading tile: name, a bone for the subtitle, an empty `surface-2` well and a bone for the temperature; screen readers hear "Sydney, loading weather" (artboard `FavoritesFull`).
- AC-5.3 Given that fetch fails, the tile shows the name, "Couldn't load weather" (`ink-muted`), an empty `surface-2` well and no temperature (Open question 5). It is still tappable (City weather shows its own error or skeleton).

**US-6: Swipe to remove with Undo.**
- AC-6.1 Swiping a tile from end to start (`Dismissible`, `DismissDirection.endToStart`) reveals a `danger` background with `radius-md`, `delete_rounded` and "Remove" (`on-danger`, `label`) at the end edge (artboard `FavoritesInteract`).
- AC-6.2 On dismiss, the tile leaves the list at once (the state drops it before the database write, so `Dismissible` never stays in the tree), `RemoveFavorite(city)` runs, and the snackbar "Mumbai removed" with action "Undo" shows for 6 s (`AppDurations.snackBarWithAction`).
- AC-6.3 Tapping "Undo" runs `RestoreFavorite(favorite)`: the city returns at its old position with its old `addedAt`, and its cached weather shows again.
- AC-6.4 Given the remove fails (`CacheFailure`), then the tile comes back and a snackbar shows "Something went wrong" (`FailureCopy` title). No Undo.
- AC-6.5 Given the restore fails, a snackbar shows the `FailureCopy` title. Given the cap was reached meanwhile (another city added from City weather), the restore writes nothing and shows "You can save up to 10 cities".
- AC-6.6 A second removal replaces the first snackbar; only the latest removal can be undone.
- AC-6.7 Screen reader users get a "Remove" custom semantics action on each tile that does the same as the swipe (with the same snackbar and Undo).

**US-7: Drag to reorder.**
- AC-7.1 Dragging a tile by its handle (`ReorderableDragStartListener`, starts immediately) moves it. The dragged tile is lifted with `shadow-float`, scale 1.02 and a `border-strong` outline (`proxyDecorator`; artboard `FavoritesInteract`, "London").
- AC-7.2 On drop, the list shows the new order at once, and `ReorderFavorites` saves it: every row gets `sortOrder` 0…n-1 in list order, in one transaction.
- AC-7.3 The new order survives an app restart and is used by nothing else (Home, Search are unaffected).
- AC-7.4 Given the save fails, the list returns to the database order (the next stream value) and a snackbar shows the `FailureCopy` title.
- AC-7.5 Screen readers get the framework's move actions ("Move up", "Move down", "Move to the start", "Move to the end", from `MaterialLocalizations`) and the handle reads "Reorder Mumbai".
- AC-7.6 A drop at the same index writes nothing.

**US-8: Empty state.**
- AC-8.1 Given no favourites, then the header shows "0 of 10" and `EmptyStateView` shows: `star_rounded` icon, "No favourite cities yet", "Save cities to check their weather at a glance.", primary "Search a city" (artboard `FavoritesEmpty`).
- AC-8.2 "Search a city" pushes `SearchRoute()` (browse). A pick there opens City weather, where the star adds the city; coming back, the list shows it (AC-1.5).

**US-9: Migration (v1 → v2).**
- AC-9.1 Given a v1 database with favourites saved by F4, when the app starts on v2, then every row keeps its data and gets a distinct `sortOrder` 0…n-1 in `addedAt` order (ties by `id`), so the list order equals the old save order.
- AC-9.2 A fresh install creates the v2 schema directly (`onCreate`), and the schema matches `drift_schema_v2.json`.
- AC-9.3 `cached_weather` and `recent_searches` are untouched by the step.

**US-10: Layout and text scale.**
- AC-10.1 Compact (< 600): full width, page padding 16, tiles 8 apart. Medium and expanded (≥ 600): navigation rail (existing `AdaptiveScaffold`), the header and list in one column, max 640, centred (artboard `FavoritesTablet`), padding from `pagePadding`.
- AC-10.2 Nothing overflows at text scale 2.0 on 390 × 844 or 320 × 568: tiles are at least 80 high and grow; the name wraps to 2 lines, then ellipsis; from text scale 1.6 the temperature moves under the well (Open question 11).
- AC-10.3 Light and dark use tokens only.

## 5. Screens and states

### Favourites `/favorites` (tab)
Artboards: `Favorites`, `FavoritesDark` (not opened), `FavoritesInteract`, `FavoritesInteractDark` (not opened), `FavoritesEmpty`, `FavoritesFull`, `FavoritesOffline`, `FavoritesTablet` (DESIGN.md §6.11).

`FavoritesPage({Key? key})` (`@RoutePage()`, `StatelessWidget`):
- `BlocProvider(create: (_) => getIt<FavoritesCubit>()..start(), child: const _FavoritesView())`. No other `getIt` call. The tab is kept alive by `AutoTabsRouter`, so the cubit lives as long as the shell.
- `_FavoritesView`: `Scaffold` with `AppBar(actions: [AppIconButton(icon: Icons.search_rounded, tooltip: l10n.searchHint, onPressed: push SearchRoute())])` (canvas; Open question 7), and a body switched exhaustively on `FavoritesState`.
- `BlocListener<FavoritesCubit, FavoritesState>` shows the one-shot `notice` (§8).
- Private widget classes, not helper methods that return widgets.

**States:**

| `FavoritesState` | UI | Artboard |
|---|---|---|
| `loading` | Header with no counter + `AppLoader` around 3 placeholder `FavoriteCityTile`s; no pull to refresh | — |
| `loaded(items: [])` | Header "0 of 10" + `EmptyStateView` (US-8); no pull to refresh, no search action (Open question 7) | `FavoritesEmpty` |
| `loaded(items)`, all fresh | Header + reorderable list in a `RefreshIndicator` | `Favorites`, `FavoritesTablet` |
| item with `weather.isStale` and no `refreshFailure` | Tile status line "Saved 25 min ago" replaces the subtitle (`warning`) | `FavoritesOffline` |
| item with `refreshFailure` (not network) and weather | "Couldn't refresh · saved 3 h ago" (`warning`) | `FavoritesFull` (Reykjavík) |
| item with `isLoading` and no weather | Loading tile (AC-5.2) | `FavoritesFull` (Sydney) |
| item with no weather, not loading | "Couldn't load weather" tile (AC-5.3) | — (Open question 5) |
| 10 items | Counter in `warning` + icon | `FavoritesFull` |
| Offline (refresh all `NetworkFailure`) | Content + stale lines + snackbar "No connection. Showing saved weather" | `FavoritesOffline` (minus the Phase 8 strip) |
| Error | None at page level: list stream errors are logged by the repository and the last list stays (Open question 8) | — |

**Layout per breakpoint** (`LayoutBuilder` + `AppBreakpoints.windowSizeOf(width)`, never `Platform`):

| Class | Column | Padding | Navigation |
|---|---|---|---|
| Compact < 600 | full width | 16 | bottom `NavigationBar` (shell) |
| Medium 600–839 | max 640, centred | 24 | rail (shell) |
| Expanded ≥ 840 | max 640, centred | 32 | rail (shell) |

The header scrolls with the list (`ReorderableListView.header` or a `SliverReorderableList` in a `CustomScrollView`; the plan picks). The list's bottom padding keeps the last tile clear of the floating snackbar.

### `FavoritesHeader` (`favorites/presentation/widgets/favorites_header.dart`)
- `const` constructor. Inputs: `int? count` (null while loading), `int max`.
- Row, `crossAxisAlignment: end`, `spaceBetween`: title `l10n.tabFavorites` in `headlineSmall` with `Semantics(header: true)`; counter `bodySmall` w600. Counter colour `ink-muted`, or `warning` + `Icon(Icons.info_outline_rounded, size: 14)` (decorative) when `count >= max`. Counter `Semantics(label: favoritesCountSemanticLabel(count, max))` with the visible text excluded.
- Padding `AppSpacing.s2` top, `AppSpacing.s4` bottom (canvas 8 / 16), horizontal from the page.
- At large text scales the counter wraps under the title instead of overflowing (`Wrap` or a `Flexible` pair, as `SectionHeader` does).

### `FavoriteCityTile` (`favorites/presentation/widgets/favorite_city_tile.dart`)
- `const` constructor. Inputs: `City city`, `WeatherBundle? weather`, `Units units`, `DateTime now`, `FavoriteTileStatus status` (enum: `fresh`, `stale`, `refreshFailed`, `loading`, `unavailable`; computed by the cubit's state getter, not the widget), `int index` (for the drag listener), `VoidCallback onTap`, `VoidCallback onRemove` (semantics action).
- `Card`-like `Material`: `surface`, 1 dp `border`, `AppRadius.borderMd`, min height 80 (`static const double minHeight = 80`), `InkWell` with `onTap`.
- Row, gap `AppSpacing.s3`: (1) handle: `ReorderableDragStartListener(index:)` around a 48 × 48 hit area with `drag_indicator_rounded` 24 `ink-faint`, `Semantics(label: reorderCity(city.name))`; (2) `Expanded` column: name `titleMedium` (max 2 lines, ellipsis) and the subtitle or status line; (3) the well: 44 × 44 (`static const double wellSize = 44`), `AppRadius.borderSm`, colour `context.conditions.of(ConditionTintMapper.keyFor(code:, isDay:)).container`, `SvgPicture` 32 (`excludeFromSemantics`); (4) the temperature: `AppTextStyles.tempTile` (new style token if `tempLarge` 40 doesn't fit; Open question 12) Anek 500 28/32, tabular, right-aligned, at least 48 wide.
- Padding: end `AppSpacing.s4`, start `AppSpacing.s1` so the handle icon sits about 12 from the edge (canvas 8; DESIGN §5.4 says 16; Open question 12).
- Status line (`bodySmall` w600, `context.colors.warning`, `schedule_rounded` 14): `stale` → `favoriteSavedAgo(age)`; `refreshFailed` → `favoriteRefreshFailed(age)`. `age` = `DateFormatter.age(fetchedAt: weather.fetchedAt, now: now, l10n:)`.
- `loading`: the whole tile is wrapped in a local `Skeletonizer` (via `AppLoader` around the subtitle, well and temperature only; the name stays real). `unavailable`: subtitle `favoriteLoadFailed` (`ink-muted`), empty `surface-2` well, no temperature.
- Semantics: the tile is one button. Label: `favoriteTileSemanticLabel(city, country, temp, condition)` plus ", " + the status line when present; `favoriteLoadingSemanticLabel(city)` when loading; "{city}, couldn't load weather" (`city` + `favoriteLoadFailed`) when unavailable. Children excluded. `customSemanticsActions: {CustomSemanticsAction(label: l10n.remove): onRemove}`.
- No coloured edge stripes. Tint only in the well (CLAUDE.md UI rule).

### Swipe background (`_RemoveBackground`, private in the page or a widget file)
- `danger` fill, `AppRadius.borderMd`, padding `AppSpacing.s5` horizontal, aligned end: `delete_rounded` (22 on canvas; use 24, the UI icon size) + `AppSpacing.s2` + `l10n.remove` (`labelLarge`, `on-danger`).
- `Dismissible(key: ValueKey('${city.lat},${city.lon}'), direction: endToStart, movementDuration / resizeDuration: AppDurations.resolve(context, AppDurations.base))`.

### Drag proxy
- `proxyDecorator`: `Material` with `context.shadows.float`, the tile's radius, `border-strong` 1 dp outline, `Transform.scale(1.02)`; animated over the drag animation, no scale under `disableAnimations`.

### Skeleton (`loading` state)
- `AppLoader(child: Column(children: 3 × FavoriteCityTile(city: _placeholderCity, weather: WeatherBundle.placeholder(), …)))`, taps and drags disabled, like F6's placeholder tiles.

## 6. Domain

All pure Dart.

**Entities**
- New `favorites/domain/entities/favorite_city.dart`: `@freezed FavoriteCity({required City city, required int sortOrder, required DateTime addedAt})` (overview §8). `addedAt` is UTC. Identity is `city.lat` / `city.lon` (the table's unique key).
- Existing: `City` (location), `AddFavoriteOutcome` (favourites), `WeatherBundle` (weather).

**Repository contract (changed, F4 said F7 extends it)** `favorites/domain/repositories/favorites_repository.dart`, F4 methods unchanged, plus:
```dart
/// Emits every saved city, ordered by sortOrder, now and on every change.
Stream<List<FavoriteCity>> watchAll();

/// Saves [ordered] as the new order: sortOrder 0…n-1. Cities not saved are
/// ignored; saved cities missing from [ordered] keep their place after it.
Future<Result<void>> reorder(List<City> ordered);

/// Puts [favorite] back with its sortOrder and addedAt, moving the cities at
/// or after that position down by one. Restoring a saved city writes nothing.
Future<Result<void>> restore(FavoriteCity favorite);
```
`add(City)` now appends: `sortOrder = max(sortOrder) + 1` (0 for the first). Doc comment updated. This changes a public contract mid-feature, as F4 planned (flagged, §12).

**Use cases** (one class per action, `@injectable`, one public `call()`):

| Use case | Signature | Rules |
|---|---|---|
| `WatchFavorites` (new) | `Stream<List<FavoriteCity>> call()` | `repository.watchAll()` |
| `ReorderFavorites` (new) | `Future<Result<void>> call(List<City> ordered)` | `repository.reorder(ordered)` |
| `RestoreFavorite` (**new vs §9**, Open question 1) | `Future<Result<AddFavoriteOutcome>> call(FavoriteCity favorite)` | Like `AddFavorite`: `count()` → `Err` passes through; `>= AddFavorite.maxFavorites` → `Success(limitReached)`, no write; else `restore(favorite)` → `Success(added)` / `Err`. Exhaustive switches, no `try/catch` |
| `RefreshFavoritesWeather` (new) | `Future<Map<City, Result<WeatherBundle>>> call(List<City> cities)` | Runs weather's `FetchWeather` for every city **in parallel** (`Future.wait`), returns one entry per input city, in input order (a `LinkedHashMap`). An empty list returns `{}` without fetching. Duplicates in the input are fetched once. Never throws: each entry is a `Result` (Open question 10) |
| `AddFavorite`, `RemoveFavorite`, `WatchIsFavorite`, `WatchFavoritesCount` | unchanged | — |

- `RefreshFavoritesWeather` lives in favourites and depends on weather's **domain** `FetchWeather` (a use case composing a use case, as `GetCachedWeather` composes `AggregateDailyForecast`). The dependency rule allows domain → other feature's domain.
- The cubit reads cached weather through weather's `GetCachedWeather` directly (no favourites wrapper; Open question 2).
- Failures: `CacheFailure` (and `UnknownFailure`) from favourites; every weather failure from `FetchWeather` per city. No new `Failure` type; the limit is the existing `AddFavoriteOutcome.limitReached`.
- Pure logic to test: `RestoreFavorite` limit branches; `RefreshFavoritesWeather` order, parallelism (all started before any completes), mixed results, empty input, duplicates.

## 7. Data

**Endpoints:** none new. `FetchWeather` uses `WeatherApi` `current` / `forecast` / `airPollution` with each favourite's exact `lat` / `lon`; `appid` + `units=metric` from the interceptor; never `lang` (D2, D3). A full refresh is up to 10 × 3 = 30 calls (free plan: 60/min; D6's reason for the cap).

**Drift schema v2**
- `tables/favorites.dart`: add
  ```dart
  /// Position in the user's list, 0 first (F7). Added in schema v2.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  ```
  The default is needed because SQLite can't add a `NOT NULL` column without one; the step overwrites it at once. Update the class comment (the "not here on purpose" note goes away). No unique constraint on `sortOrder` (a reorder rewrites every row in one transaction).
- `app_database.dart`: `schemaVersion => 2`; `migration: MigrationStrategy(onCreate: (m) => m.createAll(), onUpgrade: stepByStep(from1To2: (m, schema) async { … }))`, using the generated `app_database.steps.dart`:
  1. `await m.addColumn(schema.favorites, schema.favorites.sortOrder);`
  2. Backfill in the same step: `UPDATE favorites SET sort_order = (SELECT COUNT(*) FROM favorites f2 WHERE f2.added_at < favorites.added_at OR (f2.added_at = favorites.added_at AND f2.id < favorites.id))`. `added_at` is ISO-8601 UTC text written by the same `Clock`, so text order is time order (Open question 13).
  The step runs inside Drift's migration transaction.
- Run `dart run drift_dev make-migrations`: it writes `drift_schemas/app_database/drift_schema_v2.json`, `lib/core/storage/database/app_database.steps.dart`, `test/core/storage/database/app_database/generated/schema_v2.dart` and updates `generated/schema.dart`. All committed. `drift_schema_v1.json` is never edited.
- Remove `lib/core/storage/database/migrations/.gitkeep` only if the plan puts nothing there (the steps file lives next to the database, where `make-migrations` writes it).

**Local data source** `FavoritesLocalDataSource` (every future through `_guard` → `CacheException`; streams unwrapped, as F4):
- `Stream<List<FavoriteRow>> watchAll()`: `ORDER BY sort_order ASC, added_at ASC, id ASC`, `.watch()`.
- `insert(...)` (changed): in a transaction, `sortOrder = COALESCE(MAX(sort_order), -1) + 1`, then the existing `insertOrIgnore`.
- `Future<void> reorder(List<({double lat, double lon})> ordered)`: one transaction, `UPDATE … SET sort_order = i WHERE lat = ? AND lon = ?` for each; rows not listed are then renumbered after them, keeping their relative order.
- `Future<void> restore({name, state, country, lat, lon, addedAt, sortOrder})`: one transaction: if a row with `(lat, lon)` exists, do nothing; else `UPDATE favorites SET sort_order = sort_order + 1 WHERE sort_order >= ?`, then insert with the given `sortOrder` and `addedAt`.
- `watchIsFavorite`, `watchCount`, `count`, `delete`: unchanged. (Removing leaves a gap in `sortOrder`; ordering still works and the next reorder renumbers.)

**Mapper** new `favorites/data/mappers/favorite_mapper.dart`: `extension FavoriteRowToEntity on FavoriteRow { FavoriteCity toEntity() }` → `FavoriteCity(city: City(name:, state:, country:, lat:, lon:), sortOrder:, addedAt: addedAt.toUtc())`. No DTO (the Drift row is the storage model, as in F4/F6).

**Repository** `FavoritesRepositoryImpl`:
- `watchAll()` → `_local.watchAll().map((rows) => rows.map((r) => r.toEntity()).toList())`, stream exceptions logged and swallowed (`handleError(test: _isException)`, F4 rule).
- `reorder(ordered)` → `guardResult(() => _local.reorder([...]))`.
- `restore(favorite)` → `guardResult(() => _local.restore(..., addedAt: favorite.addedAt, sortOrder: favorite.sortOrder))` (the original `addedAt`, not `clock.now()`).
- `add` keeps `addedAt = clock.now()`.

**Weather cache:** read through `GetCachedWeather(Coordinates(lat:, lon:))` (D7 key, so a favourite shares its row with City weather and Home when they round alike); written only by `FetchWeather`. Favourites never touch `cached_weather` directly.

**SharedPreferences:** none.

**Cache rules:** D1 cache first (tile shows cache, then refreshed values), stale after 10 minutes (`WeatherBundle.isStale`); D7 for the weather row; favourites match on exact lat/lon (F4 Open question 15).

## 8. State management

`FavoritesCubit` (`favorites/presentation/cubit/favorites_cubit.dart`), `@injectable`, created by `FavoritesPage`. Constructor: `WatchFavorites`, `GetCachedWeather`, `RefreshFavoritesWeather`, `RemoveFavorite`, `RestoreFavorite`, `ReorderFavorites`, `Clock`. No repository, data source or `getIt`. In §10's table ("Watches the Drift stream; delete with undo; reorder").

**State** (`favorites_state.dart`, freezed sealed):
```dart
const factory FavoritesState.loading() = FavoritesLoading;
const factory FavoritesState.loaded({
  required List<FavoriteItem> items,   // display order
  required DateTime now,               // for ages and staleness, from Clock
  @Default(false) bool isRefreshing,   // pull to refresh in flight
  FavoritesNotice? notice,             // one-shot, cleared on the next emission
}) = FavoritesLoaded;
```
`FavoriteItem` (freezed, `favorites_state.dart` or its own file): `FavoriteCity favorite`, `WeatherBundle? weather`, `@Default(false) bool isLoading`, `Failure? refreshFailure`; getter `FavoriteTileStatus status`:
- `weather == null` → `isLoading ? loading : unavailable`
- `refreshFailure` not null and not `NetworkFailure` → `refreshFailed`
- `weather.isStale` → `stale`
- else `fresh`.

`FavoritesNotice` (freezed sealed): `removed(FavoriteCity favorite)` · `offline()` · `limitReached()` · `failed(Failure failure)`.

**Methods** (all `Result` handling with exhaustive `switch`es; no `try/catch`):
- `start()`: subscribe to `WatchFavorites()`. On each list:
  1. Keep the `weather` / flags of items already known (match on lat/lon); new items get `GetCachedWeather` (`Err` = miss, logged by the repository).
  2. Emit `loaded(items in stream order, now: clock.now())`.
  3. First list only: collect favourites with no weather or stale weather and run `_refresh(those)` without `isRefreshing` (AC-5.1); their no-weather tiles get `isLoading: true`.
  4. Later lists: a new item with no cached weather gets `_refresh([it])` (a favourite added while offline).
  - While a removal is pending (dismissed, write not finished), the stream's copy of that row is filtered out so the `Dismissible` never comes back mid-write.
  - While a reorder write is pending, stream values are applied only after the write settles.
- `refreshAll()` → `Future<void>`: ignored (returns the running future) while `isRefreshing`. Emits `isRefreshing: true, notice: null`, runs `RefreshFavoritesWeather(all cities in order)`, then emits one `loaded` with each item's new `weather` (on `Success`) or `refreshFailure` (on `Err`), `isRefreshing: false`, `now` updated, and `notice: offline()` when **every** result is `Err(NetworkFailure)`. A success clears that item's `refreshFailure`. Results for cities removed meanwhile are dropped.
- `cacheReloaded()`: re-reads `GetCachedWeather` for every item and emits with a new `now` (AC-3.2). No network.
- `remove(FavoriteCity f)`: emit the list without `f` (pending removal), then `RemoveFavorite(f.city)` → `Success` → `notice: removed(f)`; `Err(e)` → put `f` back at its index, `notice: failed(e)`.
- `undoRemove(FavoriteCity f)`: `RestoreFavorite(f)` → `Success(added)` → nothing (the stream brings the row back; the cubit reuses the weather it still holds for that lat/lon, or reads the cache); `Success(limitReached)` → `notice: limitReached()`; `Err(e)` → `notice: failed(e)`.
- `reorder(int oldIndex, int newIndex)`: Flutter's index convention (adjust `newIndex` when moving down). Same index → nothing. Else emit the moved list at once, then `ReorderFavorites(cities in new order)` → `Success` → nothing; `Err(e)` → emit the last stream order + `notice: failed(e)`.
- `close()`: cancels the subscription.

**Emission sequences** (each a `bloc_test`, `FakeClock`, mocked use cases):

| Trigger | Situation | Emits |
|---|---|---|
| `start` | stream `[]` | `[loaded([])]`, no refresh |
| | stream `[A, B]`, both cached fresh | `[loaded(A✓, B✓)]`, no refresh call |
| | `A` cached stale, `B` no cache | `[loaded(A stale, B loading), loaded(A fresh, B fresh)]`, `RefreshFavoritesWeather([A, B])` |
| | refresh on open: `B` fails | last state has `B` `unavailable` (`isLoading: false`, `refreshFailure`) |
| | stream emits again with `C` added (cached) | `[…, loaded(A, B, C)]`; `GetCachedWeather` called for `C` only |
| | stream emits the order `[B, A]` | items reordered, weather kept, no cache reads |
| `refreshAll` | all succeed | `[loaded(isRefreshing: true), loaded(fresh, isRefreshing: false)]` |
| | all `NetworkFailure` | `[…true, loaded(cached kept, notice: offline)]` |
| | one `ServerFailure` | that item `refreshFailure: ServerFailure`, no notice |
| | while running | dropped; `RefreshFavoritesWeather` called once |
| | empty list | `[]`, no call |
| `remove(A)` | ok | `[loaded(without A), loaded(without A, notice: removed(A))]` |
| | `Err(CacheFailure)` | `[loaded(without A), loaded(with A, notice: failed)]` |
| | stream emits `A` while the remove runs | `A` stays hidden |
| `undoRemove(A)` | added | `[]` from the call; the next stream value restores `A` with its old weather |
| | `limitReached` | `[loaded(notice: limitReached)]` |
| | `Err` | `[loaded(notice: failed)]` |
| `reorder(0, 2)` | ok | `[loaded(B, A, …)]`; `ReorderFavorites([B, A, …])` |
| | same index | `[]`, no call |
| | `Err` | `[loaded(moved), loaded(stream order, notice: failed)]` |
| `cacheReloaded` | newer cache for `A` | `[loaded(A updated, now updated)]` |
| `close` | — | subscription cancelled |

**Page listener** (`BlocListener`, `listenWhen` = a new non-null `notice`):
- `removed(f)` → `showAppSnackBar(context, l10n.cityRemoved(f.city.name), actionLabel: l10n.undo, onAction: () => cubit.undoRemove(f))`.
- `offline()` → `l10n.noConnectionShowingSaved`.
- `limitReached()` → `l10n.favoritesLimitReached(max: AddFavorite.maxFavorites)`.
- `failed(e)` → `FailureCopy.of(e, l10n).title`.

**Pull to refresh:** `RefreshIndicator(onRefresh: cubit.refreshAll)` (the future completes when the refresh settles).

`AppSettingsCubit` is read for units only. No other Bloc. `FavoriteToggleCubit` (F4) is unchanged.

## 9. Navigation

- Route: the existing tab `AutoRoute(page: FavoritesRoute.page, path: 'favorites')` under `/`. `app_router.dart` doesn't change; `app_router.gr.dart` must not change (the constructor stays `FavoritesPage({Key? key})`). Run build_runner to confirm.
- **Entry:** the Favourites tab (bottom bar or rail).
- **Exits:**
  - Tile tap → `await context.router.push(CityWeatherRoute(lat:, lon:, city:))`, then `cubit.cacheReloaded()` if still mounted.
  - App bar search (non-empty list) and empty-state "Search a city" → `context.router.push(SearchRoute())` (browse). Search pushes City weather on a pick (F6).
- City weather is a root route, so it covers the shell (no rail), as in F4.
- `context.router` only, never `Navigator.push`. No guard. `app_router_test.dart` stays green unchanged.

## 10. Copy and localization

Existing keys used: `tabFavorites` (also the page title; Open question 14), `favoritesCount`, `cityRemoved`, `undo`, `favoritesLimitReached`, `searchCity`, `searchHint`, `noConnectionShowingSaved`, `loading`, `errorGenericTitle` (via `FailureCopy`), every `cond*` key (via `ConditionLabel`). The tile shows "26°" without the unit symbol (§8.4), so `unitCelsius` / `unitFahrenheit` aren't used.

New keys (all **new**; Hindi drafts **need native review**):

| Key | EN | HI |
|---|---|---|
| `favoritesEmptyTitle` | No favourite cities yet | अभी कोई पसंदीदा शहर नहीं |
| `favoritesEmptyBody` | Save cities to check their weather at a glance. | शहर सहेजें और एक नज़र में उनका मौसम देखें। |
| `favoritesCountSemanticLabel` | {count} of {max} cities saved | {max} में से {count} शहर सहेजे गए |
| `favoriteSubtitle` | {country} · {condition} | {country} · {condition} |
| `favoriteTileSemanticLabel` | {city}, {country}, {temp} degrees, {condition} | {city}, {country}, {temp} डिग्री, {condition} |
| `favoriteLoadingSemanticLabel` | {city}, loading weather | {city}, मौसम लोड हो रहा है |
| `favoriteLoadFailed` | Couldn't load weather | मौसम लोड नहीं हो सका |
| `favoriteSavedAgo` | Saved {age} | {age} सहेजा गया |
| `favoriteRefreshFailed` | Couldn't refresh · saved {age} | रीफ़्रेश नहीं हो सका · {age} सहेजा गया |
| `ageMinutes` | {minutes} min ago | {minutes} मिनट पहले |
| `ageHours` | {hours} h ago | {hours} घंटे पहले |
| `ageDays` | `{days, plural, =1{1 day ago} other{{days} days ago}}` | `{days, plural, =1{1 दिन पहले} other{{days} दिन पहले}}` |
| `remove` | Remove | हटाएँ |
| `reorderCity` | Reorder {city} | {city} का क्रम बदलें |

- Placeholders: `count` / `max` / `minutes` / `hours` / `days` `int`; `country`, `condition`, `city`, `temp`, `age` `String`. Each key gets an `@key` description and examples in `app_en.arb`. `arb_test.dart` must pass. Run `flutter gen-l10n` and commit the generated files.
- `DateFormatter.age({required DateTime fetchedAt, required DateTime now, required AppLocalizations l10n})` (core/utils, pure): under 60 min → `ageMinutes(max(1, minutes))`; under 24 h → `ageHours(hours)`; else `ageDays(days)`. The same thresholds as `DateFormatter.updated`. A future `fetchedAt` (clock skew) counts as 1 min.
- Copy from the canvas where DESIGN.md has none: the status lines ("Saved 25 min ago", "Couldn't refresh · saved 3 h ago"), "Sydney, loading weather", "Reorder Mumbai", "Remove". `favoritesEmptyBody` takes the canvas's full stop (F6 precedent). `favoriteLoadFailed` and `favoritesCountSemanticLabel` are new copy (Open questions 5, 15).
- Sentence case, no exclamation marks. City names as saved; country as the ISO code (F6 answer).

## 11. Accessibility

- **Tile:** one button with a merged label, "Mumbai, IN, 26 degrees, rain" (+ ", saved 25 min ago" or ", couldn't refresh · saved 3 h ago" when shown). Icon and well excluded. Activating it opens City weather. Custom action "Remove" (AC-6.7).
- **Handle:** label "Reorder Mumbai"; hit area 48 × 48; the framework's move actions come from `ReorderableListView` / `MaterialLocalizations` (en, hi).
- **Header:** title is a header; the counter reads "5 of 10 cities saved". The full-state icon is decorative; the text and colour change carry the state (text alone is enough).
- **Snackbars:** announced by the framework; "Undo" is a `SnackBarAction` (≥ 48 high); with a screen reader on, Flutter keeps it until dismissed (`showAppSnackBar` note), so Undo stays reachable.
- **Loading:** `AppLoader` reads "Loading" for the page skeleton; a loading tile reads "{city}, loading weather".
- **Contrast:** `ink` / `ink-muted` / `warning` text on `surface` ≥ 4.5:1; `ink-faint` handle ≥ 4.5:1; `on-danger` on `danger` ≥ 4.5:1 (§3.1). Weather icons carry fixed colours on tint wells (DESIGN §3.8).
- **Tap targets:** tile ≥ 80 high, handle 48, app bar search 48, empty-state button 52.
- **Text scale:** 1.3: tiles grow taller. 1.6: the temperature moves under the well; the name wraps to 2 lines. 2.0: the status line wraps; header counter wraps under the title; no overflow at 390 × 844 or 320 × 568.
- **Reduce motion:** `Dismissible` durations and the drag proxy's scale use `AppDurations.resolve` (zero / no scale). `RefreshIndicator` is the platform's. Widget tests run with `disableAnimations: true` too.
- **Focus order:** search action → header → tiles in list order (handle, then tile) → snackbar action.

## 12. Decisions that apply

- **D1:** tiles show cached weather at once; the tab refreshes missing or stale entries on open and everything on pull; stale = > 10 min (`WeatherBundle.isStale`).
- **D2:** temperatures through `UnitFormatter` with `AppSettingsCubit.units`; requests stay metric; switching units never fetches.
- **D3:** condition text from `ConditionLabel` (ARB); never `lang`; switching language never fetches.
- **D4:** not shown on tiles (no times); City weather handles it.
- **D5:** not used on tiles (only current weather). `GetCachedWeather` / `FetchWeather` still build daily rows (accepted cost, Open question 2).
- **D6:** `AddFavorite.maxFavorites = 10` is the single source; the header counter and `RestoreFavorite` read it; `RestoreFavorite` enforces it like `AddFavorite`.
- **D7:** weather rows keyed by rounded lat/lon; favourites match on exact lat/lon.
- **Drift rule:** `sortOrder` arrives through a v1 → v2 step with a migration test; v1 snapshot untouched; `schemaVersion` bumped.
- **"Dependency rule":** favourites presentation and domain import weather's **domain** (`GetCachedWeather`, `FetchWeather`, `WeatherBundle`) and location's `City`; never another feature's `data/` or `presentation/`. Navigation uses the generated router, as other pages do.
- **"Blocs depend on use cases (and `Clock`) only"; "Don't add Blocs not in §10":** `FavoritesCubit` is in §10.
- **"States and events freezed; exhaustive switches; no try/catch in Blocs or widgets."**
- **"Nothing above the repository sees an exception or a DTO":** rows are mapped in the repository; stream exceptions logged and swallowed there.
- **"No raw values in widgets", "condition tint only in … favourite icon wells", "solid fills", "Skeletonizer, never a centred spinner", "layout branches on width", "icon-only buttons have a tooltip", "private widget classes".**
- **"All strings in ARB, both languages in the same change."**
- **"Don't change public contracts mid-phase without flagging":** `FavoritesRepository` gains `watchAll` / `reorder` / `restore` and `add` now appends at the end (planned by F4); `RestoreFavorite` is new vs §9 (Open question 1). `FavoritesRoute` is unchanged.

## 13. Edge cases and errors

**Failure → UI (DESIGN.md §8.3 via `FailureCopy`):**

| Source | Failure | UI |
|---|---|---|
| Refresh (all) | every result `NetworkFailure` | snackbar "No connection. Showing saved weather"; stale tiles "Saved … ago" |
| Refresh (one city) | `ServerFailure`, `UnauthorizedFailure`, `RateLimitFailure`, `NotFoundFailure`, `UnknownFailure`, `CacheFailure` | that tile "Couldn't refresh · saved …" (or "Couldn't load weather" with no cache); no snackbar |
| Refresh (one city) | `NetworkFailure` while others succeed | that tile's line only (stale ones show "Saved … ago") |
| Remove | `CacheFailure` | tile returns; snackbar "Something went wrong" |
| Restore (Undo) | `CacheFailure` / limit | snackbar "Something went wrong" / "You can save up to 10 cities" |
| Reorder | `CacheFailure` | order snaps back; snackbar "Something went wrong" |
| Cache read | `CacheFailure` (bad row) | treated as no cache → loading, then fetched |
| List stream | Drift error | logged; last list stays (Open question 8) |
| Location failures | — | unreachable |

**Odd inputs and situations:**

| Case | Behaviour |
|---|---|
| 0 favourites | Empty state, "0 of 10" |
| Exactly 10 | Counter `warning` + icon; nothing else changes (adding happens on City weather) |
| 11 rows in the database (written before D6 by a bug or a race) | All shown, counter "11 of 10" in `warning`; `AddFavorite` / `RestoreFavorite` refuse more |
| Remove then Undo after adding another city elsewhere (now 10) | Undo → limit snackbar, nothing restored |
| Undo after the snackbar is gone | Not possible (no action) |
| Two removals in a row | Second snackbar replaces the first; first removal final |
| Remove while a refresh runs | Removed tile hidden; its refresh result dropped |
| Reorder while a refresh runs | Allowed; refresh results are matched by lat/lon, not index |
| Star removed on City weather while Favourites is open | Stream drops the tile; no snackbar on this tab |
| Same city added again later | Appended at the end with a new `addedAt` |
| Favourite with no `state` | Subtitle "IN · Rain" (state not shown on tiles) |
| Cached bundle under another name (D7 shared row) | Tile shows the **favourite's** name; weather from the shared row |
| Cache days old, offline | "Saved 3 days ago" |
| Clock behind `fetchedAt` | Age shows "1 min ago"; not stale |
| `isDay` from fetch time is out of date (fetched at noon, now night) | Tint and icon follow the cached `condition.isDay` (as the hero does); a refresh corrects it |
| Very long city name | 2 lines then ellipsis |
| Migration with 0 rows | Column added, nothing to backfill |
| Migration with equal `addedAt` | Ties broken by `id` |
| Downgrade (v2 file opened by a v1 build) | Not supported (Drift throws); no downgrade path in v1 |
| Rate limit during a full refresh | 429 per city → "Couldn't refresh" lines; retry interceptor already backs off |
| Rotation / resize | Re-layout by width; state kept in the cubit |
| Units / language switch | Re-render only |

## 14. Testing requirements

**Unit, data** (`AppDatabase(NativeDatabase.memory())`)
- `FavoritesLocalDataSource`: `watchAll` order (`sortOrder`, then `addedAt`, then `id`) and live updates; `insert` appends (`0`, `1`, `2`; after a delete still `max + 1`); duplicate insert still one row and no `sortOrder` change; `reorder` writes 0…n-1, ignores unknown cities, renumbers unlisted rows after; `restore` shifts rows at or after the position and inserts with the given `sortOrder` / `addedAt`; restore of an existing row writes nothing; closed database → `CacheException` for `reorder`, `restore`, `insert`.
- `FavoriteRowToEntity`: all fields, null `state`, UTC `addedAt`.
- `FavoritesRepositoryImpl`: `watchAll` maps rows; a stream exception is logged and not delivered; `reorder` / `restore` map `CacheException` → `CacheFailure`; `restore` passes the original `addedAt` (not `clock.now()`); existing F4 tests stay green.
- **Migration** (`migration_test.dart`, `SchemaVerifier`): v1 → v2 with `migrateAndValidate(db, 2)`; data test using `schema_v1` / `schema_v2` helpers: three v1 rows with `addedAt` out of `id` order and one tie → `sortOrder` follows `addedAt`, ties by `id`; every other column unchanged; `cached_weather` and `recent_searches` rows unchanged; the snapshot list test now expects `[1, 2]`; fresh install equals the v2 snapshot.

**Unit, domain (100 %)**
- `WatchFavorites`, `ReorderFavorites`: forward values and results.
- `RestoreFavorite`: under the limit → `restore` called, `Success(added)`; at 10 → `Success(limitReached)`, `restore` not called; `count` `Err` → `Err`, no restore; `restore` `Err` → `Err`.
- `RefreshFavoritesWeather`: empty → `{}` and no `FetchWeather` call; results keyed per city in input order; mixed `Success` / `Err`; all fetches started before the first completes (completers); duplicates fetched once.
- `FavoriteCity` needs no test beyond its use.

**Unit, core**
- `DateFormatter.age`: 0 / 1 / 25 / 59 min, 1 / 3 / 23 h, 1 / 3 days, future `fetchedAt`, Hindi.

**Cubit (`bloc_test`, mocktail, ≥ 90 %)**
- Every row of §8's table, named by behaviour, for example `'emits [loaded(stale, loading), loaded(fresh)] and refreshes only stale or missing favourites on start'`, `'drops a second refreshAll while one is running'`, `'keeps a dismissed favourite hidden while its removal is being written'`, `'restores a removed favourite through RestoreFavorite on undo'`, `'snaps back to the saved order when ReorderFavorites fails'`.
- `FavoriteItem.status` for each of the five statuses.

**Widget**
- `FavoriteCityTile`: name, subtitle "IN · Rain", well colour equals `context.conditions.of(key).container`, icon asset, temperature in °C and °F, each status (stale line, refresh-failed line, loading bones, unavailable), merged semantics label for each, `onTap`, "Remove" custom action calls `onRemove`, handle label, text scale 1.6 (temperature under the well) and 2.0 at 320 wide without overflow, dark theme.
- `FavoritesHeader`: "5 of 10" `ink-muted`; "10 of 10" `warning` + icon; semantics "5 of 10 cities saved"; loading has no counter; wraps at 2.0.
- `FavoritesPage` / `_FavoritesView` with `MockCubit<FavoritesState>`, a mock `StackRouter` and `AppSettingsCubit`:
  - `FavoritesPage` calls `start()` on create (register a mock cubit in `getIt` for this test only, then reset);
  - `loading` → skeleton with 3 tiles and "Loading"; empty → `EmptyStateView` copy, "Search a city" pushes `SearchRoute()`, no search action in the app bar; content → tiles in order, search action pushes `SearchRoute()`;
  - tile tap pushes `CityWeatherRoute` with the favourite's city and calls `cacheReloaded()` after the push completes;
  - pull to refresh calls `refreshAll()` and the indicator ends when the future completes;
  - swipe end-to-start calls `remove(favorite)`; the background shows "Remove" on `danger`; start-to-end does nothing;
  - drag by the handle calls `reorder(old, new)`;
  - notices: `removed` → "Mumbai removed" + "Undo" (tapping calls `undoRemove`), `offline` → "No connection. Showing saved weather", `limitReached` → "You can save up to 10 cities", `failed` → "Something went wrong"; each shown once;
  - widths 390, 700, 1194 (column ≤ 640, centred, inside the rail); text scale 2.0 on 390 × 844 and 320 × 568 without overflow; light and dark; Hindi; `disableAnimations: true`.
- Replace the test in `favorites_page_test.dart` with the above.
- `injection_test.dart`: `FavoritesCubit`, the four new use cases resolve; existing F4 registrations stay.
- `arb_test.dart`: the new keys exist in en and hi with descriptions and placeholders.
- Regression: `favorite_toggle_cubit_test.dart`, `city_weather_page_test.dart`, `app_router_test.dart`, `adaptive_scaffold_test.dart` stay green unchanged.

**Golden (alchemist, DESIGN.md §9)** — `FavoriteCityTile` is starred: `test/goldens/features/favorites/widgets/favorite_city_tile_golden_test.dart`, light + dark, phone width (tablet column is the same 640-wide tile; Open question 16), text scale 1.0 + 2.0, scenarios: fresh (rain tint), clear-night tint, stale ("Saved 25 min ago"), loading. CI and macOS images committed under `goldens/ci/` and `goldens/macos/` as for the existing goldens. Existing goldens must not change; no `--update-goldens` for them.

**Integration:** none in F7 (Phase 9's flow adds a favourite from City weather and can check the tab).

**Coverage:** domain 100 %, data and Cubit ≥ 90 %, overall ≥ 80 % (`very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`).

## 15. Definition of done

- [x] AC-1.1–1.5: list in `sortOrder`, tile contents from cache, units/language without fetch, live updates from Drift
- [x] AC-2.1–2.3: header, counter, `warning` at 10, counter semantics
- [x] AC-3.1–3.2: tile opens City weather; cache re-read on return
- [x] AC-4.1–4.5: pull to refresh all (droppable), offline snackbar, per-tile status lines
- [x] AC-5.1–5.3: refresh of missing/stale entries on open, loading tile, "Couldn't load weather"
- [x] AC-6.1–6.7: swipe to remove, Undo restores position and `addedAt`, failure and limit snackbars, screen reader action
- [x] AC-7.1–7.6: drag by handle, proxy look, order saved and restored after restart, snap back on failure, move actions
- [x] AC-8.1–8.2: empty state and "Search a city"
- [x] AC-9.1–9.3: v1 → v2 migration with backfill; fresh install equals v2 snapshot; other tables untouched
- [x] AC-10.1–10.3: compact and centred 640 layouts with the rail, no overflow at 2.0, tokens only
- [x] `favorites.sortOrder`, `schemaVersion` 2, `stepByStep` `from1To2`, `drift_schema_v2.json`, `app_database.steps.dart`, `generated/schema_v2.dart` committed; migration test with data added
- [x] `FavoriteCity`, `FavoritesRepository` (`watchAll`, `reorder`, `restore`; `add` appends), `WatchFavorites`, `ReorderFavorites`, `RestoreFavorite`, `RefreshFavoritesWeather`, mapper, data source and repository changes added with tests
- [x] `FavoritesCubit`, `FavoritesState`, `FavoriteItem`, `FavoritesNotice`; every §8 sequence covered by `bloc_test`
- [x] `FavoritesPage`, `FavoritesHeader`, `FavoriteCityTile`, swipe background, drag proxy, skeleton built; placeholder doc comment replaced; `FavoritesRoute` contract unchanged
- [x] `DateFormatter.age` with tests
- [x] ARB: the new keys in en + hi (Hindi flagged for review), `flutter gen-l10n` run, generated files committed
- [x] `FavoriteCityTile` golden added (light + dark, 1.0 + 2.0); existing goldens unchanged
- [x] `dart run build_runner build --delete-conflicting-outputs` produces no diff; `dart run drift_dev make-migrations` produces no diff
- [x] `dart format --set-exit-if-changed lib test integration_test` passes
- [x] `flutter analyze`: 0 issues
- [x] `very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random` passes; domain 100 %, data and Cubit ≥ 90 % (run as `flutter test --coverage --test-randomize-ordering-seed random`: the very_good CLI is not installed here; overall 98.6 %)
- [x] `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json` builds
- [ ] Manual device check: upgrade an install that has F4 favourites (v1) → order kept; Search → City weather → star → Favourites shows it; pull to refresh; swipe + Undo; drag; airplane mode → offline snackbar and "Saved … ago"; 10 favourites → counter `warning`
- [x] `project-overview.md` (§9 `RestoreFavorite`, §10 `FavoritesCubit` notes, §11 `sortOrder` step and ordering) and `DESIGN.md` (§5.4 tile statuses, header icon, padding; §6.8 states, search action; §8.2 new keys; changelog) updated for what the user approves

## 16. Open questions

Blocking first. None is blocking; each default below lets the build go ahead.

1. **[non-blocking] How Undo restores a city.** §9 has no use case for it, and `AddFavorite` appends at the end with a new `addedAt`, so Undo through it would move the city to the bottom. *Default:* a new `RestoreFavorite(FavoriteCity)` use case and `FavoritesRepository.restore`, which put the row back at its old `sortOrder` with its old `addedAt` (shifting the rest) and enforce D6 like `AddFavorite`. Add it to §9. *Alternatives:* (a) `AddFavorite` then `ReorderFavorites` (two writes, not atomic); (b) delay the delete until the snackbar closes (hides the row meanwhile; a crash in those 6 s keeps the city).
2. **[non-blocking] Reading the cached weather for tiles.** §9 lists no favourites use case for it. *Default:* `FavoritesCubit` calls weather's `GetCachedWeather` per favourite (domain-to-domain, allowed), and tiles take the `WeatherBundle` (its daily aggregation is wasted work for 10 cities, accepted). *Alternative:* a favourites use case `GetFavoritesWeather` returning only current weather and `fetchedAt`, or a lighter weather use case.
3. **[non-blocking] Fetching on open.** The overview says tiles show cached weather and pull to refresh updates them; the `FavoritesFull` artboard shows a tile "loading weather", which implies an automatic fetch. *Default:* on the first list, fetch only favourites with no cache or stale cache (D1), once per cubit lifetime (the tab is kept alive, so once per session); a city added later with no cache is fetched when it appears. *Alternative:* never fetch without a pull (tiles without cache show "Couldn't load weather" until pulled).
4. **[non-blocking] Feedback for per-city refresh failures.** The canvas shows a per-tile line ("Couldn't refresh · saved 3 h ago") and, offline, one snackbar. *Default:* snackbar only when **every** fetch failed with `NetworkFailure`; other failures only mark their tile. *Alternative:* also a summary snackbar ("2 cities couldn't refresh"), which needs a new key.
5. **[non-blocking] A favourite with no weather after a failed fetch.** Not designed. *Default:* name + "Couldn't load weather" (`ink-muted`), empty `surface-2` well, no temperature; still opens City weather. *Alternative:* keep the loading bones until a pull succeeds.
6. **[non-blocking] Keeping tiles in step with the cache.** City weather and Home write `cached_weather`, and `GetCachedWeather` is a one-shot read. *Default:* re-read caches when the list stream emits for new items, after a refresh, and when returning from a City weather opened from this tab (`cacheReloaded()`). Switching tabs doesn't re-read. *Alternative:* a `WatchCachedWeather` stream in the weather domain (new repository method), so tiles update from any writer.
7. **[non-blocking] Search action in the app bar.** The `Favorites`, `FavoritesInteract` and `FavoritesFull` artboards draw a search icon ("Search cities") at the top right; DESIGN.md §6.8 doesn't mention it, `FavoritesEmpty` has none (the empty state has its own button) and `FavoritesTablet` has no app bar. *Default:* add it (tooltip `searchHint`, pushes `SearchRoute()`) when the list isn't empty, on every width, so adding a city is one tap away. *Alternative:* no app bar action (DESIGN.md as written).
8. **[non-blocking] Error state for the list.** DESIGN.md §6.8 lists no error state, and F4's rule logs and swallows Drift stream errors, so a failing `watchAll` would leave the skeleton or the last list. *Default:* keep the F4 rule; no page error view. *Alternative:* `Stream<Result<List<FavoriteCity>>>` and `AppErrorView(CacheFailure)` with Retry (changes the F4 stream pattern).
9. **[non-blocking] Age wording.** The status lines need "25 min ago" / "3 h ago" phrases that `DateFormatter.updated` builds only inside "Updated …". *Default:* new `ageMinutes` / `ageHours` / `ageDays` keys and `DateFormatter.age`, composed into `favoriteSavedAgo` / `favoriteRefreshFailed`. `LastUpdatedLabel` is unchanged. *Alternative:* six full-sentence keys (`savedMinutesAgo`, `couldNotRefreshMinutesAgo`, …), which read better in Hindi but double the keys.
10. **[non-blocking] Refresh concurrency.** `RefreshFavoritesWeather` starts up to 10 `FetchWeather` calls (30 requests) at once; the retry interceptor can add more. *Default:* all in parallel (D6 keeps it under 60/min). *Alternative:* a small concurrency limit (for example 3) inside the use case.
11. **[non-blocking] Tile at large text.** DESIGN.md §5.4 fixes the tile at 80 high and says nothing about text scale. *Default:* min height 80, grows; from 1.6 the temperature moves under the well (the hero's 1.6 rule). *Alternative:* keep one row and let the name ellipsize to one line.
12. **[non-blocking] Tile measurements.** DESIGN.md §5.4 says padding `space-4` and a "28 px temp (Anek 500, tabular)"; the canvas uses 8 start / 16 end padding, a 12 gap and a 48-wide right-aligned temperature, and there is no 28 style token (`temp-lg` is 40/44, which §3.4 says is for the "favourite tile temp"). *Default:* follow the canvas spacing with the handle in a 48 × 48 hit area (`AppSpacing.s1` start), and add `AppTextStyles.tempTile` (Anek 500, 28/32, -0.25, tabular) to the typography tokens; update DESIGN.md §3.4 so `temp-lg` no longer claims the tile. *Alternative:* use `tempLarge` (40) as §3.4 says, which doesn't fit the 80 tile with the 44 well.
13. **[non-blocking] Backfill order.** The overview says "for example by `addedAt`". `added_at` is ISO-8601 text; text order equals time order only while every value is UTC in the same format (true for rows written by `Clock`). *Default:* `addedAt`, ties by `id`, in SQL. *Alternative:* order by `id` (insertion order), which ignores clock changes.
14. **[non-blocking] Page title key.** The header title "Favourites" is the same as the tab label. *Default:* reuse `tabFavorites`. *Alternative:* a separate `favoritesTitle` key so the two can differ later.
15. **[non-blocking] Counter for screen readers.** "5 of 10" alone is ambiguous when read aloud. *Default:* a new `favoritesCountSemanticLabel` "5 of 10 cities saved". *Alternative:* read the visible text.
16. **[non-blocking] Golden sizes.** DESIGN.md §9 says "phone + tablet where relevant" for `FavoriteCityTile`. On tablet the tile sits in the same 640 column, so a tablet golden adds little. *Default:* phone width only, light + dark, 1.0 + 2.0, four statuses. *Alternative:* add a 640-wide tablet variant.
17. **[non-blocking] Reorder start gesture.** DESIGN.md §5.4 shows an always-visible handle; it doesn't say whether a long press on the tile also drags. *Default:* drag starts from the handle only (`buildDefaultDragHandles: false`), and a long press does nothing. *Alternative:* also `ReorderableDelayedDragStartListener` on the whole tile.
18. **[non-blocking] Where new favourites go.** Not specified. *Default:* appended at the end (`max(sortOrder) + 1`), so the user's arranged order stays on top. *Alternative:* inserted at the top.
19. **[non-blocking] Country names on the canvas.** The artboards show "India · Rain" and "United Kingdom · Drizzle". F6 Open question 1 was answered "show the ISO code". *Default:* "IN · Rain".
20. **[non-blocking] Canvas details that DESIGN.md lacks or differs on.** Full-state counter icon (canvas: 14 info icon; DESIGN: colour only) → *default:* add the icon; empty-state body full stop (canvas has one) → *default:* full stop; empty-state button icon (canvas: search icon; `EmptyStateView` has none) → *default:* no icon; offline snackbar full stop (canvas) vs existing `noConnectionShowingSaved` → *default:* reuse the existing key; swipe icon 22 (canvas) vs the 24 UI icon size → *default:* 24. `FavoritesDark` and `FavoritesInteractDark` were not opened; compare them before building.
21. **[non-blocking] New Hindi strings.** The §10 Hindi drafts need native review in `app_hi.arb` before merge.

# Plan F7-favorites: Favorites (tab)

> Spec: .claude/specs/F7-favorites.md · Written: 2026-12-03 · Status: done

## Summary
F7 replaces the placeholder `FavoritesPage` at the existing `/favorites` tab with the real list. The `FavoritesRoute` contract stays the same, so `app_router.gr.dart` must not change. The build runs bottom-up. First the Drift v2 schema: `favorites.sortOrder`, `schemaVersion` 2, a `stepByStep` `from1To2` step with an SQL backfill, the v2 snapshot and an upgrade test. Then the favourites domain (`FavoriteCity`, the extended `FavoritesRepository`, `WatchFavorites`, `ReorderFavorites`, `RestoreFavorite`, `RefreshFavoritesWeather`) and data (data source, mapper, repository). Then the core helpers (ARB keys, `DateFormatter.age`, the `AppTextStyles.tempTile` token), then `FavoritesCubit` with its state, two widgets, the golden, the page, the docs and the gates. The plan reuses weather's `GetCachedWeather` / `FetchWeather` / `WeatherBundle.restampedAt` / `WeatherBundle.placeholder`, F4's `_guard` → `CacheException` and the "log and swallow stream errors" pattern, F4's one-shot `notice` pattern, `guardResult`, `EmptyStateView`, `AppLoader`, `AppIconButton`, `showAppSnackBar`, `FailureCopy`, `ConditionLabel`, `ConditionTintMapper`, `WeatherIconMapper`, `UnitFormatter` and `l10n.degreesValue`. Test helpers it reuses: `pumpApp`, `GoldenFrame`, `FakeClock`, `weather_fixtures.dart` (`pune`, `bundle()`), `search_fixtures.dart` (`london`, `singapore`) and the `_MockStackRouter` + `StackRouterScope` pattern from `search_page_test.dart`.

**Main risks.** (1) `make-migrations` writes `lib/core/storage/database/app_database.steps.dart`. The analyzer exclude list doesn't cover it, so `flutter analyze` and the very_good lints would flag generated code (T1 adds `**/*.steps.dart` to `analysis_options.yaml`). (2) Three existing tests hard-code v1 and **will** fail until they are updated: `app_database_test.dart` ("is at schema version 1", "has no sortOrder"), and `app_database_open_test.dart` (`user_version` 1) (T1). (3) The cubit's stream handler awaits cache reads, so overlapping Drift emissions could reorder or drop lists. The plan processes them one at a time with `asyncMap` and merges against the state *after* the await (T8). (4) A dismissed `Dismissible` that is still in the tree throws. `remove()` must emit the list without the item synchronously, before any `await` (T8, T12). (5) The tile is one semantics button, but the handle needs its own "Reorder Mumbai" node. So the button semantics wrap everything *except* the handle (T10). (6) `AppTextStyles.tempTile` is a new design token. CLAUDE.md says tokens are locked, so this needs the user's OK (spec Open question 12; see Open point 1). (7) Expected generated diffs: `app_database.g.dart`, `injection.config.dart`, `lib/core/l10n/gen/*`, new freezed files, `drift_schema_v2.json`, `app_database.steps.dart`, `generated/schema.dart` and `generated/schema_v2.dart`. `app_router.gr.dart`, `drift_schema_v1.json` and `generated/schema_v1.dart` must **not** change (if `make-migrations` regenerates `schema_v1.dart`, check that only formatting or data classes changed, and report it).

## Open points to confirm before or during the build (flagged, not silently decided)
1. **New type token `tempTile`** (spec Q12). This adds `AppTextStyles.tempTile` (Anek 500, 28/32, -0.25, tabular) and fixes DESIGN.md §3.4 so `temp-lg` no longer claims the favourite tile. CLAUDE.md "Never change a locked decision (… tokens) without asking" applies. **Plan default:** build it as the spec says, and list it first in the summary for approval. *Fallback if rejected:* `AppTextStyles.tempLarge` (40/44). Then the 80-high tile grows at scale 1.0.
2. **The tile's semantics shape.** The spec says "the tile is one button … children excluded" and also "handle label 'Reorder Mumbai'", with focus order "handle, then tile". Excluding every child would drop the handle. **Plan default:** the handle is its own node (`Semantics(label: reorderCity)`). The rest of the row (name, subtitle, well, temperature) sits in one `Semantics(button: true, label: …, onTap: onTap, customSemanticsActions: {Remove}, excludeSemantics: true)`. The visual `InkWell` covers the whole tile with `excludeFromSemantics: true`. The framework's move actions sit on `SliverReorderableList`'s `Semantics(container: true)` around each item (checked in the Flutter source: `widgets/reorderable_list.dart` `_wrapWithSemantics`). Note that they come from `WidgetsLocalizations`, not `MaterialLocalizations` as the spec says. Both have `hi`.
3. **Skeleton tiles and drag.** The spec gives `FavoriteCityTile` no "disabled" flag. **Plan default:** the skeleton wraps its three tiles in `IgnorePointer`, so the tile's API stays exactly as the spec lists it. `ReorderableDragStartListener` outside a reorderable list is harmless (`SliverReorderableList.maybeOf`).
4. **Restamping staleness.** `WeatherBundle.isStale` is computed when the bundle is read. **Plan default:** every `loaded` emission sets `now = clock.now()` and replaces each item's weather with `weather.restampedAt(now)`. A tile then turns "Saved … ago" once a refresh fails, as AC-4.3 needs. The `bloc_test` expectations build items the same way (deterministic with `FakeClock`).
5. **Duplicate notices.** The F4 pattern clears the notice before re-emitting. **Plan default:** a private `_emitNotice(FavoritesNotice n)` emits `copyWith(notice: null)` first **only** when the current notice already equals `n`, then emits `copyWith(notice: n)`. Every other emission sets `notice: null`. This matches the spec's §8 table (single emissions) and still shows a repeated identical notice.
6. **The centred column.** **Plan default:** the scroll view stays full width (so pull to refresh and scrolling work across the whole pane). The column is centred by horizontal padding `max(AppBreakpoints.pagePadding(size), (width - AppBreakpoints.maxContentWidth) / 2)`, not by a `ConstrainedBox` around the list.
7. **One ARB key beyond spec §10.** The merged tile label needs "{label}, {status}" (the ", saved 25 min ago" suffix and "{city}, couldn't load weather"). CLAUDE.md bans string literals in widgets, including semantics labels, and the ARB has no separator key. **Plan default:** a 15th key `favoriteTileStatusSemanticLabel` = EN "{label}, {status}" / HI "{label}, {status}" (both `String`). The status is read as shown ("Saved 25 min ago"), not lower-cased as the spec example writes it, because lower-casing in code breaks Hindi.
8. **Spec defaults Q1–Q21 are assumed accepted** (all non-blocking): `RestoreFavorite` (Q1), `GetCachedWeather` direct (Q2), fetch missing or stale on open (Q3), snackbar only when all fail offline (Q4), "Couldn't load weather" (Q5), `cacheReloaded` on return (Q6), app bar search when not empty (Q7), no page error view (Q8), `age*` keys (Q9), all in parallel (Q10), temperature under the well from 1.6 (Q11), canvas spacing + `tempTile` (Q12, see point 1), `addedAt` backfill (Q13), `tabFavorites` as title (Q14), the counter semantic label (Q15), phone-only goldens (Q16), handle-only drag (Q17), append at the end (Q18), ISO code (Q19), the canvas details (Q20), Hindi under review (Q21). Before building T10–T12, open `FavoritesDark` and `FavoritesInteractDark` on the canvas (Q20).

## File map
| Path | Create / Edit | Purpose |
|---|---|---|
| `lib/core/storage/database/tables/favorites.dart` | Edit | + `sortOrder` column; update the class doc |
| `lib/core/storage/database/app_database.dart` (+ `.g.dart`) | Edit / Regenerated | `schemaVersion` 2, `onUpgrade: stepByStep(from1To2: …)` with the backfill |
| `lib/core/storage/database/app_database.steps.dart` | Generated (make-migrations) | `stepByStep`, `Schema2` |
| `drift_schemas/app_database/drift_schema_v2.json` | Generated | v2 snapshot |
| `test/core/storage/database/app_database/generated/schema.dart`, `schema_v2.dart` | Generated | Migration test helpers |
| `lib/core/storage/database/migrations/.gitkeep` | Delete | Nothing goes there (the steps file sits next to the database) |
| `analysis_options.yaml` | Edit | Exclude `**/*.steps.dart` |
| `test/core/storage/database/app_database/migration_test.dart` | Edit | v1 → v2 upgrade + data test |
| `test/core/storage/database/app_database_test.dart` | Edit | Version 2, `sort_order` column present, default 0 |
| `test/core/storage/database/app_database_open_test.dart` | Edit | `user_version` 2 |
| `lib/features/favorites/domain/entities/favorite_city.dart` (+ `.freezed.dart`) | Create | `FavoriteCity` |
| `lib/features/favorites/domain/repositories/favorites_repository.dart` | Edit | + `watchAll`, `reorder`, `restore`; `add` doc says it appends |
| `lib/features/favorites/domain/usecases/watch_favorites_use_case.dart` | Create | `WatchFavorites` |
| `lib/features/favorites/domain/usecases/reorder_favorites_use_case.dart` | Create | `ReorderFavorites` |
| `lib/features/favorites/domain/usecases/restore_favorite_use_case.dart` | Create | `RestoreFavorite` |
| `lib/features/favorites/domain/usecases/refresh_favorites_weather_use_case.dart` | Create | `RefreshFavoritesWeather` |
| `test/features/favorites/domain/usecases/*_use_case_test.dart` (4 new) | Create | 100 % domain tests |
| `test/helpers/favorites_fixtures.dart` | Create | `mumbai` city, `favorite(City, {sortOrder, addedAt})` |
| `lib/features/favorites/data/datasources/favorites_local_data_source.dart` | Edit | `watchAll`, appending `insert`, `reorder`, `restore` |
| `test/features/favorites/data/datasources/favorites_local_data_source_test.dart` | Edit | New cases |
| `lib/features/favorites/data/mappers/favorite_mapper.dart` | Create | `FavoriteRowToEntity` |
| `test/features/favorites/data/mappers/favorite_mapper_test.dart` | Create | Mapper tests |
| `lib/features/favorites/data/repositories/favorites_repository_impl.dart` | Edit | `watchAll`, `reorder`, `restore` |
| `test/features/favorites/data/repositories/favorites_repository_impl_test.dart` | Edit | New cases |
| `lib/core/l10n/arb/app_en.arb`, `app_hi.arb`, `lib/core/l10n/gen/*` | Edit / Regenerated | 14 new keys (spec §10) + `favoriteTileStatusSemanticLabel` (Open point 7) |
| `test/core/l10n/l10n_test.dart` | Edit | Formatting of the new placeholder and plural keys |
| `lib/core/utils/date_formatter.dart` | Edit | + `DateFormatter.age` |
| `test/core/utils/date_formatter_test.dart` | Edit | `age` cases |
| `lib/app/theme/tokens/app_typography.dart` | Edit | + `AppTextStyles.tempTile` (Open point 1) |
| `test/app/theme/app_theme_test.dart` | Edit | `tempTile` metrics, tabular, fallback |
| `lib/features/favorites/presentation/cubit/favorite_tile_status.dart` | Create | `enum FavoriteTileStatus` |
| `lib/features/favorites/presentation/cubit/favorite_item.dart` (+ `.freezed.dart`) | Create | `FavoriteItem` + `status` getter |
| `lib/features/favorites/presentation/cubit/favorites_state.dart` (+ `.freezed.dart`) | Create | `FavoritesState`, `FavoritesNotice` |
| `lib/features/favorites/presentation/cubit/favorites_cubit.dart` | Create | `FavoritesCubit` |
| `test/features/favorites/presentation/cubit/favorite_item_test.dart` | Create | `status` for all five |
| `test/features/favorites/presentation/cubit/favorites_cubit_test.dart` | Create | `bloc_test` for every §8 row |
| `lib/core/di/injection.config.dart` | Regenerated | New use cases + cubit (expected diff) |
| `test/core/di/injection_test.dart` | Edit | Resolve the 4 new use cases and `FavoritesCubit` |
| `lib/features/favorites/presentation/widgets/favorites_header.dart` | Create | Title + counter |
| `lib/features/favorites/presentation/widgets/favorite_city_tile.dart` | Create | The tile |
| `test/features/favorites/presentation/widgets/favorites_header_test.dart`, `favorite_city_tile_test.dart` | Create | Widget tests |
| `test/goldens/features/favorites/widgets/favorite_city_tile_golden_test.dart` + `goldens/ci/*.png`, `goldens/macos/*.png` | Create | New golden |
| `lib/features/favorites/presentation/pages/favorites_page.dart` | Edit (rewrite body) | The real page; constructor unchanged |
| `test/features/favorites/presentation/pages/favorites_page_test.dart` | Edit (rewrite) | Page tests |
| `.claude/docs/project-overview.md`, `.claude/docs/DESIGN.md` | Edit | Record the F7 decisions |
| `lib/app/router/app_router.dart`, `app_router.gr.dart`, `drift_schema_v1.json`, `lib/features/weather/**`, existing goldens | **Unchanged** | Checked in the gates |

## Packages and codegen
- **No new packages.** Everything is installed and in `tech-stack.md`: `drift` / `drift_dev` (`make-migrations`, `SchemaVerifier`), `bloc`, `flutter_bloc`, `freezed_annotation`, `injectable`, `auto_route`, `flutter_svg` via flutter_gen, `skeletonizer` (through `AppLoader`), `intl`. Tests use `bloc_test`, `mocktail`, `alchemist` and `drift/native.dart`. No `bloc_concurrency` (this is a Cubit; "drop a second pull" is a stored future).
- **Drift order (T1):** edit the table and bump `schemaVersion` → `dart run build_runner build --delete-conflicting-outputs` → `dart run drift_dev make-migrations` → wire `stepByStep` → build_runner again → run `make-migrations` again and expect **no** diff.
- `dart run build_runner build --delete-conflicting-outputs` also after T2 (freezed entity), T3/T5 (injectable), T7 (freezed state) and T8 (injectable cubit).
- `flutter gen-l10n` after T6.
- Goldens: `flutter test --update-goldens test/goldens/features/favorites` **only** for the new golden file (T11). Never run it over the whole `test/goldens` folder.

## Tasks

### T1. Add `favorites.sortOrder` through a Drift v1 → v2 migration  · layer: core storage
- **Files:** `tables/favorites.dart`, `app_database.dart` (+ `.g.dart`), generated `app_database.steps.dart`, `drift_schema_v2.json`, `generated/schema.dart`, `generated/schema_v2.dart`, `analysis_options.yaml`, `migrations/.gitkeep` (delete), `migration_test.dart`, `app_database_test.dart`, `app_database_open_test.dart`.
- **Do:**
  1. `Favorites`: add, after `addedAt`:
     ```dart
     /// Position in the user's list, 0 first (F7). Added in schema v2.
     IntColumn get sortOrder => integer().withDefault(const Constant(0))();
     ```
     Replace the class doc's "`sortOrder` is not here on purpose…" paragraph with: "`sortOrder` arrived in schema v2 (F7). Never edit a released table in place; bump `schemaVersion` and add a migration step instead." No unique key on `sortOrder`.
  2. `AppDatabase.schemaVersion => 2`. Run build_runner, then `dart run drift_dev make-migrations`. Check that it wrote `drift_schemas/app_database/drift_schema_v2.json`, `lib/core/storage/database/app_database.steps.dart`, `test/core/storage/database/app_database/generated/schema_v2.dart` and an updated `generated/schema.dart` (`versions = [1, 2]`). It must not overwrite the existing `migration_test.dart`. If it does, restore it from git and keep the hand-written version.
  3. `analysis_options.yaml`: under `analyzer.exclude`, next to the other generated globs, add `- "**/*.steps.dart"` with the comment `# drift_dev make-migrations step helpers.` If `dart format --set-exit-if-changed lib` flags the steps file, report it rather than hand-edit (it normally carries `// dart format width=80`).
  4. `app_database.dart`: `import 'package:weather_app/core/storage/database/app_database.steps.dart';` and
     ```dart
     @override
     MigrationStrategy get migration => MigrationStrategy(
       onCreate: (m) => m.createAll(),
       onUpgrade: stepByStep(from1To2: _from1To2),
     );

     // Adds sortOrder and numbers existing rows in the order they were saved,
     // so the list a v1 user sees keeps its order (spec AC-9.1). added_at is
     // ISO-8601 UTC text written by Clock, so text order is time order.
     static Future<void> _from1To2(Migrator m, Schema2 schema) async {
       await m.addColumn(schema.favorites, schema.favorites.sortOrder);
       await m.database.customStatement(
         'UPDATE favorites SET sort_order = (SELECT COUNT(*) FROM favorites f2 '
         'WHERE f2.added_at < favorites.added_at OR (f2.added_at = '
         'favorites.added_at AND f2.id < favorites.id))',
       );
     }
     ```
     Remove the "Phase 7 adds …" comment. Keep the class doc's rule about bumping `schemaVersion`. Then delete `lib/core/storage/database/migrations/.gitkeep`.
  5. `app_database_test.dart`: `'is at schema version 2'`. Replace `'has no sortOrder on favorites yet'` with `'adds sort_order to favorites in v2, defaulting to 0'` (columns `[id, name, state, country, lat, lon, added_at, sort_order]`, and a row inserted without `sortOrder` reads 0). `app_database_open_test.dart`: `user_version` 2.
  6. `migration_test.dart`: keep both existing tests (the version list now expects `[1, 2]` through `db.schemaVersion`). Update the header comment. Add a `group('v1 → v2', …)`:
     - `'upgrades the v1 schema to v2'`: `final schema = await verifier.schemaAt(1); final db = AppDatabase(schema.newConnection()); addTearDown(db.close); await verifier.migrateAndValidate(db, 2);`
     - `'numbers existing favourites by addedAt, ties by id, and keeps every column'`: on `schemaAt(1)`, insert raw rows with `schema.rawDatabase.execute('INSERT INTO favorites (id, name, state, country, lat, lon, added_at) VALUES (?, ?, ?, ?, ?, ?, ?)', [...])`. Use raw SQL, so the test doesn't depend on whether `schema_v1.dart` has data classes. Insert ids 1, 2, 3 and 4 with `added_at` values `'2026-12-03T06:00:00.000Z'` (id 1), `'2026-12-01T06:00:00.000Z'` (id 2), `'2026-12-03T06:00:00.000Z'` (id 3, ties id 1) and `'2026-12-02T06:00:00.000Z'` (id 4), one with a NULL `state`. Open `AppDatabase(schema.newConnection())`, run `migrateAndValidate(db, 2)`, then `select(favorites)` ordered by `id`. Expect `sortOrder` `[2, 0, 3, 1]` and unchanged name, state, country, lat, lon and `addedAt` (UTC).
     - `'leaves cached_weather and recent_searches rows untouched'`: insert one raw row in each before the upgrade, then compare every column after.
     - `'upgrades an empty favourites table'`: no rows; `migrateAndValidate` passes and `count()` is 0.
- **Tests:** the cases above, plus the existing `'creates exactly the latest snapshot on a fresh install…'` now validates v2 (AC-9.2).
- **Covers:** AC-9.1, AC-9.2, AC-9.3, AC-7.3 (persistence column)
- **Done when:** `flutter test test/core/storage` passes; `dart run drift_dev make-migrations` run a second time produces no diff; `flutter analyze` shows 0 issues; `git diff --stat drift_schemas/app_database/drift_schema_v1.json` is empty.
- [x] done

### T2. Add `FavoriteCity`, extend the contract, add `WatchFavorites`, `ReorderFavorites`, `RestoreFavorite`  · layer: domain
- **Files:** `domain/entities/favorite_city.dart` (+ `.freezed.dart`), `domain/repositories/favorites_repository.dart`, `domain/usecases/watch_favorites_use_case.dart`, `reorder_favorites_use_case.dart`, `restore_favorite_use_case.dart`, `test/helpers/favorites_fixtures.dart`, three new test files under `test/features/favorites/domain/usecases/`.
- **Do:**
  - `@freezed abstract class FavoriteCity with _$FavoriteCity { const factory({required City city, required int sortOrder, required DateTime addedAt}) = _FavoriteCity; }`. Doc: "A saved city and its place in the user's list. Identity is `city.lat` / `city.lon`." Field docs: `addedAt` is UTC. Pure Dart: imports only `freezed_annotation` and location's `City`. Use the codebase's `const factory(` / `new` constructor syntax as `City` does.
  - Contract: add the three methods with the doc comments from spec §6 verbatim (`watchAll`, `reorder(List<City> ordered)`, `restore(FavoriteCity favorite)`). Change `add`'s doc to "Saves [city] at the end of the list (sortOrder = the highest + 1). Saving a city that is already saved succeeds and writes nothing." Change the class doc to "Saved cities (F4 star, F7 list)." (drop "F7 extends it").
  - `WatchFavorites` (`@injectable`, `const new(this._repository)`): `/// Emits the saved cities in the user's order, now and on every change.` `Stream<List<FavoriteCity>> call() => _repository.watchAll();`.
  - `ReorderFavorites` (`@injectable`): `Future<Result<void>> call(List<City> ordered) => _repository.reorder(ordered);`.
  - `RestoreFavorite` (`@injectable`): doc "Puts back a favourite removed moments ago (Undo), at its old place and with its old `addedAt`, unless the maximum is saved (D6)." `Future<Result<AddFavoriteOutcome>> call(FavoriteCity favorite)`: the same shape as `AddFavorite.call`. `switch (await _repository.count())`: `Err` → `Result<AddFavoriteOutcome>.err(failure)`; `Success(:final value) when value >= AddFavorite.maxFavorites` → `Success(limitReached)`; `Success()` → break; then `switch (await _repository.restore(favorite))` → `Success(added)` / `Err`. No `try/catch`.
  - `test/helpers/favorites_fixtures.dart`: `const mumbai = City(name: 'Mumbai', state: 'Maharashtra', country: 'IN', lat: 19.0785451, lon: 72.878176);` and `FavoriteCity favorite(City city, {int sortOrder = 0, DateTime? addedAt}) => FavoriteCity(city: city, sortOrder: sortOrder, addedAt: addedAt ?? DateTime.utc(2026, 12, 3, 6));`.
- **Tests:**
  - `watch_favorites_use_case_test.dart`: `'emits what the repository watchAll emits'`.
  - `reorder_favorites_use_case_test.dart`: `'passes the cities to reorder and returns its result'` (`Success` and `Err(CacheFailure)`).
  - `restore_favorite_use_case_test.dart`: `'restores and returns added under the limit'`; `'returns limitReached at 10 and writes nothing'` (`verifyNever(restore)`); `'returns limitReached above 10'` (11 rows); `'returns the count failure and writes nothing'`; `'returns the restore failure'`.
- **Covers:** AC-6.3, AC-6.5 (limit), AC-7.2 (contract), AC-1.5 (stream contract)
- **Done when:** build_runner clean; `flutter test test/features/favorites/domain` passes; 100 % on the new domain files.
- [x] done

### T3. Add `RefreshFavoritesWeather`  · layer: domain
- **Files:** `domain/usecases/refresh_favorites_weather_use_case.dart`, `test/features/favorites/domain/usecases/refresh_favorites_weather_use_case_test.dart`.
- **Do:** `@injectable class RefreshFavoritesWeather { const new(this._fetchWeather); final FetchWeather _fetchWeather; … }`, importing weather's **domain** `FetchWeather` and `WeatherBundle` (domain → domain is allowed; add a one-line comment saying so). Doc: "Fetches fresh weather for every favourite at once. Each city's outcome is its own `Result`, so one failure never hides the others. At most 10 cities (D6), so a full refresh stays within the free-plan quota."
  ```dart
  Future<Map<City, Result<WeatherBundle>>> call(List<City> cities) async {
    final unique = LinkedHashSet<City>.of(cities).toList(); // input order, duplicates once
    final results = await Future.wait([for (final c in unique) _fetchWeather(c)]);
    return LinkedHashMap.fromIterables(unique, results);
  }
  ```
  An empty list returns `{}` with no calls (this follows from the code; also test it). `FetchWeather` never throws (it returns `Result`), so nothing else is needed.
- **Tests:** `'returns an empty map and fetches nothing for no cities'`; `'returns one result per city in input order'` (keys `[pune, mumbai, london]`); `'keeps successes and failures side by side'` (one `Err(NetworkFailure)`, one `Err(ServerFailure)`, one `Success`); `'starts every fetch before the first one completes'` (each `FetchWeather` mock returns a `Completer.future`, verify all three called, then complete them in reverse order and await); `'fetches a duplicated city once'` (`verify(...).called(1)`).
- **Covers:** AC-4.1, AC-4.2, AC-5.1 (domain side)
- **Done when:** `flutter test test/features/favorites/domain` passes; 100 % line coverage on the file.
- [x] done

### T4. Extend `FavoritesLocalDataSource`  · layer: data
- **Files:** `data/datasources/favorites_local_data_source.dart`, `test/features/favorites/data/datasources/favorites_local_data_source_test.dart`.
- **Do:**
  - `Stream<List<FavoriteRow>> watchAll()`: `(_db.select(_db.favorites)..orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.asc(t.addedAt), (t) => OrderingTerm.asc(t.id)])).watch()`. Doc: errors aren't wrapped; the repository handles them.
  - `insert(...)`: keep the signature. Inside `_guard('save', () => _db.transaction(() async { … }))`: read `max(sort_order)` with `selectOnly(..)..addColumns([_db.favorites.sortOrder.max()])`, `next = (max ?? -1) + 1`, then the existing `insertOrIgnore` with `sortOrder: Value(next)`. A duplicate is still ignored, and the existing rows keep their order.
  - `Future<void> reorder(List<({double lat, double lon})> ordered)`: `_guard('reorder', () => _db.transaction(() async { … }))`. Read all rows in `watchAll`'s order (`get()`). Build the new order: the listed rows that exist, in the given order (skip unknown pairs and repeats), then every unlisted row in its current order. Write `sortOrder = index` with `(update(favorites)..where(lat & lon)).write(FavoritesCompanion(sortOrder: Value(i)))` for each row whose value changes. Doc: "Cities not saved are ignored; saved cities missing from [ordered] keep their relative order after it."
  - `Future<void> restore({required String name, required String country, required double lat, required double lon, required DateTime addedAt, required int sortOrder, String? state})`: `_guard('restore', () => _db.transaction(() async { … }))`. If a row with `(lat, lon)` exists, return. Otherwise run `customUpdate('UPDATE favorites SET sort_order = sort_order + 1 WHERE sort_order >= ?', variables: [Variable.withInt(sortOrder)], updates: {_db.favorites})`, then insert with the given `addedAt` and `sortOrder`.
  - Update the class doc: it now also keeps the user's order.
- **Tests (in-memory, new):** `'watchAll emits rows by sortOrder, then addedAt, then id'` (insert rows directly with chosen `sortOrder` / `addedAt`); `'watchAll emits again after an insert, a delete and a reorder'`; `'insert appends: sortOrder 0, 1, 2'`; `'insert after a delete still uses the highest sortOrder + 1'`; `'inserting the same lat/lon twice keeps one row and its sortOrder'`; `'reorder writes 0…n-1 in the given order'`; `'reorder ignores cities that are not saved'`; `'reorder puts unlisted cities after the listed ones, in their old order'`; `'restore shifts rows at or after the position and inserts with the given sortOrder and addedAt'`; `'restore of a saved city writes nothing'`; `'reorder, restore and insert throw CacheException when the table is broken'` (reuse the existing broken-table setup). Existing tests stay green.
- **Covers:** AC-1.1 (order), AC-6.3, AC-7.2, AC-7.3, AC-6.2 (delete unchanged)
- **Done when:** `flutter test test/features/favorites/data` passes.
- [x] done

### T5. Add the mapper and extend `FavoritesRepositoryImpl`  · layer: data
- **Files:** `data/mappers/favorite_mapper.dart`, `data/repositories/favorites_repository_impl.dart`, `test/features/favorites/data/mappers/favorite_mapper_test.dart`, `test/features/favorites/data/repositories/favorites_repository_impl_test.dart`, `lib/core/di/injection.config.dart` (regenerated), `test/core/di/injection_test.dart`.
- **Do:**
  - Mapper: `/// Maps a stored favourite to the domain.` `extension FavoriteRowToEntity on FavoriteRow { FavoriteCity toEntity() => FavoriteCity(city: City(name: name, state: state, country: country, lat: lat, lon: lon), sortOrder: sortOrder, addedAt: addedAt.toUtc()); }`.
  - Repository: `watchAll() => _local.watchAll().map((rows) => [for (final r in rows) r.toEntity()]).handleError(_logStreamError, test: _isException);`. `reorder(ordered) => guardResult<void>(() => _local.reorder([for (final c in ordered) (lat: c.lat, lon: c.lon)]));`. `restore(f) => guardResult<void>(() => _local.restore(name: f.city.name, state: f.city.state, country: f.city.country, lat: f.city.lat, lon: f.city.lon, addedAt: f.addedAt, sortOrder: f.sortOrder));`. `add` is unchanged (`addedAt: _clock.now()`).
  - Run build_runner (new `@injectable` use cases from T2/T3 land in `injection.config.dart`).
  - `injection_test.dart`: in the F4 group, rename it to `'F4 and F7 favourites dependencies'` (or add a sibling group with the same setUp/tearDown) and add `'resolve the F7 favourites use cases'`: `WatchFavorites`, `ReorderFavorites`, `RestoreFavorite`, `RefreshFavoritesWeather`. The `FavoritesCubit` check comes in T8.
- **Tests:** mapper: `'maps every field'`, `'keeps a null state'`, `'returns addedAt in UTC'`. Repository: `'watchAll maps rows to FavoriteCity in order'`; `'watchAll logs a stream exception and keeps the stream alive'`; `'reorder passes the coordinates in order'`; `'reorder and restore return CacheFailure on CacheException'`; `'restore writes the original addedAt and sortOrder, not the clock'` (set `clock.time` to a different value and verify `addedAt: favorite.addedAt`). The F4 tests stay green.
- **Covers:** AC-1.1, AC-1.5, AC-6.3, AC-7.2, AC-7.4 (failure mapping)
- **Done when:** build_runner clean; `flutter test test/features/favorites/data test/core/di` passes.
- [x] done

### T6. Add the ARB keys, `DateFormatter.age` and `AppTextStyles.tempTile`  · layer: core
- **Files:** `lib/core/l10n/arb/app_en.arb`, `app_hi.arb`, `lib/core/l10n/gen/*` (regenerated), `test/core/l10n/l10n_test.dart`, `lib/core/utils/date_formatter.dart`, `test/core/utils/date_formatter_test.dart`, `lib/app/theme/tokens/app_typography.dart`, `test/app/theme/app_theme_test.dart`.
- **Do:**
  - Add the 14 keys from spec §10 exactly (EN and HI text as in the table): `favoritesEmptyTitle`, `favoritesEmptyBody`, `favoritesCountSemanticLabel`, `favoriteSubtitle`, `favoriteTileSemanticLabel`, `favoriteLoadingSemanticLabel`, `favoriteLoadFailed`, `favoriteSavedAgo`, `favoriteRefreshFailed`, `ageMinutes`, `ageHours`, `ageDays`, `remove`, `reorderCity`. Also add `favoriteTileStatusSemanticLabel` = "{label}, {status}" in en and hi (Open point 7; description: "Screen reader label for a favourite tile followed by its status line."). Each gets an `@key` with a `description` and typed `placeholders` with `example`s: `count`, `max`, `minutes`, `hours` and `days` are `int`; `country`, `condition`, `city`, `temp` and `age` are `String`. Put them in a block after the existing favourites keys. In `app_hi.arb`, mark the new Hindi strings for native review in the way earlier phases did (check how F6 marked them and copy that).
  - Run `flutter gen-l10n`. Named parameters are on (`use-named-parameters: true`), so calls look like `l10n.ageMinutes(minutes: 25)`.
  - `DateFormatter.age({required DateTime fetchedAt, required DateTime now, required AppLocalizations l10n})`: doc "How long ago [fetchedAt] was, as a short phrase ("25 min ago") for status lines. Under a minute, or a clock behind [fetchedAt], reads as 1 min." Body: `final age = now.difference(fetchedAt); return switch (age) { Duration(inMinutes: < 60) => l10n.ageMinutes(minutes: max(1, age.inMinutes)), Duration(inHours: < 24) => l10n.ageHours(hours: age.inHours), _ => l10n.ageDays(days: age.inDays) };`. A negative duration has `inMinutes < 60`, so it falls into the first branch and reads 1 min. Import `dart:math` `max`.
  - `AppTextStyles.tempTile` (Open point 1): `/// \`temp-tile\`, Anek 28/32 500, -0.25: the favourite tile temperature. Tabular figures.` with `fontFamily: FontFamily.anekLatin`, `fontFamilyFallback`, `fontSize: 28`, `height: 32 / 28`, `w500`, `letterSpacing: -0.25`, `fontFeatures: _tabular`. Change `tempLarge`'s doc to drop the favourite tile if it mentions it (it currently says "tablet secondary temps, large numerals", which is fine).
- **Tests:** `date_formatter_test.dart` group `'age'`: `'reads 1 min for 0 and 1 minute'`, `'reads 25 and 59 min'`, `'reads 1, 3 and 23 h'`, `'reads 1 day and 3 days'`, `'reads 1 min when fetchedAt is in the future'`, `'formats in Hindi'`. `l10n_test.dart`: `favoriteSubtitle(country: 'IN', condition: 'Rain')` → `'IN · Rain'`; `favoriteTileSemanticLabel(...)` → `'Mumbai, IN, 26 degrees, Rain'`; `favoritesCountSemanticLabel(count: 5, max: 10)` → `'5 of 10 cities saved'`; `ageDays(days: 1)` / `(days: 3)` plural in en and hi; `favoriteRefreshFailed(age: '3 h ago')`. `app_theme_test.dart`: extend the existing temperature-styles loop to include `tempTile`, and expect `fontSize` 28 and `height` 32/28. `arb_test.dart` passes unchanged.
- **Covers:** AC-2.3, AC-4.3, AC-4.4, AC-5.2, AC-5.3, AC-6.1, AC-6.7, AC-7.5, AC-8.1 (copy); AC-1.2 (type)
- **Done when:** `flutter gen-l10n` clean; `flutter test test/core/l10n test/core/utils test/app/theme` passes.
- [x] done

### T7. Add `FavoriteTileStatus`, `FavoriteItem`, `FavoritesState` and `FavoritesNotice`  · layer: presentation (state)
- **Files:** `presentation/cubit/favorite_tile_status.dart`, `favorite_item.dart` (+ `.freezed.dart`), `favorites_state.dart` (+ `.freezed.dart`), `test/features/favorites/presentation/cubit/favorite_item_test.dart`.
- **Do:**
  - `/// What a favourite tile shows besides the city name.` `enum FavoriteTileStatus { fresh, stale, refreshFailed, loading, unavailable }`, with a one-line doc per value.
  - `@freezed abstract class FavoriteItem with _$FavoriteItem { const factory({required FavoriteCity favorite, WeatherBundle? weather, @Default(false) bool isLoading, Failure? refreshFailure}) = _FavoriteItem; const new _(); FavoriteTileStatus get status => …; }`. Implement `status` as an exhaustive `switch` on a record, with no default fallback:
    ```dart
    FavoriteTileStatus get status => switch ((weather, refreshFailure)) {
      (null, _) => isLoading ? FavoriteTileStatus.loading : FavoriteTileStatus.unavailable,
      // A network failure doesn't mark the tile: the stale line (or the
      // offline snackbar) already says so (spec §8).
      (WeatherBundle(:final isStale), NetworkFailure() || null) =>
        isStale ? FavoriteTileStatus.stale : FavoriteTileStatus.fresh,
      (WeatherBundle(), _?) => FavoriteTileStatus.refreshFailed,
    };
    ```
  - `favorites_state.dart`: `FavoritesNotice` (`@freezed sealed`): `removed(FavoriteCity favorite)` = `FavoriteRemovedNotice`, `offline()` = `FavoritesOfflineNotice`, `limitReached()` = `FavoritesLimitReachedNotice`, `failed(Failure failure)` = `FavoritesFailedNotice`. `FavoritesState` (`@freezed sealed`): `loading()` = `FavoritesLoading`; `loaded({required List<FavoriteItem> items, required DateTime now, @Default(false) bool isRefreshing, FavoritesNotice? notice})` = `FavoritesLoaded`. Doc every field as spec §8 does.
- **Tests:** `favorite_item_test.dart`: `'is loading with no weather while loading'`, `'is unavailable with no weather when not loading'`, `'is refreshFailed when a non-network refresh failed'`, `'is stale for stale weather with no failure or a network failure'`, `'is fresh for fresh weather, also after a network failure'`.
- **Covers:** AC-4.3, AC-4.4, AC-4.5, AC-5.2, AC-5.3 (status logic)
- **Done when:** build_runner clean; `flutter test test/features/favorites/presentation/cubit/favorite_item_test.dart` passes.
- [x] done

### T8. Build `FavoritesCubit`  · layer: presentation (cubit)
- **Files:** `presentation/cubit/favorites_cubit.dart`, `test/features/favorites/presentation/cubit/favorites_cubit_test.dart`, `lib/core/di/injection.config.dart` (regenerated), `test/core/di/injection_test.dart`.
- **Do:** `@injectable class FavoritesCubit extends Cubit<FavoritesState>`, `new(this._watchFavorites, this._getCachedWeather, this._refreshWeather, this._removeFavorite, this._restoreFavorite, this._reorderFavorites, this._clock) : super(const FavoritesState.loading());`. Use cases and `Clock` only. Class doc: "Drives the Favourites tab: follows the saved cities in Drift (D1 cache first), refreshes their weather, and removes (with Undo) and reorders them."
  - Private fields: `StreamSubscription<void>? _subscription`; `List<FavoriteCity> _saved = const []` (the last stream list, in database order); `final _pendingRemovals = <(double, double)>{}`; `final _removed = <(double, double), FavoriteItem>{}` (the last removed item, kept for Undo's weather; clear it when the next removal starts); `bool _reorderPending = false`; `List<FavoriteCity>? _deferred`; `bool _openRefreshDone = false`; `Future<void>? _refreshing`. Helper `static (double, double) _key(City c) => (c.lat, c.lon);`.
  - `void start()`: `_subscription = _watchFavorites().asyncMap(_withCachedWeather).listen(_onList);`. `asyncMap` handles one list at a time, in order (risk 3). `_withCachedWeather(List<FavoriteCity> list)` returns the list plus a map of newly read bundles. For each city whose key is not in the current `loaded` items and not in `_removed`, call `_getCachedWeather(Coordinates(lat:, lon:))` **in parallel** (`Future.wait`). `Success(value)` → value (may be null); `Err` → null (the repository logs it).
  - `_onList(...)`: `_saved = list`. If `_reorderPending`, store `_deferred = list` and return. Build the items in stream order, skipping `_pendingRemovals`. Reuse the current item for a known key (weather, flags; update `favorite` to the new `FavoriteCity` so `sortOrder` stays current). Use `_removed[key]`'s weather for an Undo'd city, else the freshly read bundle. On the **first** list (`!_openRefreshDone`): collect cities with `weather == null || weather.isStale`, mark those with no weather `isLoading: true`, set `_openRefreshDone = true`, emit, then `unawaited(_refresh(those, all: false))`. On later lists: new items with no weather → `isLoading: true`, emit, `unawaited(_refresh(those, all: false))`. Every emit goes through `_emitLoaded(items, {isRefreshing, notice})`, which sets `now: _clock.now()` and restamps weather (Open point 4).
  - `Future<void> refreshAll()`: `if (_refreshing case final running?) return running;` Read the current `FavoritesLoaded` with a `switch` (loading → return). With no items, return (no emission, no call). Else `_refreshing = _refresh(cities, all: true).whenComplete(() => _refreshing = null); return _refreshing!;`.
  - `_refresh(List<City> cities, {required bool all})`: if `all`, emit `isRefreshing: true, notice: null` first. `final results = await _refreshWeather(cities); if (isClosed) return;`. Apply against the **current** state, matched by key (results for removed cities are dropped). `Success(value)` → `weather: value, refreshFailure: null, isLoading: false`; `Err(failure)` → keep the weather, `refreshFailure: failure, isLoading: false`. Notice: `all && results.isNotEmpty && results.values.every((r) => r case Err(failure: NetworkFailure()))` → `offline()`, else null. Emit with `isRefreshing: false`.
  - `Future<void> cacheReloaded()`: from `loaded`, re-read `GetCachedWeather` for every item in parallel. On `Success(non-null)`, replace the weather. On a miss or `Err`, keep the old weather. Emit with a new `now`. No network.
  - `Future<void> remove(FavoriteCity f)`: from `loaded`, `_removed..clear()..[key] = <the item>`, add the key to `_pendingRemovals`, and **synchronously** emit the items without it (`notice: null`). Then `switch (await _removeFavorite(f.city))`: `Success` → `_emitNotice(FavoritesNotice.removed(f))`; `Err(:final failure)` → put the item back at its old index (clamped), then emit with `notice: failed(failure)` (use `_emitNotice`). Finally `_pendingRemovals.remove(key)`. Guard on `isClosed` after the await.
  - `Future<void> undoRemove(FavoriteCity f)`: `switch (await _restoreFavorite(f))`: `Success(value: AddFavoriteOutcome.added)` → nothing (the stream brings it back and `_onList` reuses `_removed`'s weather, so no cache read); `Success(value: AddFavoriteOutcome.limitReached)` → `_emitNotice(limitReached())`; `Err(:final failure)` → `_emitNotice(failed(failure))`.
  - `Future<void> reorder(int oldIndex, int newIndex)`: from `loaded`. Flutter convention: `if (newIndex > oldIndex) newIndex -= 1;` If equal, return (no emit, no call). Move the item, set `_reorderPending = true`, and emit the moved list **synchronously**. Then `switch (await _reorderFavorites([for (final i in moved) i.favorite.city]))`: `Success` → `_reorderPending = false`; apply `_deferred` if set (through `_onList`'s item-building, with no new cache reads expected). `Err(:final failure)` → `_reorderPending = false`; rebuild the items in `_deferred ?? _saved` order (keeping weather), and emit with `notice: failed(failure)`. Clear `_deferred`.
  - `_emitNotice(FavoritesNotice n)`: Open point 5. `close()`: cancel `_subscription`, then `super.close()`.
  - All `Result` handling uses exhaustive `switch`. No `try/catch`, no `is` chains, no `getIt`.
  - Run build_runner. `injection_test.dart`: `'build a new FavoritesCubit each time, starting loading'` (two `getIt<FavoritesCubit>()` are not `same`; `state` is `FavoritesState.loading()`; close both).
- **Tests (`bloc_test`, mocktail mocks for each use case, `FakeClock(DateTime.utc(2026, 12, 3, 6))`, a `StreamController<List<FavoriteCity>>` for `WatchFavorites`, `bundle()` from `weather_fixtures.dart` copied per city with `copyWith(city:, fetchedAt:, isStale:)`; `registerFallbackValue` for `City`, `Coordinates`, `FavoriteCity`).** One `blocTest` per spec §8 row, each named by behaviour:
  - `start`: `'emits loaded([]) for no favourites and refreshes nothing'`; `'emits fresh cached favourites once and refreshes nothing'`; `'emits [loaded(stale, loading), loaded(fresh, fresh)] and refreshes only stale or missing favourites on start'` (verify `RefreshFavoritesWeather([A, B])`); `'marks a favourite unavailable when its fetch on open fails'`; `'reads the cache only for a favourite added later'` (verify `GetCachedWeather` called once for C); `'reorders items from the stream without reading the cache again'`; `'fetches a favourite added later that has no cached weather'`; `'treats a cache read failure as no cache'`.
  - `refreshAll`: `'emits [refreshing, refreshed] when every fetch succeeds'`; `'keeps cached weather and notices offline when every fetch fails with NetworkFailure'`; `'marks only the city whose fetch failed with ServerFailure, with no notice'`; `'marks failed cities without an offline notice when some succeed'` (AC-4.5); `'drops a second refreshAll while one is running'` (completer; `RefreshFavoritesWeather` called once; both futures complete together); `'does nothing for an empty list'`; `'drops results for a city removed while refreshing'`.
  - `remove`: `'hides the favourite at once, then notices removed'`; `'puts the favourite back and notices failed when RemoveFavorite fails'`; `'keeps a dismissed favourite hidden while its removal is being written'` (stream emits A during the pending remove).
  - `undoRemove`: `'restores a removed favourite through RestoreFavorite on undo'` (then the stream emits A again; A has its old weather; `GetCachedWeather` not called for A); `'notices limitReached when the limit was reached meanwhile'`; `'notices failed when RestoreFavorite fails'`; `'shows a repeated identical notice again'` (Open point 5).
  - `reorder`: `'emits the moved list and saves it through ReorderFavorites'` (`reorder(0, 2)` → `[B, A, C]`); `'writes nothing when dropped at the same index'`; `'snaps back to the saved order when ReorderFavorites fails'`; `'applies a stream value that arrived during the write after it settles'`.
  - `cacheReloaded`: `'re-reads the cache and updates now'`.
  - `close`: `'cancels the favourites subscription'` (`controller.hasListener` is false after `close`).
- **Covers:** AC-1.1, AC-1.3, AC-1.5, AC-3.2, AC-4.1–4.5, AC-5.1, AC-5.3, AC-6.2–6.6, AC-7.2, AC-7.4, AC-7.6
- **Done when:** build_runner clean; `flutter test test/features/favorites/presentation/cubit test/core/di` passes; cubit line coverage ≥ 90 % (`flutter test --coverage test/features/favorites` and check `lcov`).
- [x] done

### T9. Build `FavoritesHeader`  · layer: presentation (widget)
- **Files:** `presentation/widgets/favorites_header.dart`, `test/features/favorites/presentation/widgets/favorites_header_test.dart`.
- **Do:** `class FavoritesHeader extends StatelessWidget { const new({required this.max, this.count, super.key}); final int? count; final int max; }`. Doc: "The Favourites title and the "5 of 10" counter (DESIGN.md §5.4). [count] is null while loading." Padding `EdgeInsets.only(top: AppSpacing.s2, bottom: AppSpacing.s4)` (the page adds the horizontal padding). The layout is a `Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.end, spacing: AppSpacing.s2, runSpacing: AppSpacing.s1)` (or the `Flexible` pair `SectionHeader` uses, whichever keeps the counter on the title's baseline row at 1.0). Its two children: `Semantics(header: true, child: Text(l10n.tabFavorites, style: context.text.headlineSmall))`, and, when `count != null`, `_Counter`. `_Counter` is `Semantics(label: l10n.favoritesCountSemanticLabel(count:, max:), excludeSemantics: true, child: Row(mainAxisSize: min, children: [if (full) Icon(Icons.info_outline_rounded, size: _iconSize, color: warning), if (full) SizedBox(width: AppSpacing.s1), Text(l10n.favoritesCount(count:, max:), style: context.text.bodySmall?.copyWith(fontWeight: FontWeight.w600, color: full ? context.colors.warning : scheme.onSurfaceVariant))]))` with `full = count >= max`. Add `static const double _iconSize = 14;` with a comment: "Canvas `FavoritesFull`; text and colour carry the state, so the icon is decorative."
- **Tests:** `'shows the title as a header'`; `'shows "5 of 10" in ink-muted with no icon'`; `'shows "10 of 10" in warning with the info icon'`; `'is warning above the limit ("11 of 10")'`; `'reads "5 of 10 cities saved" to screen readers'`; `'shows no counter while loading'`; `'wraps the counter under the title at text scale 2.0 on 320 wide without overflow'`; `'shows Hindi copy'`.
- **Covers:** AC-2.1, AC-2.2, AC-2.3, AC-8.1 (counter at 0), AC-10.2
- **Done when:** `flutter test test/features/favorites/presentation/widgets/favorites_header_test.dart` passes.
- [x] done

### T10. Build `FavoriteCityTile`  · layer: presentation (widget)
- **Files:** `presentation/widgets/favorite_city_tile.dart`, `test/features/favorites/presentation/widgets/favorite_city_tile_test.dart`.
- **Do:** constructor exactly as spec §5: `const new({required this.city, required this.weather, required this.units, required this.now, required this.status, required this.index, required this.onTap, required this.onRemove, super.key})`, with `WeatherBundle? weather`, `Units units`, `DateTime now`, `FavoriteTileStatus status`, `int index`. Static consts with *why* comments: `minHeight = 80`, `wellSize = 44`, `iconSize = 32`, `tempMinWidth = AppSpacing.s12` (48), `statusIconSize = 14`, `stackedTextScale = 1.6` (the hero's 1.6 rule, spec Q11).
  - Structure (private widget classes, no helper methods that return widgets):
    `Material(color: scheme.surfaceContainerLowest /* surface */, shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd, side: BorderSide(color: scheme.outlineVariant)), clipBehavior: Clip.antiAlias, child: InkWell(onTap: onTap, excludeFromSemantics: true, child: ConstrainedBox(constraints: BoxConstraints(minHeight: minHeight), child: Padding(padding: EdgeInsetsDirectional.only(start: AppSpacing.s1, end: AppSpacing.s4, top: AppSpacing.s3, bottom: AppSpacing.s3), child: Row(children: [_Handle(...), SizedBox(width: AppSpacing.s1), Expanded(child: _Body(...))])))))`.
    - `_Handle`: `Semantics(label: l10n.reorderCity(city: city.name), child: ReorderableDragStartListener(index: index, child: SizedBox.square(dimension: AppSpacing.s12, child: Icon(Icons.drag_indicator_rounded, color: context.colors.inkFaint))))`. The icon is 24 from the theme.
    - `_Body`: `Semantics(button: true, onTap: onTap, label: <merged label>, customSemanticsActions: {CustomSemanticsAction(label: l10n.remove): onRemove}, excludeSemantics: true, child: …)` (Open point 2). Inside: below `stackedTextScale`, a `Row(crossAxisAlignment: center)` of `Expanded(_NameAndLine)`, `SizedBox(width: AppSpacing.s3)`, `_Well`, `SizedBox(width: AppSpacing.s3)`, `_Temp`. At or above it, a `Row` of `Expanded(_NameAndLine)` + `Column(crossAxisAlignment: end, [_Well, SizedBox(height: AppSpacing.s1), _Temp])`.
    - `_NameAndLine`: a `Column(crossAxisAlignment: start, mainAxisSize: min)` with the name `Text(city.name, style: titleMedium, maxLines: 2, overflow: ellipsis)` and directly under it (no gap; `title` 24 + `body` 20 line heights do the spacing, as on the canvas) the line chosen by `status`: `fresh` → `Text(l10n.favoriteSubtitle(country: city.country, condition: ConditionLabel.of(code, l10n)), style: bodyMedium muted)`; `stale` / `refreshFailed` → `_StatusLine(text)`: `Row(crossAxisAlignment: start, [Icon(Icons.schedule_rounded, size: statusIconSize, color: warning), SizedBox(width: AppSpacing.s1), Flexible(Text(text, style: bodySmall w600 warning))])`, with text `l10n.favoriteSavedAgo(age: DateFormatter.age(...))` or `l10n.favoriteRefreshFailed(age: …)`; `loading` → an `AppLoader(child: Text(<placeholder subtitle from WeatherBundle.placeholder()>))` bone; `unavailable` → `Text(l10n.favoriteLoadFailed, style: bodyMedium muted)`.
    - `_Well`: `SizedBox.square(dimension: wellSize)` `DecoratedBox(color: weather == null ? scheme.surfaceContainer /* surface-2 */ : context.conditions.of(ConditionTintMapper.keyFor(code: c.code, isDay: c.isDay)).container, borderRadius: AppRadius.borderSm)`, centring `WeatherIconMapper.iconFor(code:, isDay:).svg(width: iconSize, height: iconSize, excludeFromSemantics: true)` when there is weather. `loading` → an empty `surface-2` well (no bone needed; spec AC-5.2).
    - `_Temp`: `ConstrainedBox(minWidth: tempMinWidth)` `Text(l10n.degreesValue(value: UnitFormatter(units: units, locale: l10n.localeName).temperature(weather.current.temp)), style: AppTextStyles.tempTile.copyWith(color: scheme.onSurface), textAlign: TextAlign.end)`; `loading` → `AppLoader(child: Text(l10n.degreesValue(value: '28'), style: tempTile))` bone; `unavailable` → `SizedBox.shrink()`.
  - Merged label, built in one private top-level function `String _semanticLabel(...)` (a function that returns a `String` is fine; only widget-returning helpers are banned). By status: `fresh` → `favoriteTileSemanticLabel(city: city.name, country: city.country, temp: <formatted temp>, condition: ConditionLabel.of(code, l10n))`. `stale` / `refreshFailed` → `favoriteTileStatusSemanticLabel(label: <the fresh label>, status: <the visible status line>)`. `loading` → `favoriteLoadingSemanticLabel(city: city.name)`. `unavailable` → `favoriteTileStatusSemanticLabel(label: city.name, status: l10n.favoriteLoadFailed)`. Don't write a `', '` literal or lower-case the status (Open point 7).
  - No coloured stripes; tint only in the well; every value from tokens; `const` constructors.
- **Tests:** `'shows the name, "IN · Rain", the rain icon and "26°"'` (fixture bundle with code 501, temp 26.4); `'fills the well with the condition container tint'` (compare the `DecoratedBox` colour to `context.conditions.of(ConditionTintKey.rain).container`); `'shows the clear-night tint at night'`; `'shows °F values when units are imperial'` (26 °C → "79°"); `'shows "Saved 25 min ago" in warning when stale'`; `'shows "Couldn\'t refresh · saved 3 h ago" when the refresh failed'`; `'shows bones and an empty well while loading, and keeps the name'`; `'shows "Couldn\'t load weather", an empty surface-2 well and no temperature when unavailable'`; `'reads one merged label per status'` (fresh, stale, refresh failed, loading "Sydney, loading weather", unavailable); `'calls onTap when tapped'`; `'calls onRemove from the Remove semantics action'` (`tester.semantics.performAction` / `SemanticsTester`); `'labels the handle "Reorder Mumbai" with a 48 hit area'`; `'puts the temperature under the well from text scale 1.6'`; `'does not overflow at text scale 2.0 on 320 wide'` (long name "Thiruvananthapuram Municipal Corporation"); `'renders in the dark theme'`; `'shows Hindi copy'`. Use `pumpApp(…, disableAnimations: true)` where bones show.
- **Covers:** AC-1.2, AC-1.4, AC-4.3, AC-4.4, AC-5.2, AC-5.3, AC-6.7, AC-7.5 (handle label), AC-10.2, AC-10.3
- **Done when:** `flutter test test/features/favorites/presentation/widgets` passes.
- [x] done

### T11. Add the `FavoriteCityTile` golden  · layer: presentation (golden)
- **Files:** `test/goldens/features/favorites/widgets/favorite_city_tile_golden_test.dart`, `test/goldens/features/favorites/widgets/goldens/ci/favorite_city_tile_{light,dark}{,_scale2}.png`, the same under `goldens/macos/`.
- **Do:** copy the `hourly_tile_golden_test.dart` shape (synchronous `main`, `unawaited(goldenTest(...))`, `GoldenFrame`, a `frame()` helper with `Padding(AppSpacing.s4)`). For each theme (`light`, `dark`) × scale (`1.0`, `2.0`), make one `goldenTest` named `'FavoriteCityTile ($name, x$scale)'`, `fileName: 'favorite_city_tile_${name}${scale == 2 ? '_scale2' : ''}'`, and a `GoldenTestGroup(columns: 1)` with four scenarios: `fresh (rain)` (Mumbai, code 501, day), `clear night` (code 800, `isDay: false`), `stale` ("Saved 25 min ago": `now` 25 min after `fetchedAt`, `status: stale`), `loading` (Sydney, `weather: null`, `status: loading`). Width `GoldenDevice.phone.width`; height 140 at 1.0 and 260 at 2.0 (adjust so nothing clips). Pass `index: 0`, no-op callbacks. Set `disableAnimations` in the frame only if the shimmer makes the loading golden flaky (then use a `MediaQuery` override inside `frame`).
  - Generate **only** these: `flutter test --update-goldens test/goldens/features/favorites`, then run `flutter test test/goldens` without the flag; every existing golden must pass unchanged.
- **Tests:** the golden test itself.
- **Covers:** spec §14 golden; AC-10.3
- **Done when:** `flutter test test/goldens` passes; `git status test/goldens` shows only new files under `features/favorites/`.
- [x] done

### T12. Build `FavoritesPage`  · layer: presentation (page)
- **Files:** `presentation/pages/favorites_page.dart`, `test/features/favorites/presentation/pages/favorites_page_test.dart` (rewrite).
- **Do:**
  - `FavoritesPage` (constructor unchanged, `@RoutePage()`): replace the placeholder doc with "The saved cities (F7, DESIGN.md §5.4 and §6.8): cached weather per city, pull to refresh, swipe to remove with Undo, drag to reorder." `build` → `BlocProvider(create: (_) => getIt<FavoritesCubit>()..start(), child: const _FavoritesView())`.
  - `_FavoritesView` (`StatelessWidget`): `BlocListener<FavoritesCubit, FavoritesState>(listenWhen: (p, c) => _noticeOf(c) != null && _noticeOf(p) != _noticeOf(c), listener: _showNotice, child: Scaffold(appBar: AppBar(actions: [_SearchAction()]), body: SafeArea(top: false, child: LayoutBuilder(builder: … _Body(horizontalPadding: h)))))`. `_noticeOf` is a top-level private function with an exhaustive `switch` on the state (`FavoritesLoading() => null`, `FavoritesLoaded(:final notice) => notice`). `_showNotice` switches exhaustively on the notice: `FavoriteRemovedNotice(:final favorite)` → capture `final cubit = context.read<FavoritesCubit>()` first, then `showAppSnackBar(context, l10n.cityRemoved(city: favorite.city.name), actionLabel: l10n.undo, onAction: () => unawaited(cubit.undoRemove(favorite)))`; `FavoritesOfflineNotice()` → `l10n.noConnectionShowingSaved`; `FavoritesLimitReachedNotice()` → `l10n.favoritesLimitReached(max: AddFavorite.maxFavorites)`; `FavoritesFailedNotice(:final failure)` → `FailureCopy.of(failure, l10n).title`. (Check the generated parameter name for `cityRemoved` in `app_en.arb`.)
  - `_SearchAction`: `BlocSelector` / `context.select` on "loaded with items". When true, `AppIconButton(icon: Icons.search_rounded, tooltip: l10n.searchHint, onPressed: () => unawaited(context.router.push(SearchRoute())))`, else `SizedBox.shrink()`.
  - Horizontal padding (Open point 6): `final size = AppBreakpoints.windowSizeOf(constraints.maxWidth); final h = switch (size) { WindowSizeClass.compact => AppBreakpoints.pagePadding(size), WindowSizeClass.medium || WindowSizeClass.expanded => math.max(AppBreakpoints.pagePadding(size), (constraints.maxWidth - AppBreakpoints.maxContentWidth) / 2) };`.
  - `_Body` switches on the state with `BlocBuilder`, reading `units` via `context.select<AppSettingsCubit, Units>((c) => c.state.units)`:
    - `FavoritesLoading()` → `ListView(padding: EdgeInsets.symmetric(horizontal: h), children: [const FavoritesHeader(max: AddFavorite.maxFavorites), _Skeleton(units:)])`. `_Skeleton` = `AppLoader(child: IgnorePointer(child: Column(children: [for (i in 0..2) Padding(bottom: AppSpacing.s2, child: FavoriteCityTile(city: WeatherBundle.placeholder().city, weather: WeatherBundle.placeholder(), units:, now: placeholder.fetchedAt, status: FavoriteTileStatus.fresh, index: i, onTap: _noop, onRemove: _noop))])))`. Use top-level `void _noop() {}`.
    - `FavoritesLoaded(items: [])` → `Column([Padding(h, FavoritesHeader(count: 0, max:)), Expanded(EmptyStateView(icon: Icons.star_rounded, title: l10n.favoritesEmptyTitle, body: l10n.favoritesEmptyBody, primaryAction: (label: l10n.searchCity, onPressed: () => unawaited(context.router.push(SearchRoute())))))])`. No `RefreshIndicator`.
    - `FavoritesLoaded(:final items, :final now)` → `RefreshIndicator(onRefresh: context.read<FavoritesCubit>().refreshAll, child: ReorderableListView.builder(buildDefaultDragHandles: false, header: FavoritesHeader(count: items.length, max: AddFavorite.maxFavorites), padding: EdgeInsets.fromLTRB(h, 0, h, _listBottomPadding), itemCount: items.length, onReorder: cubit.reorder (wrapped to discard the future with unawaited), proxyDecorator: _proxyDecorator, itemBuilder: …))`, with `physics: const AlwaysScrollableScrollPhysics()` so a short list can still be pulled. `static const double _listBottomPadding = AppSpacing.s12 + AppSpacing.s10;` with the comment "keeps the last tile clear of the floating snackbar (48 + its margins)".
    - Item: `Padding(key: ValueKey(_keyOf(item)), padding: const EdgeInsets.only(bottom: AppSpacing.s2), child: Dismissible(key: ValueKey('dismiss-${lat},${lon}'), direction: DismissDirection.endToStart, movementDuration: AppDurations.resolve(context, AppDurations.base), resizeDuration: AppDurations.resolve(context, AppDurations.base), background: const _RemoveBackground(), onDismissed: (_) => unawaited(cubit.remove(item.favorite)), child: FavoriteCityTile(city: item.favorite.city, weather: item.weather, units:, now:, status: item.status, index: index, onTap: () => _open(context, item.favorite.city), onRemove: () => unawaited(cubit.remove(item.favorite)))))`.
    - `_open(context, city)`: `await context.router.push(CityWeatherRoute(lat: city.lat, lon: city.lon, city: city)); if (context.mounted) await context.read<FavoritesCubit>().cacheReloaded();`. Read the cubit before the await and use it after the `mounted` check.
  - `_RemoveBackground`: `DecoratedBox(decoration: BoxDecoration(color: scheme.error /* danger */, borderRadius: AppRadius.borderMd), child: Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.s5), child: Align(alignment: AlignmentDirectional.centerEnd, child: Row(mainAxisSize: min, children: [Icon(Icons.delete_rounded, color: scheme.onError), SizedBox(width: AppSpacing.s2), Text(l10n.remove, style: context.text.labelLarge?.copyWith(color: scheme.onError))]))))`. It is excluded from semantics: the tile's custom action is the accessible path.
  - `_proxyDecorator(Widget child, int index, Animation<double> animation)`: returns `_DragProxy(animation:, child:)`. `_DragProxy` reads `MediaQuery.disableAnimationsOf`, and `AnimatedBuilder` eases `t = Curves.easeOut.transform(animation.value)` (use `AppDurations.fastCurve`). `Transform.scale(scale: disable ? 1 : lerpDouble(1, _dragScale, t), child: DecoratedBox(decoration: BoxDecoration(borderRadius: AppRadius.borderMd, boxShadow: context.shadows.float, border: Border.all(color: scheme.outline /* border-strong */)), child: Material(type: MaterialType.transparency, child: child)))`. `static const double _dragScale = 1.02;` with a comment citing DESIGN.md §5.4.
- **Tests (`favorites_page_test.dart`, rewrite):** `_MockFavoritesCubit extends MockCubit<FavoritesState> implements FavoritesCubit`, `_MockStackRouter`, a real `AppSettingsCubit(AppSettings.defaults)` provided above the page (as `city_weather_page_test.dart` does). Register `getIt.registerFactory<FavoritesCubit>(() => cubit)` in `setUp` and `getIt.reset()` in `tearDown`. `whenListen(cubit, states.stream, initialState: …)`. Stub `cubit.start()`, `refreshAll()`, `remove(any())`, `undoRemove(any())`, `reorder(any(), any())` and `cacheReloaded()`. `pumpPage` mirrors `search_page_test.dart` (`StackRouterScope`, `tester.view` size, `disableAnimations: true` by default). Cases:
  - `'calls start when it is created'`.
  - `'shows the header without a counter and three skeleton tiles while loading'` (`find.byType(AppLoader)`, three `FavoriteCityTile`, `find.bySemanticsLabel('Loading')`).
  - `'shows the empty state with "0 of 10" and no search action'`; `'opens browse search from "Search a city"'` (`verify(() => router.push(SearchRoute()))`).
  - `'lists tiles in state order with the counter'`; `'opens search from the app bar action'`.
  - `'opens City weather for a tapped tile, then reloads the cache'` (router push completes from a `Completer`; `verifyNever(cacheReloaded)` before, `verify` after).
  - `'refreshes on pull and ends the indicator when the future completes'` (`tester.fling` down on the list; `verify(refreshAll).called(1)`; complete the completer; `pumpAndSettle`; no `RefreshProgressIndicator`).
  - `'removes on an end-to-start swipe'` (the background shows "Remove"; the `DecoratedBox` colour is `colorScheme.error`); `'ignores a start-to-end swipe'`.
  - `'reorders when a tile is dragged by its handle'` (`tester.startGesture` on the first handle, move down past the second tile, release → `verify(() => cubit.reorder(0, 2))`).
  - Notices: `'shows "Mumbai removed" with Undo, which calls undoRemove'`; `'shows the offline snackbar'`; `'shows the limit snackbar'`; `'shows "Something went wrong" for a failed notice'`; `'shows each notice once'` (emit an unrelated state change with the same notice → still one snackbar).
  - Layout: `'centres a column of at most 640 at 700 and 1194 wide'` (tile width ≤ 640 and centred: the left edge equals `(width - tileWidth) / 2` within tolerance); `'uses 16 padding at 390 wide'`.
  - `'does not overflow at text scale 2.0'` on 390 × 844 and on 320 × 568, for the content and empty states; `'renders in the dark theme'`; `'shows Hindi copy'`.
  - The old `'builds'` test is removed.
- **Covers:** AC-1.1, AC-1.4, AC-2.1, AC-3.1, AC-3.2, AC-4.1, AC-4.3, AC-6.1, AC-6.2, AC-6.4–6.7, AC-7.1, AC-7.2, AC-7.5, AC-8.1, AC-8.2, AC-10.1–10.3
- **Done when:** `flutter test test/features/favorites` passes; `flutter test test/app` (router, adaptive scaffold) passes unchanged; build_runner produces no diff in `app_router.gr.dart`.
- [x] done

### T13. Record the F7 decisions in the docs  · layer: docs
- **Files:** `.claude/docs/project-overview.md`, `.claude/docs/DESIGN.md`.
- **Do (only what the user approved; list anything unapproved in the summary instead):**
  - Overview §9: add `RestoreFavorite` (Undo; D6 like `AddFavorite`) and note that `RefreshFavoritesWeather` composes weather's `FetchWeather`. §10: the `FavoritesCubit` note gets "cache-first tiles, refresh missing/stale on open, Undo via RestoreFavorite". §11: the v2 step backfills `sortOrder` by `addedAt`, ties by `id`; `add` appends; the list orders by `sortOrder, addedAt, id`.
  - DESIGN.md §3.4: add the `temp-tile` row (Anek 28/32 500, -0.25, `AppTextStyles.tempTile`, favourite tile temp) and remove "favourite tile temp" from `temp-lg`. §5.4: tile padding (start `space-1` around a 48 handle, end `space-4`), the five statuses and their lines, the header's 14 info icon at the limit, the 2.0 text-scale behaviour. §6.8: the states table summary and the app bar search action when the list isn't empty. §8.2: the new keys (point to `app_en.arb`). §11: a `v1.x (2026-12-03)` changelog line for F7.
- **Covers:** spec §15 last item
- **Done when:** the docs read consistently with the code (no tests).
- [x] done

## Quality gates (final task)

### T14. Run the gates  · layer: all
- **Do (CI order):**
  1. `dart run build_runner build --delete-conflicting-outputs`, then `git status`: no unexpected diff. `app_router.gr.dart` must be unchanged. Run `dart run drift_dev make-migrations` again: no diff. `flutter gen-l10n`: no diff.
  2. `dart format --set-exit-if-changed lib test integration_test`.
  3. `flutter analyze`: 0 issues (this confirms the `*.steps.dart` exclude works).
  4. `very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`. Then check in `coverage/lcov.info`: favourites `domain/` 100 %; favourites `data/` and `favorites_cubit.dart` ≥ 90 %; `date_formatter.dart` 100 %. Check that `app_database.steps.dart` doesn't pull the total under 80 %; if it does, report it rather than adding `// coverage:ignore` to a generated file.
  5. `flutter test test/goldens`: existing goldens unchanged; only the new `favorite_city_tile_*` images added.
  6. `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json`.
  7. Manual device check (spec §15): install the current `main` build, star two or three cities, then install this build over it. The order must be kept. Then: Search → City weather → star → Favourites shows it live; pull to refresh; swipe + Undo (same position); drag and restart the app (order kept); airplane mode + pull → offline snackbar and "Saved … ago"; 10 favourites → counter `warning`; TalkBack/VoiceOver: tile label, the Remove action, "Reorder Mumbai", the move actions.
- No integration test in F7 (Phase 9).
- [x] done

## Spec coverage check
| Acceptance criterion | Task(s) |
|---|---|
| AC-1.1 list in `sortOrder` (ties `addedAt`, `id`) | T4, T5, T8, T12 |
| AC-1.2 tile contents | T6 (`tempTile`), T10, T11 |
| AC-1.3 cache only on open | T8 |
| AC-1.4 units/language re-render, no fetch | T10, T12 |
| AC-1.5 live updates from `WatchFavorites` | T2, T5, T8 |
| AC-2.1 header + counter | T9, T12 |
| AC-2.2 `warning` + icon at 10 | T9 |
| AC-2.3 counter semantics | T6, T9 |
| AC-3.1 tile opens City weather | T12 |
| AC-3.2 `cacheReloaded` on return | T8, T12 |
| AC-4.1 pull refreshes all, second pull ignored | T3, T8, T12 |
| AC-4.2 success replaces tile weather | T3, T8 |
| AC-4.3 all offline → snackbar + "Saved … ago" | T6, T7, T8, T10, T12 |
| AC-4.4 other failure → "Couldn't refresh" | T7, T8, T10 |
| AC-4.5 mixed → lines only, no snackbar | T7, T8 |
| AC-5.1 refresh missing/stale on open, once | T8 |
| AC-5.2 loading tile | T7, T10, T11 |
| AC-5.3 "Couldn't load weather" | T7, T8, T10 |
| AC-6.1 swipe background | T12 |
| AC-6.2 dismiss → state drops first, remove, snackbar 6 s | T8, T12 |
| AC-6.3 Undo restores position and `addedAt` | T2, T4, T5, T8 |
| AC-6.4 remove fails → tile back + snackbar | T8, T12 |
| AC-6.5 restore fails / limit | T2, T8, T12 |
| AC-6.6 second removal replaces the snackbar | T8, T12 (`showAppSnackBar` replaces) |
| AC-6.7 Remove semantics action | T10, T12 |
| AC-7.1 drag by handle, proxy look | T10, T12 |
| AC-7.2 order shown at once, saved 0…n-1 in one transaction | T4, T5, T8, T12 |
| AC-7.3 order survives restart, used nowhere else | T1, T4, T14 (manual) |
| AC-7.4 save fails → snap back + snackbar | T8, T12 |
| AC-7.5 move actions + "Reorder Mumbai" | T10, T12 |
| AC-7.6 same index writes nothing | T8 |
| AC-8.1 empty state | T9, T12 |
| AC-8.2 "Search a city" → `SearchRoute()` | T12 |
| AC-9.1 backfill by `addedAt`, ties `id` | T1 |
| AC-9.2 fresh install = v2 snapshot | T1 |
| AC-9.3 other tables untouched | T1 |
| AC-10.1 compact / centred 640 with rail | T12 |
| AC-10.2 no overflow at 2.0; temp under well at 1.6 | T9, T10, T12 |
| AC-10.3 tokens only, light and dark | T10, T11, T12 |

## Notes for the coder
- **Constructor syntax.** This codebase uses the new Dart primary-constructor forms (`const new(this._x);`, `const factory(…) = _X;`, `factory assemble(…)`). Match them in every new class.
- **D1:** tiles show the cache first; the network runs only for missing or stale entries on open, on pull, and for a city added later with no cache. `GetCachedWeather` and `FetchWeather` own the cache key (D7). Favourites never read or write `cached_weather` directly.
- **D2 / D3:** units only in `UnitFormatter` (from `AppSettingsCubit.state.units` via `context.select`), conditions only via `ConditionLabel`. No fetch on a units or language switch. Never pass `lang`.
- **D6:** `AddFavorite.maxFavorites` is the only "10". `RestoreFavorite`, the header and the limit snackbar all read it.
- **D7:** favourites match on **exact** lat/lon (`(lat, lon)` record keys in the cubit). Weather rows use the rounded key inside the weather feature only.
- **Drift:** never edit `drift_schema_v1.json` or `schema_v1.dart` by hand. `sortOrder` has no unique key (a reorder rewrites rows one by one in a transaction). Removing leaves gaps; ordering still works.
- **Dependency rule:** favourites domain may import weather's **domain** (`FetchWeather`, `WeatherBundle`) and location's `City`. Favourites presentation may import weather's domain (`GetCachedWeather`, `WeatherBundle`) and the generated router. It must not import `weather/presentation/**` or any `data/`.
- **Cubit rules:** use cases and `Clock` only; freezed state; exhaustive `switch` (record patterns are fine); no `try/catch`; no `is` chains with a default. Check `isClosed` after every `await` before emitting.
- **Synchronous emits matter:** `remove` and `reorder` must emit before their first `await`, or `Dismissible` / `ReorderableListView` throw or flicker.
- **Semantic separators.** CLAUDE.md forbids string literals in widgets, including semantics labels, and the ARB has no separator key (checked). So the "{city}, couldn't load weather" label and the status suffix go through the new `favoriteTileStatusSemanticLabel` key (Open point 7). List it in the summary as a key beyond spec §10, and also say that the status is read as written, not lower-cased.
- **Snackbars** go through `showAppSnackBar` (it replaces, never queues: AC-6.6). The Undo callback must capture the cubit before the snackbar shows, not read the context later.
- **Tokens:** surface = `colorScheme.surfaceContainerLowest`, surface-2 = `surfaceContainer`, border = `outlineVariant`, border-strong = `outline`, danger / on-danger = `error` / `onError`, ink-muted = `onSurfaceVariant`, ink-faint / warning = `context.colors.inkFaint` / `.warning`, float shadow = `context.shadows.float`. No `Color(…)`, `EdgeInsets.all(16)`, raw durations or font sizes in widgets.
- **Reduce motion:** `Dismissible` durations via `AppDurations.resolve`; no drag scale under `disableAnimations`. Widget tests pump with `disableAnimations: true`.
- **Tests and getIt:** `very_good test` runs every file in one isolate. Every test that registers in `getIt` must `await getIt.reset()` in `tearDown`.
- **Not in F7:** the `OfflineBanner` strip and `ConnectivityCubit` (Phase 8), Lottie in the empty state, the integration test (Phase 9), Settings "Clear cache" (F8), renaming favourites, full country names, any change to City weather's star or `FavoriteToggleCubit`, or a `WatchCachedWeather` stream. Don't touch `lib/features/weather/**`.
- **Commits** (only when asked): one per task, for example `feat(core): add favorites.sortOrder via a drift v1 to v2 migration`, `feat(favorites): add the favourites list domain`, `feat(favorites): add FavoritesCubit`, `feat(favorites): build the Favourites page (F7)`, `test(favorites): add the FavoriteCityTile golden`, `docs: record F7 decisions`.

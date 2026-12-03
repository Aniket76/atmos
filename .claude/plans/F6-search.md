# Plan F6-search: Search

> Spec: .claude/specs/F6-search.md · Written: 2026-12-03 · Status: done

## Summary
F6 replaces the F2 placeholder `SearchPage` with the real screen at the existing `/search` route. The `SearchRoute({SearchPurpose purpose})` contract stays the same, so `app_router.gr.dart` must not change. The build runs bottom-up. Location gains name search (`GeocodingApi.direct` → `GeocodingRemoteDataSource.search` → `GeocodingRepository.search`). The search feature gets its domain (`RecentSearch`, `RecentSearchesRepository`, four use cases), then its data layer (Drift `recent_searches` upsert + cap in one transaction, mapper, repository). Then come the core helpers (ARB keys, `PlaceLabel`, `FailureContext`), `SearchBloc` (debounce + `restartable`), four widgets, the page, the docs and the gates. The plan reuses `CityDto` / `toEntity`, `guardRequest` / `guardResult`, the F4 `_guard` → `CacheException` pattern, the F4 one-shot `notice` pattern, `EmptyStateView`, `AppErrorView`, `AppLoader`, `SectionHeader`, `showConfirmDialog`, `AppIconButton`, `showAppSnackBar`, `pumpApp`, `FakeClock`, the `_MockStackRouter` + `StackRouterScope` test pattern, and the `pune` fixture.

**Main risks.** (1) **The spec's same-query skip combined with `restartable()` can leave the screen stuck in loading.** If the user adds a trailing space while a request runs, the new debounced event cancels the running handler. The new handler then sees the same query as `loading` and emits nothing, so the skeleton never goes away. The plan moves the skip *before* `restartable` (Open point 1). (2) `PlaceLabel.of(City, …)` in `core/utils` would make `core/` import a feature for the first time (Open point 2). (3) An `AppErrorView` field named `context` would shadow `BuildContext context` in `build` (Open point 3). (4) `CitySearchField` would need `context.router` inside a reusable widget for its back button (Open point 4). (5) A failed "Clear all" repeated twice emits an equal state, so the second snackbar would not show without the F4 "clear the notice first" step (T8). (6) `injection.config.dart` and `geocoding_api.g.dart` **will** change. Only `app_router.gr.dart` and `drift_schemas/` must stay unchanged.

## Open points to confirm before or during the build (flagged, not silently decided)
1. **Same-query skip (AC-2.5) vs `restartable` (AC-2.2).** The spec puts the check inside the handler (§8 "Flows"). Under `restartable()`, a duplicate event that reaches the mapper has already cancelled the running search, so the state stays `loading(t)` for good. **Plan default:** drop duplicates in the transformer, *after* the debounce and *before* `restartable`: `restartable<E>().call(events.debounce(d).where((e) => !skip(e)), mapper)`. Here `skip` is the bloc's `_isCurrentQuery`, which reads `state` when the debounced event arrives. The in-flight request is never cancelled by a duplicate, no new request is made (AC-2.5), and Retry after `failure` and re-typing after `offline` still search. The top-level helper becomes `_debounceRestartable<E>(Duration d, {required bool Function(E) skip})`. Record this in overview §10 (T12).
2. **`PlaceLabel` signature.** The spec says `PlaceLabel.of(City city, AppLocalizations l10n)` in `core/utils/place_label.dart`. Today no file in `lib/core` or `lib/app` imports a feature (only generated DI/router files do). **Plan default:** keep `core` free of features with `PlaceLabel.of({required String? state, required String country, required AppLocalizations l10n})`. Widgets call it with `city.state` and `city.country`. *Alternative:* the spec signature (core → location domain import).
3. **`AppErrorView` parameter name.** The spec gives both `FailureCopy.of` and `AppErrorView` an optional `context`. On a widget, a field called `context` is shadowed by `build(BuildContext context)`. **Plan default:** `FailureCopy.of(failure, l10n, {FailureContext context = FailureContext.weather})` as in the spec, and `AppErrorView({…, this.failureContext = FailureContext.weather})`.
4. **Back button inside `CitySearchField`.** Spec §5 puts the `BackButton` in the field's row but gives the widget no callback for it. **Plan default:** add `required VoidCallback onBack` to `CitySearchField`. The page passes `() => unawaited(context.router.maybePop())`, so the widget never touches routing.
5. **Races on `started` and `recentsCleared`** (not in the spec). `started` emits `idle` only if the state is still `SearchInitial` after the await. Otherwise a slow database read could overwrite `loading` or `results`. `recentsCleared` acts only from `SearchIdle` and emits only if the state is still that `SearchIdle` after the await. Exhaustive switches, no `is`.
6. **Spec defaults Q2–Q20 are assumed accepted** (all non-blocking). Q1 is answered: ISO code. The assumed defaults: limit 5 (Q2), no de-duplication (Q3), the `started` event and Retry through `queryChanged` (Q4), offline only after a `NetworkFailure` (Q5), the `FailureContext` with the 120 layout and no compact variant (Q6), a 700 / 400 prefix weight (Q7), no `north_west` icon (Q8), only the onboarding header (Q9), DESIGN.md helper wording (Q10), recents in pick mode (Q11), one centred 640 column (Q12), the name `RecentSearchesRepository` (Q13), no goldens (Q14), no result cache (Q15), stack growth accepted (Q16), no result announcement (Q17), a one-character minimum (Q18), no `CancelToken` (Q19), and Hindi needing review (Q20).
7. **Merged tile semantics.** Flutter merges a `ListTile`'s title and subtitle with a newline ("Mumbai\nMaharashtra, IN"), not the comma the spec shows. The spec adds no custom label (§11). **Plan default:** tests assert one button node whose label contains the name and the place label, not an exact comma string.

## File map
| Path | Create / Edit | Purpose |
|---|---|---|
| `lib/features/location/domain/repositories/geocoding_repository.dart` | Edit | + `search(String query)`; update the doc |
| `lib/features/location/data/datasources/geocoding_api.dart` (+ `.g.dart`) | Edit / Regenerated | + `@GET('/geo/1.0/direct') direct(q, limit)`; update the doc |
| `lib/features/location/data/datasources/geocoding_remote_data_source.dart` | Edit | + `directLimit = 5`, `search(query)` |
| `lib/features/location/data/repositories/geocoding_repository_impl.dart` | Edit | + `search` |
| `test/fixtures/direct_geocoding.json`, `test/fixtures/direct_geocoding_empty.json` | Create | Direct geocoding responses |
| `test/features/location/data/geocoding_test.dart` | Edit | Direct search tests (data source + repository) |
| `lib/features/search/domain/entities/recent_search.dart` (+ `.freezed.dart`) | Create | `RecentSearch` entity |
| `lib/features/search/domain/repositories/recent_searches_repository.dart` | Create | Contract |
| `lib/features/search/domain/usecases/search_cities_use_case.dart` | Create | `SearchCities` |
| `lib/features/search/domain/usecases/get_recent_searches_use_case.dart` | Create | `GetRecentSearches` |
| `lib/features/search/domain/usecases/save_recent_search_use_case.dart` | Create | `SaveRecentSearch` (`maxRecents = 10`) |
| `lib/features/search/domain/usecases/clear_recent_searches_use_case.dart` | Create | `ClearRecentSearches` |
| `test/features/search/domain/usecases/*_use_case_test.dart` (4 files) | Create | 100 % domain tests |
| `test/helpers/search_fixtures.dart` | Create | `london`, `londonOntario`, `singapore` (no state), `recentSearch(...)` |
| `lib/features/search/data/.gitkeep` | Delete | Replaced by real files |
| `lib/features/search/data/datasources/recent_searches_local_data_source.dart` | Create | Drift `recent_searches` access |
| `test/features/search/data/datasources/recent_searches_local_data_source_test.dart` | Create | In-memory Drift tests |
| `lib/features/search/data/mappers/recent_search_mapper.dart` | Create | `RecentSearchRowToEntity` |
| `lib/features/search/data/repositories/recent_searches_repository_impl.dart` | Create | `@LazySingleton(as: RecentSearchesRepository)` |
| `test/features/search/data/mappers/recent_search_mapper_test.dart` | Create | Mapper tests |
| `test/features/search/data/repositories/recent_searches_repository_impl_test.dart` | Create | Repository tests |
| `lib/core/di/injection.config.dart` | Regenerated | New registrations (expected diff) |
| `test/core/di/injection_test.dart` | Edit | Resolve the new use cases, repository, data source, `SearchBloc` |
| `lib/core/l10n/arb/app_en.arb`, `app_hi.arb`, `lib/core/l10n/gen/*` | Edit / Regenerated | 14 new keys (spec §10) |
| `test/core/l10n/l10n_test.dart` | Edit | Plural, quote and place-label formatting |
| `lib/core/utils/place_label.dart` | Create | `PlaceLabel.of` |
| `test/core/utils/place_label_test.dart` | Create | Tests |
| `lib/core/widgets/failure_context.dart` | Create | `enum FailureContext { weather, search }` |
| `lib/core/widgets/failure_copy.dart` | Edit | Optional `context` |
| `lib/core/widgets/app_error_view.dart` | Edit | Optional `failureContext` |
| `test/core/widgets/failure_copy_test.dart`, `test/core/widgets/app_error_view_test.dart` | Edit | Search-context cases |
| `lib/features/search/presentation/bloc/search_event.dart`, `search_state.dart`, `search_bloc.dart` (+ `.freezed.dart`) | Create | `SearchBloc` |
| `test/features/search/presentation/bloc/search_bloc_test.dart` | Create | `bloc_test` |
| `lib/features/search/presentation/widgets/city_search_field.dart` | Create | Field row |
| `lib/features/search/presentation/widgets/search_offline_notice.dart` | Create | Inline offline card |
| `lib/features/search/presentation/widgets/city_result_tile.dart` | Create | Result tile + `_CountryChip` |
| `lib/features/search/presentation/widgets/recent_search_tile.dart` | Create | Recent tile |
| `test/features/search/presentation/widgets/*_test.dart` (4 files) | Create | Widget tests |
| `lib/features/search/presentation/pages/search_page.dart` | Edit (rewrite body) | The real page; constructor unchanged |
| `test/features/search/presentation/pages/search_page_test.dart` | Edit (rewrite) | Page tests |
| `.claude/docs/project-overview.md`, `.claude/docs/DESIGN.md` | Edit | Record the F6 decisions |
| `lib/app/router/app_router.dart`, `app_router.gr.dart`, `drift_schemas/`, `app_database.dart`, `test/goldens/**` | **Unchanged** | Checked in the gates |

## Packages and codegen
- **No new packages.** Everything is installed and in `tech-stack.md`: `bloc`, `bloc_concurrency` (`restartable`, `droppable`), `stream_transform` (`debounce`), `flutter_bloc`, `freezed_annotation`, `injectable`, `retrofit`, `dio`, `drift`, `auto_route`, `skeletonizer` (through `AppLoader`); tests: `bloc_test`, `mocktail`, `http_mock_adapter`, `drift/native.dart`.
- `dart run build_runner build --delete-conflicting-outputs` after T1 (retrofit), T2 (freezed entity), T4 (injectable), T8 (freezed events and states, injectable). Expected generated diffs: `geocoding_api.g.dart`, `recent_search.freezed.dart`, `search_event.freezed.dart`, `search_state.freezed.dart`, `injection.config.dart`. **Not** `app_router.gr.dart` and **not** `app_database.g.dart`.
- `flutter gen-l10n` after T5.
- No `drift_dev make-migrations`: no schema change. `schemaVersion` stays 1.

## Tasks

### T1. Add direct geocoding (name search) to location  · layer: location domain + data
- **Files:** `geocoding_repository.dart`, `geocoding_api.dart` (+ regenerate `.g.dart`), `geocoding_remote_data_source.dart`, `geocoding_repository_impl.dart`, `test/fixtures/direct_geocoding.json`, `test/fixtures/direct_geocoding_empty.json`, `test/features/location/data/geocoding_test.dart`.
- **Do:**
  - Contract: add `/// Cities whose name matches [query], in the API's order. An empty list when there are none.` `Future<Result<List<City>>> search(String query);`. Change the class doc to "Turns coordinates into places, and names into places, over the network."
  - `GeocodingApi`: add `/// Places whose name matches [query], at most [limit].` `@GET('/geo/1.0/direct') Future<List<CityDto>> direct(@Query('q') String query, @Query('limit') int limit);`. Change the class doc to "OpenWeather's geocoding endpoints: reverse (F3) and direct name search (F6)."
  - `GeocodingRemoteDataSource`: `/// OpenWeather's maximum for direct geocoding (spec Open question 2).` `static const directLimit = 5;` and `/// Places matching [query]. An empty list is a valid answer, not a [NotFoundException].` `Future<List<CityDto>> search(String query) => guardRequest(() => _api.direct(query, directLimit));`.
  - `GeocodingRepositoryImpl.search(String query) => guardResult(() async => [for (final dto in await _remote.search(query)) dto.toEntity()]);`.
  - Fixtures: `direct_geocoding.json` is a JSON array of 5 places for "London", in this order: London / GB / England (with `local_names`), City of London / GB / England, London / CA / Ontario, London / US / Kentucky, and one place **without** `state` (for example `{"name":"London","lat":1.98,"lon":-157.47,"country":"KI"}`). `direct_geocoding_empty.json` is `[]`.
  - Run build_runner.
- **Tests** (add a `group('direct search')` beside the reverse groups; same `createDio` + `DioAdapter` setup, `const directPath = '/geo/1.0/direct'`):
  - `'requests /geo/1.0/direct with q, limit=5, appid, units and no lang'`: the captured query equals `{'q': 'London', 'limit': 5, 'appid': 'key', 'units': 'metric'}`.
  - `'returns every place in the API order'`: 5 DTOs, names in order, the last one's `state` is null.
  - `'returns an empty list for []'` (no exception).
  - `'throws UnauthorizedException for 401'`, `'throws RateLimitException for 429'`, `'throws ServerException for 500'`, `'throws NetworkException for a connection error'`, `'throws ServerException for a malformed body'` (reply `200, [{'name': 1}]`).
  - Repository (`_MockRemote`): `'maps the places to cities in order'`, `'returns Success([]) when nothing matches'`, and for each `(NetworkException → Failure.network(), UnauthorizedException → unauthorized, RateLimitException → rateLimit, ServerException(statusCode: 500) → server(statusCode: 500))`: `'returns <failure> when the request throws <exception>'`.
  - `GeocodingRemoteDataSource.directLimit == 5`.
- **Covers:** spec §7 endpoint / client / data source / repository, AC-2.4 (≤ 5, API order), D3 (no `lang`), §14 "Unit, data (location)"
- **Done when:** `flutter test test/features/location` passes, and `git status --porcelain lib/app/router` is empty after build_runner.
- [x] done

### T2. Add the search domain: entity, contract and use cases  · layer: domain
- **Files:** `lib/features/search/domain/entities/recent_search.dart`, `lib/features/search/domain/repositories/recent_searches_repository.dart`, the four `usecases/*_use_case.dart`, `test/helpers/search_fixtures.dart`, four test files under `test/features/search/domain/usecases/`.
- **Do:**
  - `@freezed abstract class RecentSearch with _$RecentSearch { const factory({required City city, required DateTime searchedAt}) = _RecentSearch; }`. Doc: "A city the user picked from Search, and when (UTC). Search keeps the newest `SaveRecentSearch.maxRecents`." Pure Dart: imports only `freezed_annotation` and `City`.
  - `abstract interface class RecentSearchesRepository` with exactly the three methods and docs from spec §6 (`recent({required int limit})`, `save(City city, {required int keep})`, `clear()`).
  - Use cases. Each is `@injectable` with `const new(this._repository);` and one `call`, in the `AddFavorite` style:
    - `SearchCities(GeocodingRepository)`: `Future<Result<List<City>>> call(String query) async { final trimmed = query.trim(); if (trimmed.isEmpty) return const Result<List<City>>.success([]); return _repository.search(trimmed); }`. Use the explicit `<List<City>>` (see the `guardResult` comment on `Result<Never>`). Doc: "No sorting or de-duplication: the API's order is kept (spec Q3)."
    - `GetRecentSearches(RecentSearchesRepository)`: `call() => _repository.recent(limit: SaveRecentSearch.maxRecents)`.
    - `SaveRecentSearch(RecentSearchesRepository)`: `/// The single source of the "last 10" rule (CLAUDE.md).` `static const maxRecents = 10;` and `call(City city) => _repository.save(city, keep: maxRecents)`.
    - `ClearRecentSearches(RecentSearchesRepository)`: `call() => _repository.clear()`.
  - `test/helpers/search_fixtures.dart`: `const london = City(name: 'London', state: 'England', country: 'GB', lat: 51.5073219, lon: -0.1276474);`, `const londonOntario = City(name: 'London', state: 'Ontario', country: 'CA', lat: 42.9832406, lon: -81.243372);`, `const singapore = City(name: 'Singapore', country: 'SG', lat: 1.2899175, lon: 103.8519072);` (no state), and `RecentSearch recentSearch(City city, {DateTime? at}) => RecentSearch(city: city, searchedAt: at ?? DateTime.utc(2026, 12, 3, 6));`.
- **Tests** (mocktail mocks of the two repositories; `registerFallbackValue(pune)`):
  - `SearchCities`: `'returns Success([]) without calling the repository for ""'`, the same for `'   '`, `'trims the query before searching'` (`'  Pune '` → `search('Pune')`), `'passes the cities through in order'`, and `'passes <failure> through'` for network, unauthorized, rateLimit, server, notFound, unknown.
  - `GetRecentSearches`: `'asks for the newest 10'` (`verify(() => repo.recent(limit: 10))`), `'passes the list through'`, `'passes CacheFailure through'`.
  - `SaveRecentSearch`: `'keeps at most 10'` (`SaveRecentSearch.maxRecents == 10`), `'saves the city with keep: 10'`, `'passes CacheFailure through'`.
  - `ClearRecentSearches`: `'clears through the repository'`, `'passes CacheFailure through'`.
- **Covers:** spec §6, AC-2.1 (trim), AC-4.2/4.3 (cap source), §14 "Unit, domain"
- **Done when:** build_runner has run, `flutter test test/features/search/domain` passes, and the domain folder has 100 % line coverage (`flutter test --coverage test/features/search/domain`). `grep -rn "package:flutter\|package:dio\|package:drift" lib/features/search/domain` finds nothing.
- [x] done

### T3. Build `RecentSearchesLocalDataSource`  · layer: data
- **Files:** delete `lib/features/search/data/.gitkeep`; create `lib/features/search/data/datasources/recent_searches_local_data_source.dart` and `test/features/search/data/datasources/recent_searches_local_data_source_test.dart`.
- **Do:** `@lazySingleton class RecentSearchesLocalDataSource { new(this._db); final AppDatabase _db; … }`. Doc: "Reads and writes the `recent_searches` table. The only class that touches it." Every method goes through a private `_guard(String action, …)` copied from `FavoritesLocalDataSource` (message `'Could not $action recent searches: $e'` → `CacheException`).
  - `Future<List<RecentSearchRow>> newest({required int limit})`: `(_db.select(_db.recentSearches)..orderBy([(t) => OrderingTerm.desc(t.searchedAt), (t) => OrderingTerm.desc(t.id)])..limit(limit)).get()`.
  - `Future<void> upsert({required String name, required String country, required double lat, required double lon, required DateTime searchedAt, required int keep, String? state})` → `_guard('save', () => _db.transaction(() async { … }))`:
    1. `await _db.into(_db.recentSearches).insert(RecentSearchesCompanion.insert(name:, country:, lat:, lon:, searchedAt:, state: Value(state)), onConflict: DoUpdate((_) => RecentSearchesCompanion(name: Value(name), state: Value(state), country: Value(country), searchedAt: Value(searchedAt)), target: [_db.recentSearches.lat, _db.recentSearches.lon]));`. Comment: the `{lat, lon}` unique key turns a repeat pick into an update, so it moves to the top without a second row.
    2. `final kept = await (select … same ordering … ..limit(keep)).map((r) => r.id).get();` then `await (_db.delete(_db.recentSearches)..where((t) => t.id.isNotIn(kept))).go();`.
  - `Future<void> clear() => _guard('clear', () => _db.delete(_db.recentSearches).go());`.
  - Keep the ordering in one private `_newestFirst` helper. It returns a query, not a widget, so it's fine.
- **Tests** (`AppDatabase(NativeDatabase.memory())`, `tearDown(db.close)`; a local `upsert({name, lat, lon, state, at, keep = 10})` helper):
  - `'newest returns rows by searchedAt desc'` (3 rows at different times).
  - `'newest breaks ties on the same searchedAt by id desc'`.
  - `'newest honours the limit'`.
  - `'upsert inserts a new city with every field'` (including `searchedAt` with milliseconds, read back `.toUtc()` equal).
  - `'upsert stores a null state'`.
  - `'upsert of the same lat/lon updates name, state, country and searchedAt and keeps one row'` → the row count stays 1, the fields are new, the `id` is unchanged.
  - `'a repeated pick moves the city to the top'` (A, B, then A again → `newest` = [A, B]).
  - `'keeps only the newest 10 after 11 distinct cities'` (11 upserts with rising times, `keep: 10`) → 10 rows, and the first city is gone.
  - `'trims with the keep it is given'` (`keep: 3`).
  - `'clear deletes every row'`.
  - `'throws CacheException when the table is broken'` → `db.customStatement('DROP TABLE recent_searches')`, then each of `newest`, `upsert` and `clear` throws `CacheException`.
- **Covers:** AC-4.2, AC-4.3, AC-8.2 (data), spec §7 local data source, §13 "same city picked again", "11th distinct city", "same millisecond"
- **Done when:** `flutter test test/features/search/data/datasources` passes, and `test/core/storage/database` (schema test) still passes.
- [x] done

### T4. Add the recent-search mapper and repository, and wire DI  · layer: data
- **Files:** `lib/features/search/data/mappers/recent_search_mapper.dart`, `lib/features/search/data/repositories/recent_searches_repository_impl.dart`, their tests, `lib/core/di/injection.config.dart` (regenerated), `test/core/di/injection_test.dart`.
- **Do:**
  - `extension RecentSearchRowToEntity on RecentSearchRow { RecentSearch toEntity() => RecentSearch(city: City(name: name, state: state, country: country, lat: lat, lon: lon), searchedAt: searchedAt.toUtc()); }`.
  - `@LazySingleton(as: RecentSearchesRepository) class RecentSearchesRepositoryImpl implements RecentSearchesRepository { new(this._local, this._clock, this._logger); … }`. Doc as in `FavoritesRepositoryImpl`: exact lat/lon, no D7 rounding.
    - `recent({required int limit})`: `final result = await guardResult(() async => [for (final row in await _local.newest(limit: limit)) row.toEntity()]); _logIfErr(result, 'Could not read recent searches'); return result;`.
    - `save(City city, {required int keep})`: `guardResult<void>(() => _local.upsert(name: city.name, state: city.state, country: city.country, lat: city.lat, lon: city.lon, searchedAt: _clock.now(), keep: keep))`, then log on `Err` ("Could not save a recent search"). The Bloc can't log, and AC-4.4 shows nothing.
    - `clear()`: `guardResult<void>(_local.clear)`. The UI shows a snackbar, so no log is needed. Logging is optional, but stay consistent.
    - `_logIfErr`: `if (result case Err(:final failure)) _logger.error(message, failure);`. Use an `if-case` pattern, not an `is` check.
  - Run build_runner (injectable).
  - `injection_test.dart`: add `'resolve the search use cases'` (`SearchCities`, `GetRecentSearches`, `SaveRecentSearch`, `ClearRecentSearches`) and `'bind RecentSearchesRepository and RecentSearchesLocalDataSource as singletons'`. Optionally add `'save and read a recent search through the real database'`, modelled on the favourites one.
- **Tests:**
  - Mapper: `'maps every field'`, `'keeps a null state'`, `'returns searchedAt in UTC'` (a local-time `DateTime` in → `isUtc` true and the same instant).
  - Repository (mock data source, `FakeClock(DateTime.utc(2026, 12, 3, 6))`, mock `AppLogger`, `registerFallbackValue` as needed):
    - `'recent maps the rows to entities, newest first'` and `'passes the limit to the data source'`.
    - `'recent returns CacheFailure and logs when the read fails'` → `verify(() => logger.error(any(), any())).called(1)`.
    - `'save stamps searchedAt from the clock and passes keep'` → `verify(() => local.upsert(name: 'Pune', state: 'Maharashtra', country: 'IN', lat: 18.5204, lon: 73.8567, searchedAt: clock.time, keep: 10))`.
    - `'save returns CacheFailure and logs when the write fails'`.
    - `'clear returns Success'` and `'clear returns CacheFailure when the delete fails'`.
- **Covers:** AC-3.3 (logged), AC-4.2, AC-4.4 (logged), spec §7 mapper + repository, §14 "Unit, data (search)"
- **Done when:** `flutter test test/features/search/data test/core/di` passes. After build_runner, `git status --porcelain` shows `injection.config.dart` changed and **no** `app_router.gr.dart` or `app_database.g.dart` change.
- [x] done

### T5. Add the Search strings  · layer: core (l10n)
- **Files:** `lib/core/l10n/arb/app_en.arb`, `lib/core/l10n/arb/app_hi.arb`, `lib/core/l10n/gen/*` (regenerated), `test/core/l10n/l10n_test.dart`.
- **Do:** add the 14 keys from spec §10 in a new block right after `clearAll` (the existing search block), in the one-line metadata style of the F5 block:
  - `chooseYourCity`, `chooseCityHelper`, `clearSearch`, `searchEmptyTitle`, `searchEmptyBody`, `searchNoResultsTitle` (`{query}` String, example "Londn"; the curly quotes “ ” are literal characters), `searchNoResultsBody`, `searchOfflineTitle`, `searchOfflineBody`, `searchErrorBody`, `clearRecentsTitle`, `clearRecentsBody` (`{count, plural, =1{This removes 1 recent city.} other{This removes all {count} recent cities.}}`, `count` int, example "6"), `clear`, `placeStateCountry` (`state`, `country` String, examples "Maharashtra" / "IN").
  - Each gets an `@key` description that says where it shows (for example "Search empty state title when there are no recent searches."). `searchErrorBody`'s description says it replaces `errorGenericBody` in the search context. `clear`'s says it is the destructive button in the clear-recents dialog.
  - `app_hi.arb`: the same keys with the Hindi from spec §10, no `@` metadata. All are drafts for native review (Q20).
  - The `*Title` keys must pass `arb_test` "one sentence, no closing full stop": `clearRecentsTitle` ends in `?`, which is allowed.
  - Run `flutter gen-l10n`.
- **Tests** (`l10n_test.dart`, new `test('formats the Search strings', …)`):
  - en `clearRecentsBody(count: 1)` → `'This removes 1 recent city.'`, `count: 5` → `'This removes all 5 recent cities.'`. hi `count: 1` and `count: 5` contain `'1'` / `'5'` and differ from each other.
  - en `searchNoResultsTitle(query: 'Londn')` → `'No cities match “Londn”'`.
  - en `placeStateCountry(state: 'Maharashtra', country: 'IN')` → `'Maharashtra, IN'`.
  - `arb_test.dart` stays unchanged and passes.
- **Covers:** spec §10, AC-3.2, AC-5.1, AC-6.1, AC-7.1, AC-7.2, AC-8.1, AC-9.2, Q20
- **Done when:** `flutter gen-l10n` is clean and `flutter test test/core/l10n` passes.
- [x] done

### T6. Add `PlaceLabel`  · layer: core (presentation helper)
- **Files:** `lib/core/utils/place_label.dart`, `test/core/utils/place_label_test.dart`.
- **Do:** `abstract final class PlaceLabel { /// "State, Country", or just the country code when there is no state (spec Q1: ISO code, no name table). static String of({required String? state, required String country, required AppLocalizations l10n}) => state == null ? country : l10n.placeStateCountry(state: state, country: country); }` (Open point 2). Treat an empty `state` (`''`) like null. The API sometimes sends it, and it would otherwise render ", IN".
- **Tests:** `'joins state and country'` → `'Maharashtra, IN'`; `'shows only the country without a state'` → `'SG'`; `'treats an empty state as none'` → `'SG'`; `'uses the Hindi pattern'` (`lookupAppLocalizations(Locale('hi'))`) → equals `hi.placeStateCountry(...)`.
- **Covers:** AC-2.4, AC-3.1 (subtitle), §13 "`state` missing", Q1
- **Done when:** `flutter test test/core/utils/place_label_test.dart` passes. `grep -rn "package:weather_app/features" lib/core/utils` finds nothing.
- [x] done

### T7. Give `FailureCopy` and `AppErrorView` a search context  · layer: core (widgets)
- **Files:** `lib/core/widgets/failure_context.dart` (new), `lib/core/widgets/failure_copy.dart`, `lib/core/widgets/app_error_view.dart`, `test/core/widgets/failure_copy_test.dart`, `test/core/widgets/app_error_view_test.dart`.
- **Do:**
  - `/// Where a failure is shown, which picks wording that fits the screen (DESIGN.md §8.3).` `enum FailureContext { /// Weather screens (the default). weather, /// City search: talks about searching, not the forecast. search }`.
  - `FailureCopy.of(Failure failure, AppLocalizations l10n, {FailureContext context = FailureContext.weather})`. Use an exhaustive `switch (context)` (no `if`/`==`) to choose:
    - the generic body: `weather → errorGenericBody`, `search → searchErrorBody`;
    - the network copy: `weather → (errorNetworkTitle, errorNetworkBody)`, `search → (searchOfflineTitle, searchOfflineBody)`.
    Every other row stays the same. Update the class doc: still the one place; the context only swaps wording.
  - `AppErrorView`: add `this.failureContext = FailureContext.weather` (Open point 3) with a doc, and pass it as `FailureCopy.of(failure, context.l10n, context: failureContext)`.
- **Tests:**
  - `failure_copy_test.dart`: `group('search context')`: `'uses the search body for server, unknown and cache'` (`'We couldn't search right now. Please try again.'`, title `'Something went wrong'`, primary Retry); `'uses the search offline copy for network'`; `'keeps 401, 429 and not-found as in the weather context'` (compare `title`, `body`, `primary`, `devHint` to the default for each); `'defaults to the weather context'` (the existing table is untouched and still green).
  - `app_error_view_test.dart`: `'shows the search copy when failureContext is search'` (server failure → the search body, and the Retry button calls `onAction(ErrorAction.retry)`); `'shows the dev hint for a 401 in the search context'`.
- **Covers:** AC-7.2, spec §13 table, Q6
- **Done when:** `flutter test test/core/widgets` passes and `flutter test test/goldens` passes with `git diff --stat test/goldens` empty.
- [x] done

### T8. Build `SearchBloc`  · layer: presentation (bloc)
- **Files:** `lib/features/search/presentation/bloc/search_event.dart`, `search_state.dart`, `search_bloc.dart` (+ `.freezed.dart`), `test/features/search/presentation/bloc/search_bloc_test.dart`.
- **Do:**
  - Events (freezed sealed, `part 'search_event.freezed.dart'`): `const factory started() = SearchStarted;`, `const factory queryChanged(String query) = SearchQueryChanged;`, `const factory resultSelected(City city) = SearchResultSelected;`, `const factory recentsCleared() = SearchRecentsCleared;`. Give each a one-line doc.
  - State (freezed sealed): exactly the seven factories in spec §8, with field docs. In the same file: `/// One-shot feedback the page shows as a snackbar.` `enum SearchNotice { /// "Clear all" failed; the recents stay. clearFailed }`.
  - Bloc: `@injectable class SearchBloc extends Bloc<SearchEvent, SearchState>`. Constructor `new(this._searchCities, this._getRecents, this._saveRecent, this._clearRecents) : super(const SearchState.initial()) { … }`. `/// How long typing must pause before a search runs (CLAUDE.md "State management").` `static const debounce = Duration(milliseconds: 400);`.
    - Registrations: `on<SearchStarted>(_onStarted);`, `on<SearchQueryChanged>(_onQueryChanged, transformer: _debounceRestartable(debounce, skip: _isCurrentQuery));`, `on<SearchResultSelected>(_onResultSelected);`, `on<SearchRecentsCleared>(_onRecentsCleared, transformer: droppable());`.
    - Top-level private: `EventTransformer<E> _debounceRestartable<E>(Duration d, {required bool Function(E) skip}) => (events, mapper) => restartable<E>().call(events.debounce(d).where((e) => !skip(e)), mapper);`. Add a comment explaining **why** the skip sits before `restartable` (Open point 1).
    - `bool _isCurrentQuery(SearchQueryChanged e)`: `final t = e.query.trim(); return t.isNotEmpty && switch (state) { SearchLoading(:final query) || SearchResults(:final query) || SearchNoResults(:final query) => query == t, SearchInitial() || SearchIdle() || SearchOffline() || SearchFailure() => false };`. An exhaustive switch, no wildcard.
    - `_onStarted`: `final recents = await _recentsOrEmpty(); if (state case SearchInitial()) emit(SearchState.idle(recents: recents));` (Open point 5).
    - `_onQueryChanged`: `t = event.query.trim()`. If `t.isEmpty`: `emit(SearchState.idle(recents: await _recentsOrEmpty()))` and return. Otherwise `emit(SearchState.loading(query: t))`, then `switch (await _searchCities(t))`:
      - `Success(value: [])` → `noResults(query: t)`
      - `Success(:final value)` → `results(query: t, cities: value)`
      - `Err(failure: NetworkFailure())` → `offline(query: t, recents: await _recentsOrEmpty())`
      - `Err(failure: NotFoundFailure())` → `noResults(query: t)`
      - `Err(:final failure)` → `failure(query: t, failure: failure)`. Write this last arm as an exhaustive switch on `Failure` that lists the remaining cases (server, unauthorized, rateLimit, cache, unknown, the three location failures) with no wildcard, so a new `Failure` case is a compile error here.
    - `_onResultSelected`: `await _saveRecent(event.city);`. Ignore the result and emit nothing (AC-4.4). Comment: the repository logs, and navigation is the page's job.
    - `_onRecentsCleared`: `switch (state)`: on `SearchIdle() && final current` continue; on every other state, return. If `current.notice != null`, emit `current.copyWith(notice: null)` first (the F4 trick, so a second failure is a new state). Then `switch (await _clearRecents())`: `Success()` → `emit(const SearchState.idle(recents: []))`; `Err()` → `emit(current.copyWith(notice: SearchNotice.clearFailed))`.
    - `Future<List<RecentSearch>> _recentsOrEmpty() async => switch (await _getRecents()) { Success(:final value) => value, Err() => const [] };` (AC-3.3).
  - Run build_runner.
- **Tests** (`bloc_test`, mocktail mocks of the four use cases, `registerFallbackValue(london)`; `const wait = Duration(milliseconds: 450)`):
  - `'debounce is 400 ms'`.
  - `'starts in initial'`.
  - `'emits [idle(recents)] when started'`; `'emits [idle([])] when started and recents fail to load'`.
  - `'emits [loading, results] when a query settles'` (`act: add queryChanged('Lon')`, `wait`) → `[loading('Lon'), results('Lon', [london, londonOntario])]`; `verify(() => searchCities('Lon')).called(1)`.
  - `'searches once, for the last query, when typing within 400 ms'` (`'L'`, `'Lo'`, `'Lon'` added back to back) → one call, for `'Lon'`.
  - `'trims the query'` (`'  Lon '` → `loading('Lon')`).
  - `'never emits a result for a search a newer query replaced'`: completer A for `'Lon'` and an instant reply for `'Par'`. Act: add `'Lon'`, `await Future.delayed(wait)`, add `'Par'`, `await Future.delayed(wait)`, then `completerA.complete(Success([london]))`, `await pumpEventQueue()`. Expect `[loading('Lon'), loading('Par'), results('Par', …)]`.
  - `'keeps the running search when the same query arrives with a trailing space'` (Risk 1): completer for `'Lon'`. Act: `'Lon'`, wait, `'Lon '`, wait, complete. Expect `[loading('Lon'), results('Lon', …)]`, called once.
  - `'emits [idle(recents)] for an empty or whitespace query, without searching'` (seed `results`, add `'   '`) → `verifyNever(() => searchCities(any()))`.
  - `'does nothing when the query equals the current results query'` (seed `results('Lon', …)`, add `'Lon '`) → `[]`, no call.
  - `'searches again for the same query after a failure (Retry)'` (seed `failure('Lon', server)`) → `[loading, results]`.
  - `'searches again for the same query while offline'` (seed `offline('Lon', [])`).
  - `'emits noResults for Success([])'`; `'emits noResults for NotFoundFailure'`.
  - `'emits offline with the recents for NetworkFailure'`; `'emits offline with no recents when they fail to load'`.
  - For `unauthorized`, `rateLimit`, `server(statusCode: 500)`, `unknown`, `cache`: `'emits failure for <failure>'`.
  - `'saves the selected city and emits nothing'`; `'emits nothing when saving fails'` (`Err(cache)`).
  - `'emits [idle([])] when recents are cleared'` (seed `idle([recent])`).
  - `'keeps the recents and sets clearFailed when clearing fails'` (seed `idle([r])`) → `[idle([r], notice: clearFailed)]`.
  - `'shows a second clear failure as a new state'` (seed `idle([r], notice: clearFailed)`) → `[idle([r]), idle([r], notice: clearFailed)]`.
  - `'ignores recentsCleared outside idle'` (seed `results`) → `[]`, `verifyNever(clear)`.
  - `'does not overwrite a search with late recents from started'`: a completer for `getRecents`; add `started`, then `queryChanged('Lon')`; wait; complete. Expect `[loading, results]` with no trailing `idle`.
- **Covers:** AC-1.3 (`started`), AC-2.1, AC-2.2, AC-2.5, AC-3.1–3.3, AC-4.2, AC-4.4, AC-5.2 (save), AC-6.1, AC-7.1–7.3 (state side), AC-8.2, AC-8.3, spec §8, §14 "Bloc"
- **Done when:** `flutter test test/features/search/presentation/bloc` passes with `search_bloc.dart` ≥ 90 % (aim for 100 %). `grep -n "Repository\|getIt\|try\|catch\| is [A-Z]" lib/features/search/presentation/bloc/*.dart` finds nothing outside generated files.
- [x] done

### T9. Build `CitySearchField` and `SearchOfflineNotice`  · layer: presentation (widgets)
- **Files:** `lib/features/search/presentation/widgets/city_search_field.dart`, `search_offline_notice.dart`, and their tests.
- **Do:**
  - `class CitySearchField extends StatelessWidget { const new({required this.controller, required this.focusNode, required this.onChanged, required this.onClear, required this.onBack, super.key}); … }` (Open point 4). Constants: `/// The field never gets shorter than a tap target.` `static const double minHeight = 48;` and `/// The row's height in the artboards.` `static const double rowMinHeight = 64;`.
  - Build: `ConstrainedBox(constraints: const BoxConstraints(minHeight: rowMinHeight), child: Row(children: [BackButton(onPressed: onBack), const SizedBox(width: AppSpacing.s1), Expanded(child: ConstrainedBox(constraints: const BoxConstraints(minHeight: minHeight), child: TextField(…))), const SizedBox(width: AppSpacing.s4)]))`.
  - `TextField(controller:, focusNode:, autofocus: true, textInputAction: TextInputAction.search, keyboardType: TextInputType.text, autocorrect: false, textCapitalization: TextCapitalization.words, onChanged: onChanged, onSubmitted: (_) => focusNode.unfocus(), decoration: InputDecoration(hintText: l10n.searchHint, prefixIcon: const Icon(Icons.search_rounded), suffixIcon: _ClearButton(controller: controller, onClear: onClear)))`. Everything else comes from `inputDecorationTheme`.
  - `_ClearButton` (private `StatelessWidget`): `ValueListenableBuilder<TextEditingValue>(valueListenable: controller, builder: (context, value, _) => value.text.isEmpty ? const SizedBox.shrink() : AppIconButton(icon: Icons.close_rounded, tooltip: context.l10n.clearSearch, onPressed: onClear))`.
  - `class SearchOfflineNotice extends StatelessWidget { const new({super.key}); }`: `Semantics(liveRegion: true, container: true, child: Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.s4, AppSpacing.s2, AppSpacing.s4, 0), child: DecoratedBox(decoration: BoxDecoration(color: scheme.surfaceContainer, borderRadius: AppRadius.borderMd), child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4, vertical: AppSpacing.s3), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.cloud_off_rounded, color: scheme.onSurfaceVariant), const SizedBox(width: AppSpacing.s3), Expanded(child: Column(crossAxisAlignment: start, children: [Text(l10n.searchOfflineTitle, style: context.text.labelLarge?.copyWith(color: scheme.onSurface)), Text(l10n.searchOfflineBody, style: context.text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant))]))])))))`.
- **Tests** (`pumpApp`, a real `TextEditingController` / `FocusNode` disposed in `addTearDown`):
  - Field: `'shows the hint and a search icon'`; `'takes focus on its own'` (`focusNode.hasFocus` after `pump`); `'uses the search keyboard action'` (`tester.widget<TextField>(…).textInputAction`); `'hides the clear button while empty and shows it with text'` (`enterText`); `'calls onChanged as the user types'`; `'calls onClear from the clear button, labelled Clear search'` (`find.byTooltip('Clear search')` plus `find.bySemanticsLabel('Clear search')`); `'calls onBack from the back button'`; `'hides the keyboard on submit'` (`testTextInput.receiveAction(TextInputAction.search)` → focus lost); `'is at least 48 high and does not overflow at text scale 2.0 on 320 wide'` (en and hi).
  - Notice: `'shows the offline title and body'`; `'is a live region'` (`tester.getSemantics(find.byType(SearchOfflineNotice))` has `SemanticsFlag.isLiveRegion`); `'does not overflow at text scale 2.0 on 320 wide'`; `'renders in dark'`.
- **Covers:** AC-1.3 (autofocus), AC-2.6, AC-7.1 (notice), AC-9.3, §11 field and offline notice
- **Done when:** `flutter test test/features/search/presentation/widgets/city_search_field_test.dart test/features/search/presentation/widgets/search_offline_notice_test.dart` passes.
- [x] done

### T10. Build `CityResultTile` and `RecentSearchTile`  · layer: presentation (widgets)
- **Files:** `lib/features/search/presentation/widgets/city_result_tile.dart`, `recent_search_tile.dart`, and their tests.
- **Do:**
  - `class CityResultTile extends StatelessWidget { const new({required this.city, required this.query, required this.onTap, super.key}); static const double minHeight = 64; … }`.
    - `ListTile(minTileHeight: minHeight, leading: Icon(Icons.location_on_outlined, color: scheme.onSurfaceVariant), title: _MatchedName(name: city.name, query: query), subtitle: Text(PlaceLabel.of(state: city.state, country: city.country, l10n: l10n)), trailing: _CountryChip(code: city.country), onTap: onTap)`. Title and subtitle styles come from `listTileTheme` (`titleMedium`; `bodyMedium` muted). There is no `maxLines` on either, so they wrap at 2.0.
    - `_MatchedName` (private): `q = query.trim().toLowerCase()`. If `q.isNotEmpty && name.toLowerCase().startsWith(q) && q.length <= name.length`, then `Text.rich(TextSpan(children: [TextSpan(text: name.substring(0, q.length), style: const TextStyle(fontWeight: FontWeight.w700)), TextSpan(text: name.substring(q.length), style: const TextStyle(fontWeight: FontWeight.w400))]))`. Otherwise `Text(name)`. Comment: 700 / 400 follows the canvas because `title` is already 600 (Q7). `FontWeight` is a weight, not a raw size or colour.
    - `_CountryChip` (private): `ExcludeSemantics(child: DecoratedBox(decoration: BoxDecoration(color: scheme.surfaceContainer, borderRadius: AppRadius.borderSm), child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2, vertical: AppSpacing.s1), child: Text(code, style: context.text.bodySmall?.copyWith(fontWeight: FontWeight.w600, color: scheme.onSurface)))))`.
  - `class RecentSearchTile extends StatelessWidget { const new({required this.recent, required this.onTap, super.key}); static const double minHeight = 64; static const double iconSize = 20; }`: `ListTile(minTileHeight: minHeight, leading: Icon(Icons.history_rounded, size: iconSize, color: scheme.onSurfaceVariant), title: Text(recent.city.name), subtitle: Text(PlaceLabel.of(…)), onTap: onTap)`. No trailing widget (Q8).
- **Tests:**
  - `CityResultTile` (city `mumbai = City(name: 'Mumbai', state: 'Maharashtra', country: 'IN', …)` local to the test, or `london`):
    - `'bolds the matching prefix, case-insensitive'` (query `'mum'`): find the `RichText`. The first span text is `'Mum'` with w700, and the second is `'bai'` with w400.
    - `'ignores surrounding spaces in the query'` (`' mum '`).
    - `'does not bold when the name does not start with the query'` (`'bai'` and `'Mumbai, IN'`) → a plain `Text('Mumbai')` with no w700 span.
    - `'does not bold for an empty query'`.
    - `'shows State, Country and the country chip'` → `'Maharashtra, IN'` and the chip `'IN'`. Without a state (`singapore`), the subtitle is `'SG'`.
    - `'calls onTap'`.
    - `'reads as one button with the name and place'` (Open point 7): `ensureSemantics`. The node from `tester.getSemantics(find.byType(ListTile))` has `isButton`, and its label contains `'Mumbai'` and `'Maharashtra, IN'`. The chip adds no separate node (`find.bySemanticsLabel('IN')` finds nothing).
    - `'is at least 64 high'`.
    - `'wraps without overflow at text scale 2.0 on 320 wide'` (a long name such as `'Llanfairpwllgwyngyll'`, en and hi).
    - `'renders in dark'`.
  - `RecentSearchTile`: `'shows the history icon at 20 in ink-muted'`, `'shows the city and State, Country'`, `'shows only the country without a state'`, `'calls onTap'`, `'has no trailing icon'`, `'does not overflow at text scale 2.0 on 320 wide'`.
- **Covers:** AC-2.4, AC-3.1, AC-9.3, §11 tiles, Q1, Q7, Q8
- **Done when:** `flutter test test/features/search/presentation/widgets` passes.
- [x] done

### T11. Build the Search page  · layer: presentation (page)
- **Files:** `lib/features/search/presentation/pages/search_page.dart`, `test/features/search/presentation/pages/search_page_test.dart` (rewrite).
- **Do:**
  - Keep `@RoutePage()`, `class SearchPage extends StatelessWidget`, `const new({this.purpose = SearchPurpose.browse, super.key})` and the field **exactly**. Replace the placeholder doc with a real one: city search (F6, DESIGN.md §5.3 / §6.7); browse pushes City weather; pick mode pops with the `City` and the caller saves it; debounce and cancellation live in `SearchBloc`.
  - `build` → `BlocProvider(create: (_) => getIt<SearchBloc>()..add(const SearchEvent.started()), child: _SearchView(purpose: purpose))`. Make no other `getIt` call.
  - `_SearchView` (`StatefulWidget`) owns `final _controller = TextEditingController();` and `final _focusNode = FocusNode();`, disposed in `dispose`. It has these methods:
    - `_onChanged(String text) => context.read<SearchBloc>().add(SearchEvent.queryChanged(text));`
    - `_onClear() { _controller.clear(); _focusNode.requestFocus(); _onChanged(''); }`
    - `_onBack() => unawaited(context.router.maybePop());`
    - `_onCityPicked(City city) { context.read<SearchBloc>().add(SearchEvent.resultSelected(city)); switch (widget.purpose) { case SearchPurpose.browse: unawaited(context.router.push(CityWeatherRoute(lat: city.lat, lon: city.lon, city: city))); case SearchPurpose.pickHomeCity: unawaited(context.router.maybePop<City>(city)); } }`
    - `_onErrorAction(ErrorAction action, String query)`: exhaustive. `retry` → `_onChanged(query)` (AC-7.3; the query is never empty in `failure`). `search` → `_focusNode.requestFocus()` (not-found never reaches the error view, but the switch must be exhaustive). The three location actions → `break` (unreachable; add a comment).
    - `_onClearAll(int count)`: `final ok = await showConfirmDialog(context, title: l10n.clearRecentsTitle, body: l10n.clearRecentsBody(count: count), confirmLabel: l10n.clear); if (ok && mounted) context.read<SearchBloc>().add(const SearchEvent.recentsCleared());`.
  - `build`: `BlocListener<SearchBloc, SearchState>(listenWhen: (p, c) => p != c && switch (c) { SearchIdle(:final notice) => notice != null, _other states listed_ => false }, listener: (context, state) => showAppSnackBar(context, context.l10n.errorGenericTitle), child: Scaffold(body: SafeArea(child: LayoutBuilder(builder: …))))`. List every other state in the `listenWhen` switch, with no wildcard.
    - `size = AppBreakpoints.windowSizeOf(constraints.maxWidth)`. `content = Column(crossAxisAlignment: stretch, children: [if pick: _PickHomeHeader(), CitySearchField(controller:, focusNode:, onChanged: _onChanged, onClear: _onClear, onBack: _onBack), Expanded(child: _SearchBody(onCityPicked:, onClearAll:, onErrorAction:))])`.
    - Width: an exhaustive `switch (size)`: `compact => content`; `medium || expanded => Padding(padding: EdgeInsets.symmetric(horizontal: AppBreakpoints.pagePadding(size)), child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: AppBreakpoints.maxContentWidth), child: content)))`.
  - `_PickHomeHeader` (private): `Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.s12 + AppSpacing.s1, AppSpacing.s4, AppSpacing.s4, 0), child: Column(crossAxisAlignment: start, children: [Semantics(header: true, child: Text(l10n.chooseYourCity, style: context.text.titleLarge)), const SizedBox(height: AppSpacing.s1), Text(l10n.chooseCityHelper, style: context.text.bodySmall?.copyWith(color: scheme.onSurfaceVariant))]))`. The left inset lines up with the field after the 48 back button.
  - `_SearchBody` (private, `BlocBuilder<SearchBloc, SearchState>`), an exhaustive `switch (state)`:
    - `SearchInitial()` → `const SizedBox.shrink()`.
    - `SearchIdle(recents: [])` → `EmptyStateView(icon: Icons.search_rounded, title: l10n.searchEmptyTitle, body: l10n.searchEmptyBody)`.
    - `SearchIdle(:final recents)` → `_RecentsList(recents:, showClearAll: true, …)`.
    - `SearchLoading()` → `_LoadingList()`.
    - `SearchResults(:final query, :final cities)` → `ListView(children: [for (c in cities) CityResultTile(city: c, query: query, onTap: () => onCityPicked(c))])`.
    - `SearchNoResults(:final query)` → `EmptyStateView(icon: Icons.search_off_rounded, title: l10n.searchNoResultsTitle(query: query), body: l10n.searchNoResultsBody)`.
    - `SearchOffline(:final recents)` → `ListView(children: [const SearchOfflineNotice(), if (recents.isNotEmpty) ...[gap s4, _RecentsHeader(showClearAll: false), tiles]])`.
    - `SearchFailure(:final query, :final failure)` → `AppErrorView(failure: failure, failureContext: FailureContext.search, onAction: (a) => onErrorAction(a, query))`.
  - `_RecentsList` (private): `ListView(children: [Padding(horizontal: AppSpacing.s4, top: AppSpacing.s2, child: SectionHeader(title: l10n.recentSearches, actionLabel: showClearAll ? l10n.clearAll : null, onAction: showClearAll ? () => onClearAll(recents.length) : null)), for (r in recents) RecentSearchTile(recent: r, onTap: () => onCityPicked(r.city))])`. The offline branch reuses it with `showClearAll: false`, and the notice comes first.
  - `_LoadingList` (private): `AppLoader(child: Column(children: [for (var i = 0; i < _skeletonCount; i++) const CityResultTile(city: _placeholderCity, query: '', onTap: _noop)]))`, wrapped in a `SingleChildScrollView` so it scrolls at 2.0. Use `const _skeletonCount = 3;`, `const _placeholderCity = City(name: 'Placeholder', state: 'Placeholder state', country: 'XX', lat: 0, lon: 0);` and a top-level `void _noop() {}`.
  - Imports: `app_router.gr.dart` (for `CityWeatherRoute`; the generated router is already shared this way), location **domain** `City`, search domain/presentation, and core widgets. No data-layer import from any feature, and no `Navigator`.
- **Tests** (rewrite). Setup copied from `city_weather_page_test.dart`:
  - `class _MockSearchBloc extends MockBloc<SearchEvent, SearchState> implements SearchBloc;`, `class _MockStackRouter extends Mock implements StackRouter;`. In `setUpAll`, `registerFallbackValue` for `london`, `const SearchEvent.started()` and `CityWeatherRoute(lat: 0, lon: 0, city: london)`.
  - `setUp`: `await getIt.reset(); bloc = _MockSearchBloc(); router = _MockStackRouter(); when(() => router.push(any())).thenAnswer((_) async => null); when(() => router.maybePop<Object?>()).thenAnswer((_) async => true); when(() => router.maybePop<City>(any())).thenAnswer((_) async => true); getIt.registerFactory<SearchBloc>(() => bloc);` and `tearDown(getIt.reset)`.
  - `pumpPage(tester, {SearchPurpose purpose = browse, SearchState state = const SearchState.idle(recents: []), Size size = const Size(390, 844), Locale locale = en, double textScale = 1, ThemeData? theme, Flavor flavor = Flavor.dev})`: `whenListen(bloc, const Stream<SearchState>.empty(), initialState: state)`, set the view size, `addTearDown(tester.view.reset)`, then `tester.pumpApp(StackRouterScope(controller: router, stateHash: 0, child: SearchPage(purpose: purpose)), …, disableAnimations: true)` and `pump()`.
  - Cases:
    - `'defaults to the browse purpose'` (kept).
    - `'adds started when it is created'` → `verify(() => bloc.add(const SearchEvent.started())).called(1)`.
    - `'focuses the field on open'` (AC-1.3).
    - `'shows only the field before recents load'` (`initial`) → no `EmptyStateView`, no `ListTile`.
    - `'shows the recents newest first with Clear all'` (`idle([r1, r2])`) → `'RECENT SEARCHES'`, `'Clear all'`, two `RecentSearchTile`s in order.
    - `'shows the empty state when there are no recents'` → `'Search any city in the world'` and the body, with no buttons (`find.byType(AppButton)` finds nothing).
    - `'shows three skeleton tiles while loading'` → `AppLoader` and three `CityResultTile`s under it; `ensureSemantics` → `find.bySemanticsLabel('Loading')`; no `CircularProgressIndicator`.
    - `'shows one result tile per city in order'` (`results('Lon', [london, londonOntario, singapore])`).
    - `'shows no results with the quoted query'` → `'No cities match “Londn”'`.
    - `'shows the offline notice above the recents, without Clear all'` → `SearchOfflineNotice`, `'RECENT SEARCHES'`, and `find.text('Clear all')` finds nothing. Also with no recents: only the notice.
    - `'shows the search error copy and the dev hint'` (`failure('Lon', unauthorized)`, dev) → the 401 title plus the hint. With `server` → `'We couldn't search right now. Please try again.'`.
    - `'retries the failed query'` → tap `'Retry'` → `verify(() => bloc.add(const SearchEvent.queryChanged('Lon')))`.
    - `'adds queryChanged as the user types'` (`enterText(find.byType(TextField), 'Lon')`).
    - `'clears the field, keeps focus and adds an empty query'`.
    - Browse: `'saves and opens City weather when a result is tapped'` → `bloc.add(resultSelected(london))` and `router.push(captureAny())` is a `CityWeatherRoute` whose `args.city == london`, `lat`/`lon` match. The same for a recent tile.
    - Pick: `'shows the Choose your city header in pick mode'`; `'hides the header in browse mode'`; `'saves and pops with the city when a result is tapped in pick mode'` → `resultSelected(london)` plus `verify(() => router.maybePop<City>(london))`, and `verifyNever(() => router.push(any()))`. The same for a recent tile (AC-5.4).
    - `'pops with no result when back is tapped'` → `router.maybePop<Object?>()` called once.
    - `'asks before clearing the recents'`: tap `'Clear all'` → the dialog title is `'Clear recent searches?'`, and the body is `'This removes 1 recent city.'` for one recent and `'This removes all 5 recent cities.'` for five. Tapping `'Clear'` adds `recentsCleared`. In a separate test, `'Cancel'` adds nothing (`verifyNever`).
    - `'shows the clear failure once'`: `whenListen` with a `StreamController` (`idle([r])` → `idle([r], notice: clearFailed)`) → one `SnackBar` with `'Something went wrong'`. Emitting an unrelated equal state shows no second snackbar.
    - Layout: `'fills the width on a phone'` (390). `'centres a 640 column on medium and expanded'` for `Size(700, 1000)` and `Size(1194, 834)` → `tester.getSize(find.byType(CitySearchField)).width <= 640`, and its centre x is `size.width / 2` (±1).
    - `'does not overflow at text scale 2.0'` for `Size(390, 844)` and `Size(320, 568)`, for `idle` with recents, `results`, `noResults`, `offline`, `failure` and pick mode, en and hi → `takeException()` is null.
    - `'renders in Hindi'` (`hi.searchEmptyTitle`, `hi.chooseYourCity`) and `'renders in dark'`.
  - `search_page_test` must not depend on debounce timing (the bloc is mocked).
- **Covers:** AC-1.1 (regression), AC-1.2 (regression), AC-1.3, AC-2.3, AC-2.4, AC-2.6, AC-3.1, AC-3.2, AC-4.1, AC-5.1–5.4, AC-6.1, AC-7.1–7.3, AC-8.1–8.3, AC-9.1–9.3, spec §5, §9
- **Done when:** `flutter test test/features/search test/features/onboarding test/features/weather test/app/router` passes. That includes the **unchanged** tests that push `SearchRoute` (onboarding, Home, City weather) and `app_router_test.dart`. `dart run build_runner build --delete-conflicting-outputs` then `git status --porcelain lib/app/router` is empty.
- [x] done

### T12. Record the F6 decisions in the docs  · layer: docs
- **Files:** `.claude/docs/project-overview.md`, `.claude/docs/DESIGN.md`.
- **Do** (only what the user approved; by default, the spec defaults and the open points above):
  - Overview §4 F6: debounce 400 ms + `restartable`, at most 5 results, offline shows recents after a failed search, pick mode also saves a recent. §9: the search use cases are unchanged (already listed); note `SearchCities` uses location's `GeocodingRepository.search`. §10 `SearchBloc` row: `Started`, `QueryChanged` (debounce + restartable; duplicates dropped before restartable), `ResultSelected`, `RecentsCleared` (droppable). §11: `recent_searches` upsert on `{lat, lon}` and trim to `SaveRecentSearch.maxRecents` in one transaction, ordered by `searchedAt` desc then `id` desc.
  - DESIGN.md §5.3: `CitySearchField` (row 64, `onBack`), `CityResultTile` (prefix 700 / rest 400, subtitle "State, IN" with the ISO code, chip `surface-2` / `radius-sm` / `caption` w600, min height 64), `RecentSearchTile` (no trailing icon in v1), `SearchOfflineNotice` (new), the error state using `AppErrorView` in the search context (no compact variant), and the pick-mode header. §6.7: states including offline, one centred 640 column on medium/expanded, and the clear-failure snackbar. §8.2: the 14 new keys are in both ARB files, Hindi needs native review. §8.3: a note that `FailureContext.search` swaps the generic body and the network copy. §11: **v1.9 (2026-12-03): F6 Search**, summarising the above, and noting that the artboards were not compared as PNGs.
- **Tests:** none.
- **Covers:** spec §15 last item, Q4, Q6, Q7, Q8
- **Done when:** both docs are edited, and no doc names a different route contract, event list or result limit than the code.
- [x] done

### T13. Run the quality gates  · layer: all
- **Files:** none (fix whatever a gate finds).
- **Do / Done when:** every step in "Quality gates" passes. Tick spec §15 and add build notes at the end of this file.
- [x] done

## Quality gates (final task)
1. `flutter gen-l10n` and `dart run build_runner build --delete-conflicting-outputs`, then `git status --porcelain`: the generated changes are only `geocoding_api.g.dart`, `recent_search.freezed.dart`, `search_event.freezed.dart`, `search_state.freezed.dart`, `injection.config.dart` and `lib/core/l10n/gen/*`. **No** change to `app_router.gr.dart`, `app_database.g.dart` or `drift_schemas/`. Running build_runner a second time gives no diff.
2. `dart format --set-exit-if-changed lib test integration_test`
3. `flutter analyze`: 0 issues, and no new `// ignore:`.
4. `~/.pub-cache/bin/very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`. Targets: domain 100 % (the four new use cases), data ≥ 90 % (aim for 100 % for the new data source, mapper, repository and `GeocodingRemoteDataSource.search`), `search_bloc.dart` ≥ 90 %, overall ≥ 80 %. Investigate every uncovered line in the new files.
5. Goldens: **no new goldens and no `--update-goldens`** (Q14). `flutter test test/goldens` passes, and `git diff --stat test/goldens` is empty (`AppErrorView`'s default context is unchanged).
6. Greps, each finding nothing:
   - `grep -rn "Navigator\.\(push\|pop\|maybePop\)" lib/features/search`
   - `grep -rn "getIt" lib/features/search/presentation | grep -v "getIt<SearchBloc>()"`
   - `grep -rn "features/[a-z_]*/data\|features/[a-z_]*/presentation" lib/features/search | grep -v "features/search/"` (no cross-feature data/presentation import)
   - `grep -rn "package:flutter\|package:dio\|package:drift" lib/features/search/domain`
   - `grep -n "Color(0x\|EdgeInsets.all([0-9]\|BorderRadius.circular\|fontSize:\|Duration(\|Platform\." lib/features/search/presentation/pages/*.dart lib/features/search/presentation/widgets/*.dart`
   - `grep -rn " is [A-Z]\|try {\|catch" lib/features/search/presentation`
   - `grep -rn "'lang'" lib/features/location`
   - `grep -rn "package:weather_app/features" lib/core --include=*.dart | grep -v "\.config\.dart"` (Open point 2)
7. Build: `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json`.
8. Integration test: **none in F6** (Phase 9).
9. Manual device check (spec §15): Home → Search → type "Lon" → result → City weather → back (text and results kept) → clear → recents show the city. Onboarding → "Search a city instead" → pick → Home. Airplane mode → type → offline notice and recents → tap a recent → City weather from cache. Clear all → confirm → empty state. Text size at maximum, tablet emulator. If any step can't be run, say so in the build notes.

## Spec coverage check
| Acceptance criterion | Task(s) |
|---|---|
| AC-1.1 Browse entry points push `SearchRoute()` | T11 (regression: Home / City weather tests unchanged) |
| AC-1.2 Pick entry points `push<City>(SearchRoute(pickHomeCity))` | T11 (regression: onboarding / Home tests unchanged) |
| AC-1.3 Autofocus, empty field, `started` loads recents | T8, T9, T11 |
| AC-2.1 400 ms debounce, one call for the latest trimmed text | T2 (trim), T8 |
| AC-2.2 `restartable` drops the older result | T8 |
| AC-2.3 3 skeleton tiles, "Loading", no spinner | T11 |
| AC-2.4 Result tile: icon, bold prefix, "State, Country", chip, ≤ 5, API order | T1, T6, T10, T11 |
| AC-2.5 Same trimmed query → no new request | T8 (Open point 1) |
| AC-2.6 Clear button, keeps focus, back to idle | T9, T11 |
| AC-3.1 Recents header + Clear all + ≤ 10 tiles newest first | T3, T4, T10, T11 |
| AC-3.2 Empty idle state copy | T5, T11 |
| AC-3.3 Recents load failure → empty, logged | T4, T8 |
| AC-4.1 Browse tap → `resultSelected` + push `CityWeatherRoute` | T11 |
| AC-4.2 Upsert on `{lat, lon}`, moves to top, no duplicates | T3, T4, T8 |
| AC-4.3 Cap 10, oldest deleted in the same transaction | T2, T3 |
| AC-4.4 Save failure doesn't block, shows nothing | T4, T8, T11 |
| AC-5.1 Pick header copy | T5, T11 |
| AC-5.2 Pick tap → `resultSelected` + `maybePop<City>(city)`; no `SetHomeCity` | T8, T11 |
| AC-5.3 Back pops `null` | T9, T11 |
| AC-5.4 Recents with Clear all in pick mode | T11 |
| AC-6.1 No results (empty list or `NotFoundFailure`) with the quoted query | T5, T8, T11 |
| AC-7.1 `NetworkFailure` → offline notice + recents without Clear all | T5, T8, T9, T11 |
| AC-7.2 Other failures → `AppErrorView` with search copy, Retry | T5, T7, T8, T11 |
| AC-7.3 Retry re-adds `queryChanged(query)` after the debounce | T8, T11 |
| AC-8.1 Confirm dialog with plural body, destructive Clear | T5, T11 |
| AC-8.2 Clear → all rows deleted → empty state; Cancel does nothing | T3, T4, T8, T11 |
| AC-8.3 Clear failure → recents stay, snackbar once | T8, T11 |
| AC-9.1 Compact full width; medium/expanded centred 640 with page padding | T11 |
| AC-9.2 Language switch re-renders labels; names not translated | T5, T10, T11 |
| AC-9.3 No overflow at 2.0 (390 × 844, 320 × 568); tokens only, light/dark | T9, T10, T11, T13 (grep) |

## Notes for the coder
- **Syntax:** follow the codebase's constructor style: `const new({required this.x, super.key})`, freezed `const factory name(...) = ClassName;`, and `factory of(...)`. Copy from `weather_event.dart`, `favorite_toggle_state.dart`, `favorites_local_data_source.dart` and `city_weather_page.dart`.
- **D3:** `lang` is never sent; `ApiKeyInterceptor` handles the query. All copy comes from ARB. City and state names are shown as returned, in both languages.
- **D7 does not apply to recents.** Match on exact lat/lon (the unique key). Never round in the search feature.
- **D1:** search results are never cached. Don't add a cache or touch `WeatherLocalDataSource`.
- **Dependency rule:** search imports only location's **domain** (`City`, `GeocodingRepository`) and the generated router. Search domain stays pure Dart. Drift is used only in `RecentSearchesLocalDataSource`.
- **Exhaustive switches everywhere:** `Result`, `Failure`, `SearchState` (in the body, `listenWhen` and `_isCurrentQuery`), `SearchPurpose`, `ErrorAction`, `WindowSizeClass`, `FailureContext`. No wildcard where a sealed type is listed, no `is` chains, and no `try/catch` in the Bloc or widgets.
- **No helper methods that return widgets:** `_PickHomeHeader`, `_SearchBody`, `_RecentsList`, `_LoadingList`, `_ClearButton`, `_MatchedName` and `_CountryChip` are private `StatelessWidget`s.
- **No raw values:** spacing, radius and breakpoints come from tokens. The only numbers are named `static const` sizes on the widgets (`minHeight`, `rowMinHeight`, `iconSize`), as F5 did. `SearchBloc.debounce` is the one `Duration`, and it lives in the Bloc, not a widget.
- **One-shot notice:** `listenWhen` requires `previous != current`, so the Bloc clears an existing notice before setting it again (T8). This mirrors `FavoriteToggleCubit`.
- **`maybePop` generics in mocks:** the back button calls `maybePop<Object?>()` (as in `day_detail_page_test.dart`), and pick mode calls `maybePop<City>(city)`. Stub both.
- **`TextField.onChanged` doesn't fire on `controller.clear()`.** `_onClear` adds `queryChanged('')` itself.
- **Pick mode closes the Bloc right after `resultSelected`.** The save still completes, because the use-case future keeps running and the handler emits nothing. Don't await the save before popping, which would block navigation (AC-4.4).
- **Dates:** Drift stores `searchedAt` as ISO-8601 text (`build.yaml`). `Clock.now()` is UTC, so text ordering matches time ordering, and ties fall back to `id desc`.
- **Tests run in one isolate** (`very_good test`). Reset `getIt` in `setUp` / `tearDown` and the view in `addTearDown(tester.view.reset)`. Bloc tests that use `wait` take real time: keep the cases lean.
- **Not in F6:** `ConnectivityCubit` / `OfflineBanner` on Search (Phase 8), the Settings "Change home city" header (F8), the Favourites empty-state button (F7), the `north_west` fill button, single-recent delete, the Hindi `local_names`, full country names, goldens, the integration test, the Drift schema change (F7), and any change to `SearchRoute`, `app_router.dart` or native config.
- **Git:** small Conventional Commits per task, for example `feat(location): add direct geocoding search`, `feat(search): add the search domain`, `feat(search): add the recent searches data layer`, `feat(l10n): add the Search strings`, `feat(core): add PlaceLabel and the search failure context`, `feat(search): add SearchBloc`, `feat(search): add the search widgets`, `feat(search): build the Search page (F6)`, `docs: record F6 decisions`. Run the gates before each commit. Don't commit or push unless the user asks.

## Build notes
- Gates: build_runner stable on a second run, format clean, `flutter analyze` 0 issues, 1,443+ tests pass (random order), overall coverage 99.6 %, dev APK builds. No change to `app_router.gr.dart`, `app_database.g.dart`, `drift_schemas/` or goldens.
- Open point 1 (same-query skip before `restartable`), 2 (`PlaceLabel.of` takes plain values), 3 (`failureContext`), 4 (`onBack`) and 5 (race guards on `started` / `recentsCleared`) were built as the plan's defaults.
- Deviations from the plan: (a) `SectionHeader` wraps its action in `Flexible`: it overflowed by 4.9 px at 2.0 text scale on 320 wide once it had an action (first use); test added. (b) The two tiles set `minVerticalPadding: AppSpacing.s3`, because a two-line `ListTile` goes compact and ignores `minTileHeight` (it measured 60, not 64). (c) `SearchCities.call` is not `async` (lint `async_return_with_no_await`).
- Uncovered: `_noop` in `search_page.dart` (the skeleton tiles' callback, which can't be tapped).
- Not done: the manual device check (step 9). Hindi strings still need native review.

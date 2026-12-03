# Spec F6-search: Search

> Source: project-overview.md §1, §4 F6 (+ F2, F3, F4, F7, F8 where they push it), §5, §6 (flows 1, 3, 8), §7 (D3, D7), §8, §9, §10, §11, §13, §14, §15 (Phase 6) · DESIGN.md §3.1, §3.4–§3.6, §3.10, §5.1 (`AppLoader`, `AppErrorView`, `EmptyStateView`, `SectionHeader`, `ConfirmDialog`, `AppIconButton`, `AppSnackBar`), §5.3, §6.7, §6.11, §7, §8.1–§8.3, §9 · CLAUDE.md "Architecture rules", "State management", "Routing", "Product decisions", "UI rules", "Accessibility & localization", "Testing" · Specs F2-onboarding.md, F3-home.md, F4-city-weather.md, F5-day-detail.md (and their plans) · Canvas artboards `SearchRecents`, `SearchResults`, `SearchNoResults`, `SearchEmpty`, `SearchLoading`, `SearchError`, `SearchOffline`, `SearchPickHome`, `ClearRecents`, `ChangeHomeCity` (read from the "Weather App — UI" canvas) · Status: draft · Written: 2026-12-03

## 1. Goal

Search lets the user find any city in the world by name and open its weather. As the user types, the app waits about 400 ms after the last keystroke, then asks OpenWeather's direct geocoding API. If a newer query starts, the older one is dropped. Results show the city, state and country, with the typed prefix in bold. When the field is empty, the screen shows the last 10 cities the user picked (stored in Drift), with "Clear all". Tapping a result or a recent city saves it as a recent search. In browse mode it then opens City weather (F4). In pick mode (onboarding, Home's "Search a city") it returns the `City` to the caller, which saves it as the home city. Every state is designed: idle (recents or the empty state), loading (skeleton tiles), results, no results, offline and error. In the template, F6 demonstrates the §1 pattern **"Debounced search with cancellation"** (`SearchBloc.QueryChanged` = debounce + `restartable()`). It is also the reference for a **typed route result** (`push<City>` / `maybePop<City>`) and for a **capped, ordered Drift list with upsert** (`recent_searches`, last 10).

## 2. Scope

**In:**
- Replace the F2 placeholder `SearchPage` (`features/search/presentation/pages/search_page.dart`) with the real screen at the existing route `/search`. The constructor stays `SearchPage({SearchPurpose purpose = SearchPurpose.browse, Key? key})`. It returns `City?`.
- **Location feature (geocoding):** `GeocodingApi.direct`, `GeocodingRemoteDataSource.search`, and `GeocodingRepository.search` + impl (§7). The overview §11 says Search reaches geocoding through location's domain contract.
- **Search feature, domain:** `RecentSearch` entity, `RecentSearchesRepository` contract, use cases `SearchCities`, `GetRecentSearches`, `SaveRecentSearch`, `ClearRecentSearches` (§6).
- **Search feature, data:** `RecentSearchesLocalDataSource` (Drift `recent_searches`, v1 table as is), `recent_search_mapper.dart`, `RecentSearchesRepositoryImpl` (§7).
- **Search feature, presentation:** `SearchBloc` (+ `SearchEvent`, `SearchState`), `SearchPage`, and the widgets `CitySearchField`, `CityResultTile`, `RecentSearchTile`, `SearchOfflineNotice` (§5).
- Core: `FailureCopy` gains a search context so the error copy fits Search (§13, Open question 6). `place_label.dart` formatter for "State, Country" (Open question 1).
- New ARB keys (en + hi) in §10, test fixtures, and all tests in §14. The placeholder `search_page_test.dart` is rewritten.

**Out (deferred / not built):**
- The app-wide `OfflineBanner` strip ("You're offline · Search needs a connection" on the `SearchOffline` artboard) and `ConnectivityCubit`: **Phase 8**. F6 shows offline only after a search fails with `NetworkFailure` (Open question 5).
- The Settings "Home city" entry and the `ChangeHomeCity` variant of the header ("Change home city" / "Used when location is off. Current: Pune."): **F8 / Phase 8**. F6 builds only `SearchPurpose.pickHomeCity` with the onboarding header (Open question 9).
- The Favourites empty state's "Search a city" button: **F7 / Phase 7**.
- The trailing `north_west` "fill field" button on `RecentSearchTile` (DESIGN.md §5.3 marks it optional; Open question 8).
- Deleting a single recent search (swipe or long press). Neither the docs nor the canvas ask for it.
- Hindi city names from `local_names` (F3 Open question 20: names are shown as returned). Full country names (Open question 1).
- Geolocation-biased results, "use my location" inside Search, autocomplete from recents while typing. Not asked for.
- Goldens beyond DESIGN.md §9 (Open question 14). Integration test and CI: **Phase 9**.
- No Drift schema change. The v1 → v2 migration is F7.

## 3. Dependencies

Already built and assumed (verified in `lib/` and `test/` on 2026-12-03):
- **Phase 2:** Atmos tokens (`AppSpacing`, `AppRadius.borderMd` / `borderSm`, `AppBreakpoints.windowSizeOf` / `pagePadding` / `maxContentWidth`), `context.colors` / `context.text`, the `inputDecorationTheme` (filled `surface-2`, `radius-full`, no border, 2 dp `primary` focus ring), `listTileTheme` (min height 56), `dialogTheme`, `snackBarTheme`. Core widgets `AppLoader` (Skeletonizer, reads "Loading"), `AppErrorView(failure:, onAction:)` → `EmptyStateView`, `EmptyStateView(icon:, title:, body:, primaryAction:, secondaryAction:, hint:)`, `SectionHeader(title:, actionLabel:, onAction:)`, `showConfirmDialog(context, title:, body:, confirmLabel:, isDestructive:)`, `AppIconButton` (48 × 48, required `tooltip`), `showAppSnackBar`. `FailureCopy.of(failure, l10n)` and `ErrorAction`. Core error types (`Result`, `Failure`, `AppException`, `guardResult`, `guardRequest`), the shared Dio with ApiKey → Retry → Talker → ErrorMapper interceptors. `Clock` / `SystemClock`, `AppLogger`. l10n (`context.l10n`), `arb_test.dart`, `pumpApp` (`textScale`, `disableAnimations`, `locale`), `FakeClock`.
- **Phase 3:** Drift `AppDatabase` v1 with `RecentSearches` (`RecentSearchRow`: `id`, `name`, `state?`, `country`, `lat`, `lon`, `searchedAt`; unique on `{lat, lon}`), schema snapshot `drift_schemas/app_database/` v1 and the migration test.
- **F2:** `City` (`name`, `country` = ISO 3166 alpha-2, `lat`, `lon`, `state?`). `SearchPurpose { browse, pickHomeCity }` (search domain). Root route `AutoRoute(page: SearchRoute.page, path: '/search')`, `SearchRoute({SearchPurpose purpose = SearchPurpose.browse})`. `OnboardingPage._pickHomeCity` pushes `push<City>(SearchRoute(purpose: SearchPurpose.pickHomeCity))` and calls `OnboardingCubit.homeCityPicked(city)` on a non-null result (F2 Open question 2: **the caller saves the home city**).
- **F3:** `GeocodingApi` (`reverse` only, `@lazySingleton`, `@RestApi()`), `CityDto` (`name`, `country`, `lat`, `lon`, `state?`; `local_names` ignored), `CityDtoToEntity.toEntity()`, `GeocodingRemoteDataSource.cityAt` (with `reverseLimit = 1`), `GeocodingRepository.cityAt` + `GeocodingRepositoryImpl` (`@LazySingleton(as:)`). Fixtures `reverse_geocoding*.json`. `HomePage` pushes `SearchRoute()` from its search icon and "Search again", and `push<City>(SearchRoute(purpose: pickHomeCity))` from the no-location empty state and the location sheet, then `WeatherEvent.homeCityPicked(city)`.
- **F4:** `CityWeatherPage` / `CityWeatherRoute({required double lat, required double lon, required City city})`, a root route at `/city/:lat/:lon`. `CityWeatherPage` "Search again" pushes `SearchRoute()`. The F4 data-source pattern (`FavoritesLocalDataSource._guard` → `CacheException`) and repository pattern (`guardResult`, stream errors logged).
- `bloc_concurrency` and `stream_transform` are in `pubspec.yaml` (locked stack).

Missing from the codebase, and needed by F6:
- Everything listed under **In** in §2. `features/search/data/` holds only `.gitkeep`.
- No ARB keys for the search empty, no-results, offline or error states, the pick-mode header, the clear-recents dialog or the field's clear button (§10).
- The artboard PNGs (`.claude/docs/design/screens/*.png`) are not in the repo (`.claude/docs/design/` doesn't exist). This spec was checked against the canvas artboards listed in the header, read directly from the canvas files. Differences from DESIGN.md are listed in §16.

## 4. User stories and acceptance criteria

**US-1: Open Search.**
- AC-1.1 Given Home's app bar search icon, Home's or City weather's "Search again", when tapped, then `SearchRoute()` (browse) is pushed (existing F3/F4 behaviour, regression-tested).
- AC-1.2 Given Onboarding's "Search a city instead" or Home's "Search a city" (empty state and location sheet), when tapped, then `push<City>(SearchRoute(purpose: SearchPurpose.pickHomeCity))` is pushed (existing F2/F3 behaviour).
- AC-1.3 When Search opens, the field has focus and the keyboard is up (`autofocus: true`), the field is empty, and the recent searches load (`SearchEvent.started()`).

**US-2: Type and see results (debounce + cancellation).**
- AC-2.1 Given the user types, when no keystroke follows for **400 ms** (`SearchBloc.debounce`), then exactly one `SearchCities(query)` call runs for the latest trimmed text. Typing "P", "Pu", "Pun" within 400 ms makes **one** request, for "Pun".
- AC-2.2 Given a search is in flight, when a newer non-empty query passes the debounce, then the older handler is cancelled (`restartable()`). Its result is never emitted, even if it arrives later.
- AC-2.3 While the request runs, the list shows **3 skeleton result tiles** (`AppLoader` over placeholder `CityResultTile`s), never a centred spinner. Screen readers hear "Loading".
- AC-2.4 Given results arrive, then one `CityResultTile` per `City` shows, in the API's order (at most 5, `GeocodingRemoteDataSource.directLimit`): location icon, city name with the case-insensitive matching prefix in bold, "State, Country" in `ink-muted` (state omitted when null), and a trailing country-code chip (`surface-2`, `radius-sm`, `caption`, for example "IN"). No flag emoji.
- AC-2.5 Given the trimmed query equals the query of the current `loading`, `results` or `noResults` state (for example a trailing space was added), then no new request is made.
- AC-2.6 Given the field is not empty, then a trailing clear button (`close_rounded`, `AppIconButton`, tooltip "Clear search") shows. Tapping it empties the field, keeps focus, and returns to the idle state (recents) after the debounce.

**US-3: Recent searches (idle).**
- AC-3.1 Given the query is empty and recents exist, then a `SectionHeader` "Recent searches" with the action "Clear all" shows above up to 10 `RecentSearchTile`s, newest first (`searchedAt` desc): history icon (`history_rounded`, 20, `ink-muted`), city (`title`), "State, Country" (`body`, `ink-muted`).
- AC-3.2 Given the query is empty and there are no recents, then `EmptyStateView` shows: `search_rounded` icon, title "Search any city in the world", body "Type a city name. Your recent searches will show up here." No buttons.
- AC-3.3 Given recents fail to load (`CacheFailure`), then the idle state shows as if there were none (AC-3.2). The failure is logged by the repository, not shown.

**US-4: Pick a city (browse mode).**
- AC-4.1 Given `SearchPurpose.browse`, when the user taps a result or a recent tile, then `SearchEvent.resultSelected(city)` is added, and `context.router.push(CityWeatherRoute(lat: city.lat, lon: city.lon, city: city))` is called. Search stays under City weather in the stack, so back returns to Search with its text and results.
- AC-4.2 `resultSelected` saves the city through `SaveRecentSearch`: a new city is inserted with `searchedAt = clock.now()`. A city already in recents (same `lat`, `lon`) has its `name`, `state`, `country` and `searchedAt` updated and moves to the top. No duplicate rows.
- AC-4.3 After a save, at most **10** rows remain. The oldest (`searchedAt` asc, then `id` asc) are deleted in the same transaction.
- AC-4.4 A failed save (`CacheFailure`) does not block navigation and shows nothing. The repository logs it.

**US-5: Pick a city (pick mode).**
- AC-5.1 Given `SearchPurpose.pickHomeCity`, then above the field row the page shows the title "Choose your city" (`title-lg`) and the helper "This city will be used when location is off" (`caption`, `ink-muted`) (DESIGN.md §5.3; Open question 10).
- AC-5.2 When the user taps a result or a recent tile, then `resultSelected(city)` is added (the city is saved as a recent, AC-4.2), and the page pops with `context.router.maybePop<City>(city)`. Search never calls `SetHomeCity`; the caller does (F2 Open question 2).
- AC-5.3 Given the user leaves with the back button or system back, then the route pops with `null` and the caller does nothing (F2 AC-6.3, F3).
- AC-5.4 Recents show in pick mode too, with "Clear all" (Open question 11).

**US-6: No results.**
- AC-6.1 Given the API returns an empty list (or `NotFoundFailure`), then `EmptyStateView` shows: `search_off_rounded` icon, title "No cities match “{query}”" (the trimmed query, curly quotes), body "Check the spelling or try a nearby larger city." No buttons.

**US-7: Offline and errors.**
- AC-7.1 Given the search fails with `NetworkFailure`, then the page shows `SearchOfflineNotice` (an inline `surface-2` card, `radius-md`, `cloud_off_rounded` icon, title "Can't search while offline", body "Your recent cities still open with their saved weather.") above the "Recent searches" list without "Clear all" (artboard `SearchOffline`). With no recents, only the notice shows. Tapping a recent behaves as AC-4.1 / AC-5.2.
- AC-7.2 Given any other failure, then `AppErrorView` shows with the search copy from `FailureCopy.of(failure, l10n, context: FailureContext.search)` (§13): 401 "Weather service unavailable" (+ dev hint in dev), 429 "Too many requests", 5xx / unknown / cache "Something went wrong" / "We couldn't search right now. Please try again.". The primary button is "Retry".
- AC-7.3 "Retry" adds `queryChanged(currentQuery)` again, which runs after the debounce (Open question 4). It never runs for an empty query.

**US-8: Clear recents.**
- AC-8.1 Tapping "Clear all" opens `ConfirmDialog`: title "Clear recent searches?", body "This removes all {count} recent cities." ("This removes 1 recent city." for one), actions "Cancel" · "Clear" (destructive, `danger`).
- AC-8.2 "Clear" adds `SearchEvent.recentsCleared()`. On success all rows are deleted and the idle state shows the empty state (AC-3.2). "Cancel", back and a scrim tap change nothing.
- AC-8.3 Given the clear fails (`CacheFailure`), then the recents stay and a snackbar shows "Something went wrong" (`errorGenericTitle`), once.

**US-9: Layout, language and units.**
- AC-9.1 Compact (< 600): full width, list rows padded `AppSpacing.s4`/`s5` as in the artboards. Medium and expanded (≥ 600): one column, max width `AppBreakpoints.maxContentWidth` (640), centred, padding from `pagePadding` (Open question 12). The route covers the shell (no navigation rail), like City weather and Day detail.
- AC-9.2 Switching the app language re-renders every label. City names are not translated (Open question 1). Units don't apply.
- AC-9.3 Nothing overflows at text scale 2.0 on 390 × 844 or 320 × 568. Light and dark use tokens only.

## 5. Screens and states

### Search `/search`
Artboards: `SearchRecents`, `SearchResults`, `SearchNoResults`, `SearchEmpty`, `SearchLoading`, `SearchError`, `SearchOffline`, `SearchPickHome`, `ClearRecents`, `ClearRecentsDark` (DESIGN.md §6.11). `ChangeHomeCity` is F8.

`SearchPage({SearchPurpose purpose = SearchPurpose.browse, Key? key})` (`@RoutePage()`, `StatelessWidget`):
- `BlocProvider(create: (_) => getIt<SearchBloc>()..add(const SearchEvent.started()), child: _SearchView(purpose: purpose))`. No other `getIt` call.
- `_SearchView` is a `StatefulWidget` that owns the `TextEditingController` and `FocusNode` (UI state only). `onChanged` → `SearchEvent.queryChanged(text)`.
- `Scaffold(body: SafeArea(child: LayoutBuilder(...)))`. No `AppBar` widget: the top area is drawn as in the artboards:
  1. Pick mode only: `_PickHomeHeader`: "Choose your city" (`titleLarge`) and the helper (`bodySmall`, `ink-muted`), indented to line up with the field (after the 48 back button).
  2. `CitySearchField(controller:, focusNode:, onChanged:, onClear:)` row, height 64: `BackButton` (48, `context.router.maybePop()`) + the field.
  3. The body, switched exhaustively on `SearchState` (below), in a `CustomScrollView` / `ListView`, constrained to 640 and centred on medium and expanded.
- `BlocListener<SearchBloc, SearchState>` shows the clear-failure snackbar once (§8 `notice`).
- Selecting a city: private `_onCityPicked(City city)` adds `resultSelected(city)` then `switch (purpose)`: `browse` → `push(CityWeatherRoute(...))`; `pickHomeCity` → `maybePop<City>(city)`. Exhaustive switch, `context.router` only.
- Private widget classes, not helper methods that return widgets.

**States:**

| `SearchState` | UI | Artboard |
|---|---|---|
| `initial` | Field only, empty body (recents load in a few ms) | — |
| `idle(recents: [..])` | `SectionHeader` "Recent searches" + "Clear all", `RecentSearchTile`s | `SearchRecents` |
| `idle(recents: [])` | `EmptyStateView` "Search any city in the world" | `SearchEmpty` |
| `loading(query)` | `AppLoader` around 3 placeholder `CityResultTile`s | `SearchLoading` |
| `results(query, cities)` | `CityResultTile`s with the prefix in bold | `SearchResults`, `SearchPickHome` |
| `noResults(query)` | `EmptyStateView` "No cities match “query”" | `SearchNoResults` |
| `offline(query, recents)` | `SearchOfflineNotice` + "Recent searches" (no "Clear all") + `RecentSearchTile`s | `SearchOffline` |
| `failure(query, failure)` | `AppErrorView` (search context), Retry | `SearchError` |
| Stale | Not applicable: nothing is cached; results are always live | — |

**Layout per breakpoint** (`LayoutBuilder` + `AppBreakpoints.windowSizeOf(width)`, never `Platform`):

| Class | Column | Padding |
|---|---|---|
| Compact < 600 | full width | 16 (list tiles use `ListTile` padding) |
| Medium 600–839 | max 640, centred | 24 |
| Expanded ≥ 840 | max 640, centred | 32 |

### `CitySearchField` (`search/presentation/widgets/city_search_field.dart`)
- `const` constructor. Inputs: `TextEditingController controller`, `FocusNode focusNode`, `ValueChanged<String> onChanged`, `VoidCallback onClear`.
- Row: `BackButton` (tooltip from `MaterialLocalizations`), `AppSpacing.s1`, `Expanded(TextField)`. `TextField`: `autofocus: true`, `textInputAction: TextInputAction.search`, `keyboardType: TextInputType.text`, `autocorrect: false`, `textCapitalization: TextCapitalization.words`, decoration from the theme plus `hintText: l10n.searchHint`, `prefixIcon: Icon(Icons.search_rounded)`, and a `suffixIcon` `AppIconButton(icon: Icons.close_rounded, tooltip: l10n.clearSearch)` only while the text is not empty (`ValueListenableBuilder` on the controller). Height at least 48 (`static const double minHeight = 48`), grows with the text scale.
- `onSubmitted` only hides the keyboard; the debounce already runs the search (Open question 4).

### `CityResultTile` (`widgets/city_result_tile.dart`)
- `const` constructor. Inputs: `City city`, `String query`, `VoidCallback onTap`.
- `ListTile(minVerticalPadding:, leading: Icon(Icons.location_on_outlined, color: ink-muted), title: Text.rich(...), subtitle: Text(placeLabel), trailing: _CountryChip(code: city.country), onTap:)`. Min height 64 (artboard), `static const double minHeight = 64`.
- Title: `titleMedium`. When `city.name.toLowerCase().startsWith(query.trim().toLowerCase())` and the query isn't empty, the first `query.length` characters use `FontWeight.w700`, the rest `FontWeight.w400` (artboard; Open question 7). Otherwise the whole name is `titleMedium` as is.
- `_CountryChip`: `surface-2` (`colorScheme.surfaceContainer`), `AppRadius.borderSm`, padding `AppSpacing.s2` horizontal × `AppSpacing.s1` vertical (the canvas draws 2 dp, which has no token), `bodySmall` w600. Excluded from semantics (the code is in the label).
- Semantics: the `ListTile` merges its texts and is a button ("Mumbai, Maharashtra, IN"). The prefix bolding doesn't change what is read.

### `RecentSearchTile` (`widgets/recent_search_tile.dart`)
- `const` constructor. Inputs: `RecentSearch recent`, `VoidCallback onTap`.
- `ListTile`: leading `Icon(Icons.history_rounded, size: 20, color: ink-muted)`, title `city.name` (`titleMedium`), subtitle place label (`bodyMedium`, `ink-muted`). No trailing icon in v1 (Open question 8). Min height 64.

### `SearchOfflineNotice` (`widgets/search_offline_notice.dart`)
- `const` constructor, no inputs. `Container` with `surface-2`, `AppRadius.borderMd`, padding `AppSpacing.s4` × `AppSpacing.s3`, margin `AppSpacing.s4` horizontal / `AppSpacing.s2` top. Row: `cloud_off_rounded` (`ink-muted`), `AppSpacing.s3`, column of title (`labelLarge`, `ink`) and body (`bodyMedium`, `ink-muted`).
- `Semantics(liveRegion: true, container: true)` so it is announced when it appears (artboard `role="status"`).

### Skeleton (loading)
- `AppLoader(child: Column(children: List.generate(3, (_) => CityResultTile(city: _placeholderCity, query: '', onTap: _noop))))`. `_placeholderCity` is a private const in the page (for example `City(name: 'Placeholder', state: 'Placeholder state', country: 'XX', lat: 0, lon: 0)`), like `WeatherBundle.placeholder()`. Taps are disabled while loading.

## 6. Domain

**Entities**
- New `features/search/domain/entities/recent_search.dart`: `@freezed RecentSearch({required City city, required DateTime searchedAt})` (overview §8). `searchedAt` is UTC. Pure Dart.
- Existing, unchanged: `City` (location), `SearchPurpose` (search).

**Repository contracts**
- Changed (location): `GeocodingRepository` gains
  `Future<Result<List<City>>> search(String query);`
  "Cities whose name matches [query], in the API's order. An empty list when there are none." The F3 doc comment ("F6 adds name search") is updated. This adds to a public contract that F3 marked for F6.
- New (search): `features/search/domain/repositories/recent_searches_repository.dart`:
  ```dart
  abstract interface class RecentSearchesRepository {
    /// The saved searches, newest first, at most [limit].
    Future<Result<List<RecentSearch>>> recent({required int limit});
    /// Saves [city] as the newest search (or moves it to the top), then keeps only the newest [keep].
    Future<Result<void>> save(City city, {required int keep});
    /// Deletes every saved search.
    Future<Result<void>> clear();
  }
  ```
  Open question 13 covers the name.

**Use cases** (one class per action, `@injectable`, one public `call()`):

| Use case | Signature | Rules |
|---|---|---|
| `SearchCities` (new, `search/domain/usecases/search_cities_use_case.dart`) | `Future<Result<List<City>>> call(String query)` | Trims the query. Empty after trimming → `Success([])` without calling the repository. Otherwise `GeocodingRepository.search(trimmed)`. Passes the result through unchanged (no sorting or de-duplication; Open question 3) |
| `GetRecentSearches` (new) | `Future<Result<List<RecentSearch>>> call()` | `repository.recent(limit: SaveRecentSearch.maxRecents)` |
| `SaveRecentSearch` (new) | `Future<Result<void>> call(City city)` | `static const maxRecents = 10` (the single source of the cap). `repository.save(city, keep: maxRecents)` |
| `ClearRecentSearches` (new) | `Future<Result<void>> call()` | `repository.clear()` |

- `SearchCities` lives in the search feature and imports location's **domain** (`GeocodingRepository`, `City`) only, which the dependency rule allows.
- Failures used: `NetworkFailure`, `UnauthorizedFailure`, `RateLimitFailure`, `ServerFailure`, `NotFoundFailure`, `UnknownFailure` (search); `CacheFailure` (recents). No new failure type.
- Pure logic with cases to test: `SearchCities` with `""`, `"   "`, `"  Pune "` (→ `"Pune"`), success, each failure passed through. The cap lives in `SaveRecentSearch`; the trimming of old rows happens in the data source transaction (§7) with the `keep` value from the domain.

## 7. Data

**Endpoint:** `GET /geo/1.0/direct?q={query}&limit={limit}` (overview §11). `appid` and `units=metric` are added by `ApiKeyInterceptor` (units is ignored by geocoding). `lang` is never sent (D3). The response is a JSON array of the same shape as reverse geocoding (`name`, `local_names`, `lat`, `lon`, `country`, `state?`). An unknown name returns `[]` with 200.

**Retrofit client (location):** `GeocodingApi` gains
```dart
@GET('/geo/1.0/direct')
Future<List<CityDto>> direct(@Query('q') String query, @Query('limit') int limit);
```
Regenerate `geocoding_api.g.dart`. The class doc ("F6 adds the name search") is updated.

**DTO / mapper:** reuse `CityDto` and `CityDtoToEntity.toEntity()`. No new DTO.

**Remote data source (location):** `GeocodingRemoteDataSource`
- `static const directLimit = 5` (OpenWeather's maximum; Open question 2).
- `Future<List<CityDto>> search(String query) => guardRequest(() => _api.direct(query, directLimit));` An empty list is returned as is (not a `NotFoundException`). Errors become typed `AppException`s through `guardRequest` (401 → `UnauthorizedException`, 429 → `RateLimitException`, 5xx → `ServerException`, timeout/no connection → `NetworkException`, unreadable body → `ServerException`).

**Repository (location):** `GeocodingRepositoryImpl.search(String query) => guardResult(() async => (await _remote.search(query)).map((d) => d.toEntity()).toList());`

**Local data source (search):** new `features/search/data/datasources/recent_searches_local_data_source.dart`, `@lazySingleton RecentSearchesLocalDataSource(AppDatabase)`. The only class that touches `recent_searches`. Every method wraps errors in `CacheException` (F4 `_guard` pattern).
- `Future<List<RecentSearchRow>> newest({required int limit})`: `ORDER BY searchedAt DESC, id DESC LIMIT limit`.
- `Future<void> upsert({required String name, String? state, required String country, required double lat, required double lon, required DateTime searchedAt, required int keep})`: in **one transaction**:
  1. `insert(..., onConflict: DoUpdate((_) => RecentSearchesCompanion(name:, state:, country:, searchedAt:), target: [t.lat, t.lon]))`, so the `{lat, lon}` unique key makes it an update, not a second row;
  2. delete every row whose `id` is not in the newest `keep` (`ORDER BY searchedAt DESC, id DESC`).
- `Future<void> clear()`: `delete(recentSearches).go()`.

**Mapper (search):** new `features/search/data/mappers/recent_search_mapper.dart`: `extension RecentSearchRowToEntity on RecentSearchRow { RecentSearch toEntity() }` → `RecentSearch(city: City(name:, state:, country:, lat:, lon:), searchedAt: searchedAt.toUtc())`.

**Repository impl (search):** new `features/search/data/repositories/recent_searches_repository_impl.dart`, `@LazySingleton(as: RecentSearchesRepository) RecentSearchesRepositoryImpl(this._local, this._clock, this._logger)`:
- `recent` → `guardResult(...)` mapping rows; on `Err` logs with `AppLogger.error` (the Bloc can't log).
- `save` → `guardResult(() => _local.upsert(..., searchedAt: _clock.now(), keep: keep))`; logs on `Err`.
- `clear` → `guardResult(_local.clear)`.
- Recents match on **exact** lat/lon as geocoding returned them, not on the D7 rounding (same rule as favourites).

**Drift:** no schema change. `AppDatabase.schemaVersion` stays 1. No `make-migrations` run needed; the existing schema test must stay green.

**SharedPreferences:** none. **Cache rules:** D1 and D7 don't apply to search results (never cached, Open question 15). The weather for a picked city is loaded by City weather (F4) with D1/D7.

## 8. State management

`SearchBloc` (`features/search/presentation/bloc/search_bloc.dart`), `@injectable`, created per page. It depends on `SearchCities`, `GetRecentSearches`, `SaveRecentSearch` and `ClearRecentSearches` only (no repository, data source or `getIt`).

**Events** (`search_event.dart`, freezed sealed union):

| Event | Transformer | Meaning |
|---|---|---|
| `SearchEvent.started()` → `SearchStarted` | sequential (default) | Load recents once. **Not in overview §10's list** (Open question 4) |
| `SearchEvent.queryChanged(String query)` → `SearchQueryChanged` | `debounceRestartable(SearchBloc.debounce)`: `stream_transform`'s `debounce(400 ms)`, then `bloc_concurrency`'s `restartable()` | The field text changed (also Retry and Clear) |
| `SearchEvent.resultSelected(City city)` → `SearchResultSelected` | sequential | A result or recent was tapped; save it as a recent |
| `SearchEvent.recentsCleared()` → `SearchRecentsCleared` | `droppable()` | Confirmed "Clear all" |

`static const debounce = Duration(milliseconds: 400);` on `SearchBloc`. The transformer is a private top-level function:
```dart
EventTransformer<E> _debounceRestartable<E>(Duration d) =>
    (events, mapper) => restartable<E>().call(events.debounce(d), mapper);
```

**States** (`search_state.dart`, freezed sealed union):
```dart
const factory SearchState.initial() = SearchInitial;
const factory SearchState.idle({required List<RecentSearch> recents, SearchNotice? notice}) = SearchIdle;
const factory SearchState.loading({required String query}) = SearchLoading;
const factory SearchState.results({required String query, required List<City> cities}) = SearchResults;
const factory SearchState.noResults({required String query}) = SearchNoResults;
const factory SearchState.offline({required String query, required List<RecentSearch> recents}) = SearchOffline;
const factory SearchState.failure({required String query, required Failure failure}) = SearchFailure;
```
`enum SearchNotice { clearFailed }` (one-shot, F4 `notice` pattern: the listener shows it, and the next emission drops it).

**Flows (emission sequences):**
- `started`: `GetRecentSearches()` → `Success(list)` → `[idle(recents: list)]`; `Err(_)` → `[idle(recents: [])]` (AC-3.3).
- `queryChanged(q)`, `t = q.trim()`:
  - `t` empty → `GetRecentSearches()` → `[idle(recents)]` (or `idle([])` on `Err`).
  - `t` equals the `query` of the current `loading` / `results` / `noResults` → no emission (AC-2.5).
  - else → `[loading(t)]`, then `SearchCities(t)`:
    - `Success([])` → `[noResults(t)]`
    - `Success(list)` → `[results(t, list)]`
    - `Err(NetworkFailure)` → `GetRecentSearches()` → `[offline(t, recents)]` (empty recents on `Err`)
    - `Err(NotFoundFailure)` → `[noResults(t)]`
    - `Err(other)` → `[failure(t, other)]`
    The failure branch is an exhaustive `switch` on `Failure` (location failures fall into `failure`; they can't happen here).
  - A newer `queryChanged` after the debounce cancels the running handler (`restartable`), so a late result is never emitted (AC-2.2).
- `resultSelected(city)`: `await SaveRecentSearch(city)`; no emission on either outcome (navigation is done by the page; AC-4.4). The next `queryChanged('')` reloads the recents, so the saved city appears when the user comes back and clears the field.
- `recentsCleared`: `ClearRecentSearches()` → `Success` → `[idle(recents: [])]`; `Err` → `[idle(recents: <current recents>, notice: SearchNotice.clearFailed)]`.

Navigation stays in the widget (`context.router`), not in the Bloc (Open question 4). No `try/catch` in the Bloc; the use cases return `Result`.

Overview §10's `SearchBloc` row lists `QueryChanged`, `ResultSelected`, `RecentsCleared`. F6 adds `Started` (Open question 4) and updates the row.

## 9. Navigation

- Route: the existing root `AutoRoute(page: SearchRoute.page, path: '/search')`. No change to `app_router.dart`; `app_router.gr.dart` must not change (the constructor stays the same). Run build_runner to confirm.
- **Argument:** `SearchPurpose purpose` (typed, default `browse`). **Result:** `City?` (the page pops with a `City` only in pick mode).
- **Entry points:** Home search icon, Home / City weather "Search again" (browse); Onboarding "Search a city instead", Home empty-state and location-sheet "Search a city" (pick). Later: Favourites empty state (F7, browse), Settings home city (F8, pick).
- **Exits:**
  - Browse, result or recent tapped → `context.router.push(CityWeatherRoute(lat: city.lat, lon: city.lon, city: city))`. Search stays below (Open question 16).
  - Pick, result or recent tapped → `context.router.maybePop<City>(city)`.
  - Back button / system back → `context.router.maybePop()` (result `null`).
- No guard. `context.router` only, never `Navigator.push`. (`showConfirmDialog` uses `showDialog` / `Navigator.pop` internally, which is the existing core helper.)

## 10. Copy and localization

Existing keys used: `searchHint` ("Search for a city", the field hint and the label), `recentSearches`, `clearAll`, `cancel`, `retry`, `loading`, `errorUnauthorizedTitle` / `Body` / `DevHint`, `errorRateLimitTitle` / `Body`, `errorGenericTitle` (also the clear-failed snackbar), `errorNetworkTitle`. The back button tooltip comes from `MaterialLocalizations`.

New keys (all **new**; Hindi drafts **need native review**):

| Key | EN | HI |
|---|---|---|
| `chooseYourCity` | Choose your city | अपना शहर चुनें |
| `chooseCityHelper` | This city will be used when location is off | लोकेशन बंद होने पर इस शहर का इस्तेमाल होगा |
| `clearSearch` | Clear search | खोज साफ़ करें |
| `searchEmptyTitle` | Search any city in the world | दुनिया का कोई भी शहर खोजें |
| `searchEmptyBody` | Type a city name. Your recent searches will show up here. | शहर का नाम लिखें। आपकी हाल की खोजें यहाँ दिखेंगी। |
| `searchNoResultsTitle` | No cities match “{query}” | “{query}” से मेल खाता कोई शहर नहीं मिला |
| `searchNoResultsBody` | Check the spelling or try a nearby larger city. | वर्तनी जाँचें या पास का कोई बड़ा शहर खोजें। |
| `searchOfflineTitle` | Can't search while offline | ऑफ़लाइन होने पर खोज नहीं हो सकती |
| `searchOfflineBody` | Your recent cities still open with their saved weather. | आपके हाल के शहर सहेजे गए मौसम के साथ अब भी खुलते हैं। |
| `searchErrorBody` | We couldn't search right now. Please try again. | अभी खोज नहीं हो सकी। कृपया फिर कोशिश करें। |
| `clearRecentsTitle` | Clear recent searches? | हाल की खोजें हटाएँ? |
| `clearRecentsBody` | `{count, plural, =1{This removes 1 recent city.} other{This removes all {count} recent cities.}}` | `{count, plural, =1{इससे 1 हाल का शहर हट जाएगा।} other{इससे सभी {count} हाल के शहर हट जाएँगे।}}` |
| `clear` | Clear | हटाएँ |
| `placeStateCountry` | {state}, {country} | {state}, {country} |

- Placeholders: `searchNoResultsTitle.query` `String`; `clearRecentsBody.count` `int`; `placeStateCountry.state` / `country` `String`. Each key gets an `@key` description (and placeholder examples) in `app_en.arb`. `arb_test.dart` must pass. Run `flutter gen-l10n` and commit the generated files.
- `recentSearches` is drawn by `SectionHeader` as an `overline` (upper case in English only; Hindi stays sentence form).
- Copy taken from the canvas where DESIGN.md gives none: `searchEmptyBody`, `searchOfflineTitle`, `searchOfflineBody`, `searchErrorBody`. `searchNoResultsBody` gets the canvas's final full stop, matching the other `*Body` keys (DESIGN.md §5.3 has none).
- Sentence case, no exclamation marks (§8.1). City and state names are shown as the API returns them (English in both languages; Open question 1).
- The place label is built by a pure helper `PlaceLabel.of(City city, AppLocalizations l10n)` in `core/utils/place_label.dart`: `state == null ? country : l10n.placeStateCountry(state, country)`.

## 11. Accessibility

- **Field:** the `TextField` is labelled by its hint ("Search for a city"); `textInputAction: search`. The clear button is an `AppIconButton` (48 × 48) with tooltip and semantics label "Clear search". The back button is 48 × 48 (Material).
- **Tiles:** `CityResultTile` and `RecentSearchTile` are `ListTile`s (min height 64 ≥ 48), read as one button each: "Mumbai, Maharashtra, IN". Icons are decorative (`excludeFromSemantics` / no label). The country chip is excluded (the code is already in the subtitle). DESIGN.md §7 has no Search entries; no custom merged label is added (Open question 1 covers how the code reads).
- **Section header:** "Recent searches" `header: true` (`SectionHeader`). "Clear all" is a `TextButton` ≥ 48 high.
- **Loading:** `AppLoader` reads "Loading"; placeholder text is not read.
- **Offline notice:** `liveRegion: true`, announced once when it appears. Empty, no-results and error views are `EmptyStateView` / `AppErrorView` (existing semantics).
- **Result updates:** no extra announcement of the result count (not in the docs; Open question 17).
- **Contrast:** all text uses `ink` / `ink-muted` on `bg` / `surface-2` (≥ 4.5:1). The chip text `ink` on `surface-2` passes. The focus ring is `primary` 2 dp (theme).
- **Text scale:** at 1.3 tiles grow in height. At 2.0 the field grows past 48, titles and subtitles wrap (no ellipsis on the city name; subtitle may wrap to two lines), the chip stays on the right and the title wraps beside it, the pick-mode header wraps, and empty/error views scroll (`EmptyStateView` already scrolls). No overflow at 390 × 844 or 320 × 568.
- **Reduce motion:** the page adds no animation. `AppLoader` already uses a static skeleton under `disableAnimations`. Widget tests also run with `disableAnimations: true`.
- **Focus order:** back → field → clear → (pick header is read before the field) → list header → "Clear all" → tiles.

## 12. Decisions that apply

- **D3:** `lang` is never sent to geocoding (`ApiKeyInterceptor` strips it). All copy comes from ARB. City names are shown as returned, so a language switch needs no refetch.
- **D7:** not used for recents. Recents and favourites match on exact lat/lon; D7 rounding stays in the weather cache. City weather (F4) applies D7 when it loads the picked city.
- **D1:** search results are never cached (Open question 15). Recents are local and open City weather, which is cache first.
- **D2, D4, D5, D6:** not applicable.
- **CLAUDE.md "State management":** `SearchBloc.QueryChanged` = debounce ~400 ms + `restartable()`. Blocs depend on use cases only. States and events are freezed sealed unions. No `try/catch` in the Bloc or widgets.
- **"Data" chain:** `GeocodingApi.direct` → `GeocodingRemoteDataSource.search` (`guardRequest`) → `GeocodingRepositoryImpl.search` (`guardResult`). Drift only in `RecentSearchesLocalDataSource`.
- **"Features never import another feature's data/ or presentation/":** search imports location's **domain** (`City`, `GeocodingRepository`) and weather's route through `app_router.gr.dart` (the generated router, as Home and onboarding already do).
- **"Recent searches are capped at 10":** `SaveRecentSearch.maxRecents` is the one source.
- **"Error handling":** `FailureCopy` stays the single Failure → copy mapping; the search context is added there, not in the page (Open question 6).
- **"No raw values in widgets", "`const` constructors", "private widget classes", "layout branches on width", "Skeletonizer, never a centred spinner", "every icon-only button has a tooltip".**
- **"All user-facing strings in ARB, both languages in the same change."**
- **"Don't change public contracts mid-phase without flagging":** `GeocodingRepository` gains `search` (planned by F3), and `FailureCopy.of` / `AppErrorView` gain an optional context parameter (Open question 6). `SearchRoute` is unchanged.

## 13. Edge cases and errors

**Failure → UI (DESIGN.md §8.3, with the search context):**

| Failure from `SearchCities` | UI |
|---|---|
| `NetworkFailure` (no connection, timeout) | `offline` state: `SearchOfflineNotice` + recents (AC-7.1) |
| `UnauthorizedFailure` (401) | `AppErrorView`: "Weather service unavailable" / §8.3 body / dev hint "401 — check OPENWEATHER_API_KEY…" in dev / Retry |
| `RateLimitFailure` (429) | `AppErrorView`: "Too many requests" / "Please wait a minute and try again." / Retry |
| `ServerFailure`, `UnknownFailure`, `CacheFailure` | `AppErrorView`: "Something went wrong" / "We couldn't search right now. Please try again." / Retry |
| `NotFoundFailure` | `noResults` (geocoding normally returns `[]`, not 404) |
| Location failures | Unreachable; the exhaustive switch maps them to the generic row |

`FailureCopy.of(Failure, AppLocalizations, {FailureContext context = FailureContext.weather})` with `enum FailureContext { weather, search }` (core/widgets). In `search` context the generic body becomes `searchErrorBody` and the network copy becomes `searchOfflineTitle` / `searchOfflineBody`; every other row is unchanged. `AppErrorView` gains the same optional `context` and passes it through. Existing callers are unaffected.

| Recents failure | UI |
|---|---|
| Load fails (`started`, empty query, offline) | Treated as no recents; logged |
| Save fails | Nothing shown; navigation goes ahead; logged |
| Clear fails | Recents stay; snackbar "Something went wrong" once |

**Odd inputs and situations:**

| Case | Behaviour |
|---|---|
| Whitespace only | Treated as empty: idle / recents, no request |
| Leading/trailing spaces | Trimmed before the request and before the same-query check |
| Typing fast, then clearing within 400 ms | No request at all; idle after the debounce |
| Old response arrives after a new query | Dropped (`restartable`) |
| Same query re-typed (e.g. "Pune" → "Pune ") | No new request (AC-2.5) |
| Query "Pune, IN" / "London,GB" | Sent as typed (OpenWeather accepts `city,state,country`). Bold prefix only if the name starts with the query, so usually none |
| Query in Devanagari ("पुणे") | Sent as typed; results show the API `name` (English); no bold match |
| Diacritics ("Munchen" vs "München") | No bold match; whatever the API returns is shown |
| Very long query (100+ characters) | Sent; likely `[]` → no results |
| Duplicate-looking results (same name, state, country, different coordinates) | Shown as returned (Open question 3) |
| `state` missing | Subtitle is the country code only |
| Same city picked again | Row updated and moved to the top; still one row (unique `{lat, lon}`) |
| 11th distinct city picked | Oldest removed; 10 remain (AC-4.3) |
| Two picks within the same millisecond | Ordered by `searchedAt` desc, then `id` desc |
| Clock moved backwards | A new pick may sort below older ones; accepted (uses `Clock`) |
| Pick mode, back without picking | Pops `null`; caller does nothing |
| Pick mode, double tap on a result | Second `maybePop` is a no-op once the route is gone; `resultSelected` may run twice, which is an idempotent upsert |
| Browse mode, double tap on a result | Two City weather pages may stack (same as F5's double tap on a day; Open question 16) |
| From City weather "Search again" → result | City weather → Search → City weather in the stack (Open question 16) |
| Offline, tap a recent | Opens City weather, which shows the cached weather if any, else its offline error (F4) |
| Rate limit (60 calls/min on the free plan) | Debounce keeps calls low; a 429 shows "Too many requests" |
| Rotation / resize | Re-layout by width; text and focus are kept (controller in state) |
| Language switched while open | Labels re-render; results stay (names aren't localised) |

## 14. Testing requirements

**Unit, data (location)**
- `GeocodingApi.direct` / `GeocodingRemoteDataSource.search` with `http_mock_adapter` on the real Dio + interceptor setup: sends `q`, `limit=5`, `appid`, `units=metric`, no `lang`; parses `test/fixtures/direct_geocoding.json` (new, 4–5 places, one without `state`) and `direct_geocoding_empty.json` (`[]`, returned as an empty list); 401 → `UnauthorizedException`, 429 → `RateLimitException`, 500 → `ServerException`, connection error → `NetworkException`, malformed body → `ServerException`.
- `GeocodingRepositoryImpl.search`: maps DTOs to `City`s in order; each exception → its `Failure`; empty → `Success([])`.

**Unit, data (search)** with `AppDatabase(NativeDatabase.memory())`:
- `RecentSearchesLocalDataSource`: `newest` ordering (`searchedAt` desc, `id` desc) and limit; `upsert` inserts; upsert of the same `{lat, lon}` updates name/state/country/searchedAt and keeps one row; 11 distinct upserts with `keep: 10` leave the newest 10; `clear` empties; a closed database → `CacheException` for each method.
- `RecentSearchRowToEntity`: all fields, null `state`, UTC `searchedAt`.
- `RecentSearchesRepositoryImpl`: stamps `searchedAt` from `FakeClock`; passes `keep`; maps `CacheException` → `CacheFailure` and logs (mock `AppLogger`); success paths.

**Unit, domain (100 %)**
- `SearchCities`: empty and whitespace → `Success([])` with no repository call; trims; passes success and every failure through.
- `GetRecentSearches`: calls `recent(limit: 10)`; passes results and failures.
- `SaveRecentSearch`: `maxRecents == 10`; calls `save(city, keep: 10)`; passes failures.
- `ClearRecentSearches`: delegates; passes failures.

**Unit, core**
- `PlaceLabel.of`: with state ("Maharashtra, IN"), without state ("IN"), Hindi.
- `FailureCopy.of(..., context: FailureContext.search)`: generic and network rows use the search copy; 401, 429, not-found rows equal the weather context; the default context is unchanged (existing tests stay green).

**Bloc (`bloc_test`, mocktail, ≥ 90 %)**
- `started` → `[idle(recents)]`; load failure → `[idle([])]`.
- `queryChanged('Pun')` with `wait: 400 ms` → `[loading('Pun'), results('Pun', cities)]`; `SearchCities` called once.
- Three quick `queryChanged` events within 400 ms → one call, for the last query.
- `restartable`: a slow first search (completer) and a second query after the debounce → the first result is never emitted.
- Empty and whitespace query → `[idle(recents)]`, no `SearchCities` call.
- Same trimmed query as the current `results` → no emission, no call. Same query after a `failure` → searches again (Retry).
- `Success([])` → `noResults`; `NotFoundFailure` → `noResults`; `NetworkFailure` → `offline(query, recents)` (and with recents failing → empty); 401 / 429 / server / unknown → `failure`.
- `resultSelected` → `SaveRecentSearch` called with the city; no state emitted on success or failure.
- `recentsCleared` → `[idle([])]`; failure → `[idle(current recents, notice: clearFailed)]`.
- `SearchBloc.debounce == Duration(milliseconds: 400)`.

**Widget**
- `CitySearchField`: hint, autofocus, search action, clear button only when text is present, clear calls `onClear`, tooltip "Clear search", ≥ 48 high at 2.0.
- `CityResultTile`: bold prefix (case-insensitive "mum" vs "Mumbai"), no bold when the name doesn't start with the query, subtitle with and without state, chip text, `onTap`, semantics is one button, 2.0 at 320 wide without overflow, dark theme.
- `RecentSearchTile`: icon, title, subtitle, `onTap`.
- `SearchOfflineNotice`: copy, live region.
- `SearchPage` / `_SearchView` with `MockBloc<SearchEvent, SearchState>` and a mock `StackRouter`:
  - `SearchPage` adds `started` on create (register a `MockSearchBloc` in `getIt` for this one test, then reset);
  - each state renders the right widget (initial, idle with recents, idle empty, loading skeleton with 3 tiles, results, no results with the quoted query, offline with notice and recents without "Clear all", failure with search copy and dev hint in dev);
  - typing adds `queryChanged`; clear empties the field and adds `queryChanged('')`;
  - browse: tapping a result or a recent adds `resultSelected` and pushes `CityWeatherRoute` with that city;
  - pick: header shows "Choose your city" + helper; tapping a result adds `resultSelected` and calls `maybePop<City>(city)`; back calls `maybePop()`;
  - "Clear all" → dialog with the plural body (1 and 5); "Clear" adds `recentsCleared`; "Cancel" adds nothing;
  - `notice: clearFailed` shows the snackbar once;
  - Retry adds `queryChanged(query)`;
  - widths 390, 700, 1194 (content ≤ 640 and centred on the last two); text scale 2.0 on 390 × 844 and 320 × 568 without overflow; light and dark; Hindi; `disableAnimations: true`.
- Replace both tests in `search_page_test.dart` with the above (keep the "defaults to the browse purpose" check).
- Existing tests that push `SearchRoute` (onboarding, Home, City weather) and `app_router_test.dart` stay green unchanged.
- `arb_test.dart`: the new keys exist in en and hi, with descriptions and placeholders.

**Golden (alchemist, DESIGN.md §9):** §9 lists `AppErrorView` and `EmptyStateView`, which exist already; no Search component is listed. F6 adds no golden by default (Open question 14). Existing goldens must not change; no `--update-goldens`.

**Integration:** none in F6. Phase 9's flow ("first launch → onboarding via search → Home", §14) depends on this page and is written there.

**Coverage:** domain 100 %, data and Bloc ≥ 90 %, overall ≥ 80 % (`very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`).

## 15. Definition of done

- [x] AC-1.1–1.3: Search opens from every existing entry point, focused, recents loading
- [x] AC-2.1–2.6: 400 ms debounce, restartable cancellation, skeleton, results with bold prefix and country chip, same-query skip, clear button
- [x] AC-3.1–3.3: recents newest first with "Clear all", empty state, load failure treated as empty
- [x] AC-4.1–4.4: browse pick saves a recent (upsert, cap 10) and pushes City weather; save failure doesn't block
- [x] AC-5.1–5.4: pick mode header, pops with the `City`, back pops `null`, recents in pick mode
- [x] AC-6.1: no-results state with the quoted query
- [x] AC-7.1–7.3: offline notice with recents, error view with search copy and Retry
- [x] AC-8.1–8.3: clear-recents dialog (plural), clear, failure snackbar
- [x] AC-9.1–9.3: compact and centred 640 layouts, language switch, no overflow at 2.0, tokens only
- [x] `GeocodingApi.direct`, `GeocodingRemoteDataSource.search`, `GeocodingRepository.search` (+ impl) added
- [x] `RecentSearch`, `RecentSearchesRepository` (+ impl), `RecentSearchesLocalDataSource`, mapper, `SearchCities`, `GetRecentSearches`, `SaveRecentSearch`, `ClearRecentSearches`, `SearchBloc` added; `.gitkeep` removed from `features/search/data/`
- [x] `FailureCopy` / `AppErrorView` search context and `PlaceLabel` added with tests
- [x] ARB: the new keys in en + hi (Hindi flagged for review), `flutter gen-l10n` run, generated files committed
- [x] Fixtures `direct_geocoding.json`, `direct_geocoding_empty.json` added
- [x] Placeholder doc comment on `SearchPage` replaced; `SearchRoute` contract unchanged; no Drift schema change
- [x] Existing goldens unchanged
- [x] `dart run build_runner build --delete-conflicting-outputs` produces no diff
- [x] `dart format --set-exit-if-changed lib test integration_test` passes
- [x] `flutter analyze`: 0 issues
- [x] `very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random` passes; domain 100 %, data and Bloc ≥ 90 %
- [x] `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json` builds
- [ ] Manual device check: Home → Search → type → result → City weather → back → clear → recents; Onboarding → Search a city → pick → Home; airplane mode → offline notice; Clear all *(not run: no device check in this session)*
- [x] `project-overview.md` (§9 search use cases, §10 `SearchBloc` events incl. `Started`, §11 recents details) and `DESIGN.md` (§5.3 tiles and offline notice, §6.7 states and copy, §8.2 new keys, §8.3 search context, changelog) updated for what the user approves

## 16. Open questions

Blocking first.

1. **[blocking] Country names vs ISO codes.** DESIGN.md §5.3 says the subtitle is "State, Country" and the canvas shows full names ("Maharashtra, India", "England, United Kingdom") on both result and recent tiles. `City.country` holds only the ISO alpha-2 code, `intl` has no territory names, and adding a package is not allowed. *Default assumed:* show the code, as the hero already does (`heroCaption` "IN · Thu, Dec 3"): subtitle "Maharashtra, IN" (or "IN" without a state) via `PlaceLabel`, plus the chip on results. Screen readers will read "IN" as a word. *Alternative:* a hand-written ISO → name table in ARB for en and hi (about 250 × 2 entries, all Hindi needing review), used by the hero, Search and Favourites. This changes visible copy on several screens, so it needs a decision.
   **Answer (user, 2026-12-03): Option A. Show the ISO code** ("Maharashtra, IN"); no name table.
2. **[non-blocking] Result limit.** The docs don't say how many results. *Default:* `limit=5` (OpenWeather's maximum), `GeocodingRemoteDataSource.directLimit`.
3. **[non-blocking] Duplicate-looking results.** Direct geocoding sometimes returns the same name/state/country twice with slightly different coordinates. *Default:* show the API's list unchanged (no behaviour the docs don't describe). *Alternative:* de-duplicate by (name, state, country) in `SearchCities`, keeping the first.
4. **[non-blocking] Events beyond overview §10, and Retry/submit.** §10 lists `QueryChanged`, `ResultSelected`, `RecentsCleared`. Loading recents on open needs a trigger. *Default:* add `SearchEvent.started()` and update §10. Retry re-adds `queryChanged(query)` (so it waits for the debounce), keyboard "search" only hides the keyboard, and clearing the field also waits 400 ms before recents show. Navigation stays in the page, not the Bloc. *Alternatives:* a `retried` / `submitted` event that skips the debounce; a `cleared` event that shows recents at once.
5. **[non-blocking] Offline without `ConnectivityCubit`.** The `SearchOffline` artboard shows the app-wide offline strip ("You're offline · Search needs a connection") plus an inline notice above the recents. `ConnectivityCubit` and `OfflineBanner` are Phase 8, and Blocs can't use `NetworkInfo` directly. *Default:* F6 shows the inline notice + recents only after a search fails with `NetworkFailure`; typing while offline still makes (failing) requests. Phase 8 adds the strip and its Search-specific copy (that copy differs from DESIGN.md §5.1's banner text and needs a key then). *Alternative:* add a `CheckConnectivity` use case now and skip requests while offline.
6. **[non-blocking] Error copy for Search.** DESIGN.md §5.3 says "`AppErrorView` compact variant inline", but `AppErrorView` has no compact variant, and `FailureCopy`'s generic and network bodies talk about "the weather" / "the forecast". The `SearchError` artboard uses "We couldn't search right now. Please try again." and an 88 icon circle (the shared view uses 120). *Default:* add `FailureContext { weather, search }` to `FailureCopy.of` and `AppErrorView` (optional, defaults to `weather`) so the mapping stays in one place, and reuse the existing 120 layout (no compact variant). *Alternative:* add `AppErrorView.compact` (88 circle) too, or accept the weather copy on Search.
7. **[non-blocking] Prefix weight.** DESIGN.md §5.3: matched prefix "in `label`-weight (bold)" (`label` = 600). The canvas draws the prefix at 700 and the rest of the name at 400. *Default:* follow the canvas's contrast (700 / 400) because 600 vs `title`'s own 600 would show no difference; flag for DESIGN.md. *Alternative:* 600 prefix / 400 rest.
8. **[non-blocking] Recent tile trailing icon.** DESIGN.md §5.3: trailing `north_west` icon "(fill field — optional)"; the canvas draws it on every recent. *Default:* omit it in v1 (a decorative arrow would suggest an action that doesn't exist). *Alternative:* a 48 dp `AppIconButton` "Fill search with {city}" that copies the name into the field and searches (needs a key).
9. **[non-blocking] `ChangeHomeCity` variant (F8).** The canvas has a second pick-mode header: "Change home city" / "Used when location is off. Current: Pune.". `SearchPurpose` has only `pickHomeCity`. *Default:* F6 builds the onboarding header only; F8 adds a purpose value or a header argument.
10. **[non-blocking] Pick-mode helper wording.** DESIGN.md §5.3 "This city will be used when location is off"; canvas `SearchPickHome` "This city is used when location is off." *Default:* DESIGN.md wins (F2 Open question 20), no final full stop, as written there.
11. **[non-blocking] Recents in pick mode, and saving picks as recents.** The overview says a tapped result is saved to recents; DESIGN.md §6.7 doesn't say whether pick mode saves or shows recents, and `SearchPickHome` shows only results. *Default:* pick mode shows recents (with "Clear all") and saves the picked city as a recent (F2 Open question 2 assumed this).
12. **[non-blocking] Tablet layout.** DESIGN.md has no Search layout for medium/expanded. *Default:* one column centred at 640 (the Day detail precedent), route over the shell.
13. **[non-blocking] Recents repository name.** The template names repositories `<feature>_repository.dart`. *Default:* `RecentSearchesRepository` (`recent_searches_repository.dart`), because search's other half (geocoding) lives in location; the name says what it stores. *Alternative:* `SearchRepository`.
14. **[non-blocking] Goldens.** DESIGN.md §9 lists no Search component. *Default:* none (F4/F5 precedent). *Alternative:* `CityResultTile` and `RecentSearchTile` goldens, light + dark, text scale 1.0 + 2.0.
15. **[non-blocking] Result caching.** D1 covers weather only. *Default:* search results are never cached; offline search shows the notice and recents.
16. **[non-blocking] Stack growth.** Browse picks push City weather on top of Search, and City weather's "Search again" pushes another Search, so the stack can grow (City → Search → City …), and a double tap can push two City weather pages. *Default:* accept, as F5 did for Day detail. *Alternative:* `replace` when Search was opened from City weather, or ignore taps while a push is in flight.
17. **[non-blocking] Result announcements.** Focus stays in the field, so screen-reader users don't hear that results arrived. DESIGN.md §7 says nothing. *Default:* no announcement. *Alternative:* `SemanticsService.announce` "{count} cities found" / no results (new key).
18. **[non-blocking] Minimum query length.** Not specified. *Default:* any non-empty trimmed query searches (one character included). *Alternative:* wait for 2 characters to save quota.
19. **[non-blocking] HTTP cancellation.** "Older requests are cancelled": `restartable()` cancels the handler, so a late result is never shown, but the HTTP request itself still completes (no `CancelToken`; passing one through the domain would break "domain is pure Dart"). *Default:* accept.
20. **[non-blocking] New Hindi strings.** The §10 Hindi drafts need native review in `app_hi.arb` before merge.

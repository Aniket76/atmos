# Spec F4-city-weather: City weather (pushed)

> Source: project-overview.md §1, §4 F4 (+ F3, F5, F6, F7 where they touch it), §5, §6 (flows 3, 4, 6, 7, 8), §7 (D1–D7), §8, §9, §10, §11, §13, §14, §15 (Phase 5) · DESIGN.md §3.1, §3.9, §3.10, §5.1, §5.2 (`WeatherView`, `FavoriteStarButton`), §6.5, §6.11, §7, §8.2–§8.4, §9 · CLAUDE.md "Architecture rules", "Product decisions", "UI rules", "Accessibility & localization", "Testing" · Specs F3-home.md (and its plan) · Status: draft · Written: 2026-12-03

## 1. Goal

City weather shows the full weather for any city the user opens from Search or Favourites: the same `WeatherView` as Home (hero, hourly, air quality, details, 5-day list, "Updated …" footer), cache first then network (D1), with every designed state. The app bar has a back button, the city name (shown only once the hero has scrolled away) and a **star** that adds or removes the city from favourites. The star updates live from the Drift database. In the template, F4 demonstrates these §1 patterns: **reusing one view with different inputs** (`WeatherView` and `WeatherBloc` driven by a city instead of the device location), **typed route arguments** (`/city/:lat/:lon` with a `City`), and the first **reactive stream from the database** (the favourite star through `WatchIsFavorite`). It also puts D6's 10-favourite cap into a use case.

## 2. Scope

**In:**
- `CityWeatherPage` at `/city/:lat/:lon` (`features/weather/presentation/pages/city_weather_page.dart`), registered in `AppRouter`, taking the `City` as a typed argument (Open question 1).
- `WeatherBloc` gains a **city target**, so the same Bloc serves Home and City weather. Home's behaviour doesn't change (Open question 2).
- Shared Home/City page behaviour pulled out of `HomePage` so it isn't copied: the skeleton, the loaded content with pull to refresh, the refresh-failure snackbar and the error view (Open question 3).
- Collapsing app bar title: the city name appears once the hero has scrolled out of view (DESIGN.md §6.5, artboard `CityWeatherScrolled`) (Open question 4).
- The favourites slice the star needs, against the **v1** `favorites` table (no schema change):
  - Domain: `FavoritesRepository` contract, use cases `WatchIsFavorite`, `AddFavorite` (enforces D6), `RemoveFavorite`, and `WatchFavoritesCount`, which is **new vs §9** (Open question 5).
  - Data: `FavoritesLocalDataSource` (Drift) and `FavoritesRepositoryImpl`.
- `FavoriteToggleCubit` (§10) and `FavoriteStarButton` (DESIGN.md §5.2), both under `features/weather/presentation/` (Open question 6).
- New ARB keys (en + hi) in §10, and all the tests in §14.

**Out (deferred):**
- **Entry points.** The Search result tap (`SearchPurpose.browse` → save recent → push City weather) is **F6 / Phase 6**. The Favourites list tile tap is **F7 / Phase 7**. F4 builds the route and page; nothing in the running app pushes it yet (Open question 7).
- Favourites list, `FavoriteCity` entity, `WatchFavorites`, `ReorderFavorites`, `RefreshFavoritesWeather`, swipe to delete with Undo, the `sortOrder` column and the **Drift v1 → v2 migration**: **F7 / Phase 7**. F4 writes v1 rows only; F7's migration must backfill `sortOrder` for them (§7).
- Day detail content (`DaySummaryHeader`, `DayDetailSlotTile`): **F5 / Phase 5**. F4 pushes the existing placeholder `DayDetailRoute`.
- `ConnectivityCubit` and the `OfflineBanner` in the shell: **Phase 8** (same as F3 Open question 2). Tablet polish beyond §3.10: **Phase 8**.
- New goldens beyond DESIGN.md §9 (Open question 12). Integration test (`app_flow_test.dart`, which includes "add favourite") and CI: **Phase 9**.
- Deep links into `/city/:lat/:lon` (no deep links in v1; Open question 1).

## 3. Dependencies

Already built and assumed (verified in `lib/` on 2026-12-03):
- **Phase 2:** `Result` / `Success` / `Err`, sealed `Failure`, `guardResult` / `failureFor`, `CacheException`, `AppLogger`, Atmos tokens and `context.colors` (`sun`, `inkFaint`), `AppDurations` (`fast`, `base`, `resolve`), `AppIconButton` (48 × 48, required `tooltip`, label = tooltip), `showAppSnackBar` (replaces, never queues), `AppLoader`, `AppErrorView` + `ErrorAction`, `FailureCopy`, l10n (`context.l10n`), `pumpApp` / `golden_frame` / `fake_clock` test helpers.
- **Phase 3:** `AppDatabase` v1 with the `favorites` table (`id`, `name`, `state?`, `country`, `lat`, `lon`, `addedAt`; unique on `(lat, lon)`; dates as ISO text; `FavoriteRow` data class) and `cached_weather`. `schemaVersion` stays 1.
- **F1 / F3:** `AppRouter` with root routes `/onboarding`, `/` (shell: `home`, `favorites`, `settings`), `/search`, `/city/day`; `AppSettingsCubit` (`state.units`); `Clock` / `SystemClock`; `@factoryParam` precedent (`AppSettingsCubit`).
- **F2:** `City` (name, country, lat, lon, state?), `SearchRoute({SearchPurpose purpose})` placeholder.
- **F3:** the whole weather slice: `WeatherView({bundle, units, now, onDayTap, onRefresh})`, `WeatherHeroCard`, the other weather widgets, `WeatherBundle` (`placeholder()`, `restampedAt`, `isStale`), `GetCachedWeather(Coordinates)`, `FetchWeather(City)` (caches under the city's D7 key), `WeatherBloc` with events `requested` (restartable), `refreshed` (droppable), `locationAccessRequested`, `homeCityPicked`, `appSettingsRequested`, `locationSettingsRequested`, and states `initial`, `loading`, `loaded({bundle, now, isRefreshing, refreshFailure})`, `noLocation`, `error`. `HomePage` with the refresh-failure listener and `_onRefresh` completer. `DayDetailRoute({day, city, utcOffset})` placeholder.

Missing from the codebase, and needed by F4:
- `features/favorites/data/` and `features/favorites/domain/` hold only `.gitkeep`: no repository, no use cases, no data source. F4 adds the minimal slice above.
- No `CityWeatherRoute`, no `FavoriteToggleCubit`, no `FavoriteStarButton`, no ARB keys for the star tooltips or the limit snackbar.
- **No entry point:** `SearchPage` and `FavoritesPage` are blank placeholders (Open question 7).
- The artboard PNGs (`.claude/docs/design/screens/*.png`) are not in the repo (`.claude/docs/design/` doesn't exist). This spec was written from DESIGN.md §5.2, §6.5 and §6.11 (artboards `CityWeather`, `CityWeatherScrolled`, `CityFavLimit`). Check them on the canvas before building (Open question 13).

## 4. User stories and acceptance criteria

**US-1: See the weather for a chosen city.**
- AC-1.1 Given a `City` is pushed as `CityWeatherRoute`, when the page opens, then it shows `WeatherView` for **that city's** coordinates. It never reads GPS or the home city.
- AC-1.2 The body is identical to Home's for the same bundle: order, layout per breakpoint, units, language, stale pill and footer (F3 AC-1.2–1.10, AC-9.2–9.3). Changing units or language makes **no** request (D2, D3).
- AC-1.3 The hero and the app bar title show the **route's** city name, even while a cached bundle saved under another name for the same D7 key is on screen (Open question 8).

**US-2: Cache first, then network (D1, D7).**
- AC-2.1 Given a cached payload for `weatherCacheKey(city.lat, city.lon)`, when the page opens, then the cached weather shows **before** any network response, and a fetch starts straight away.
- AC-2.2 Given no cache, then the loading state is `AppLoader` over `WeatherView(WeatherBundle.placeholder())`, never a centred spinner.
- AC-2.3 A successful fetch replaces the cache row for that key and the view shows the fresh data. Data older than 10 minutes shows the stale pill and the `warning` footer; exactly 10 minutes is not stale.

**US-3: Pull to refresh and errors.**
- AC-3.1 Pulling down runs `WeatherRefreshed` for the same city. The content stays; a second pull while one runs is dropped.
- AC-3.2 `NetworkFailure` on refresh → content stays, snackbar "No connection. Showing saved weather". Any other failure → content stays, snackbar with the failure's `FailureCopy` title.
- AC-3.3 No cache and the fetch fails → `AppErrorView` with the §8.3 copy (`NetworkFailure` "You're offline", 401 "Weather service unavailable" + dev hint in dev, 429 "Too many requests", 5xx / unknown / cache "Something went wrong", 404 "City not found"). "Retry" requests the same city again (skeleton, then content or the error). "Search again" pushes `SearchRoute()` (Open question 9).
- AC-3.4 The page never shows Home's "Where should we look?" empty state or the location-access sheet.

**US-4: App bar.**
- AC-4.1 The app bar has the platform back button (leading), the city name as title (`title-lg` from `appBarTheme`, one line, ellipsis) and a trailing `FavoriteStarButton`. Back pops with `context.router`.
- AC-4.2 With the content state at the top of the scroll, the title is hidden and excluded from semantics. Once the hero has scrolled fully out of view, the title fades in over `AppDurations.fast` (zero under reduce motion), and it hides again when the hero comes back.
- AC-4.3 In the loading state the title is hidden (the skeleton draws a hero). In the error state the title is always shown (there is no hero).
- AC-4.4 The app bar uses `bg` with no scroll-under tint (existing `appBarTheme`). Weather tints never reach the app bar.

**US-5: Favourite star.**
- AC-5.1 Given the city is not a favourite, the star is `star_outline_rounded` in `ink` with tooltip "Add to favourites". Given it is, the star is `star_rounded` in `sun` with tooltip "Remove from favourites".
- AC-5.2 Tapping the outline star (under the limit) runs `AddFavorite(city)`. Tapping the filled star runs `RemoveFavorite(city)`. The icon changes when the **database stream** emits, not optimistically.
- AC-5.3 A change made elsewhere (another City weather page for the same city, or F7's list later) updates the star live without a reload.
- AC-5.4 The toggle plays a scale bounce over `AppDurations.fast` (`fastCurve`); under `MediaQuery.disableAnimations` it changes without motion.
- AC-5.5 Taps while an add or remove is still running are ignored.
- AC-5.6 Given an add or remove fails (`CacheFailure`), the star keeps its state and a snackbar shows `FailureCopy.of(failure).title` ("Something went wrong").

**US-6: Favourites limit (D6).**
- AC-6.1 Given 10 favourites are saved and this city is not one of them, the outline star looks disabled (`inkFaint`) but stays tappable. A tap shows the snackbar "You can save up to 10 cities" (artboard `CityFavLimit`) and adds nothing. Each tap shows it again (the snackbar replaces itself, it doesn't queue).
- AC-6.2 `AddFavorite` enforces the cap itself: with 10 saved, it returns the "limit reached" outcome and writes nothing, even if the UI didn't know the count yet.
- AC-6.3 Given 10 favourites and this city **is** one of them, the filled star works normally (removing is always allowed). After removing, the count is 9 and the outline star looks enabled.
- AC-6.4 Adding a city that is already saved (same `lat`, `lon`) writes nothing and succeeds (unique key; idempotent).

**US-7: Navigation from City weather.**
- AC-7.1 Tapping a 5-day row pushes `DayDetailRoute(day:, city: bundle.city, utcOffset: bundle.current.timezoneOffset)`. No network call, no Bloc.
- AC-7.2 All navigation uses `context.router`; no `Navigator.push`.

## 5. Screens and states

### City weather `/city/:lat/:lon`
Artboards: `CityWeather` (favourite on, rain tint), `CityWeatherScrolled` (title in the app bar), `CityFavLimit` (limit snackbar). Not checked (Open question 13).

`CityWeatherPage({required City city, …})` (`@RoutePage`, signature per Open question 1) →
`MultiBlocProvider`:
- `BlocProvider(create: (_) => getIt<WeatherBloc>(param1: WeatherTarget.city(city))..add(const WeatherEvent.requested()))`
- `BlocProvider(create: (_) => getIt<FavoriteToggleCubit>(param1: city)..start())`

→ private `_CityWeatherView`: `Scaffold` with `AppBar(title: _CollapsingTitle, actions: [FavoriteStarButton])` and a body switched exhaustively on `WeatherState` (through the shared pieces of Open question 3):

| State | UI | App bar title |
|---|---|---|
| `initial` / `loading` | `AppLoader(child: WeatherView(bundle: WeatherBundle.placeholder(), …))`, no pull to refresh | hidden |
| `loaded(bundle, isStale: false)` | **Content**: `WeatherView` in a `RefreshIndicator` | hidden until the hero scrolls away |
| `loaded(bundle, isStale: true)` | **Stale**: content + hero stale pill + `warning` footer | as above |
| `loaded(…, isRefreshing: true)` | Content; the pull indicator shows during a pull. A cache-first load shows the cached bundle with no visible indicator | as above |
| `loaded(…, refreshFailure: NetworkFailure)` | **Offline with cache**: content (stale if > 10 min) + snackbar "No connection. Showing saved weather", once per failed refresh | as above |
| `loaded(…, refreshFailure: other)` | Content + snackbar with the `FailureCopy` title | as above |
| `error(failure)` | **Error / offline without cache**: `AppErrorView(failure:, onAction:)` | shown |
| `noLocation` | Not reachable for a city target. The `switch` still covers it; render the same as `loading` (Open question 2) | hidden |

**Empty state:** none. A city always has coordinates; missing sections inside a bundle are hidden as in F3 (`WeatherView` already does this).

`onAction` (exhaustive `switch` on `ErrorAction`): `retry` → `WeatherEvent.requested()`; `search` → push `SearchRoute()`; `requestLocationPermission` / `enableLocationService` / `openAppSettings` → no-op (unreachable: a city target never produces location failures; commented in code).

**Layout per breakpoint** (all from `WeatherView`, unchanged):
- Compact (< 600): single column, padding 16.
- Medium (600–839): single column, max 640, centred, padding 24.
- Expanded (≥ 840): two panes, left 5/12 hero + hourly, right 7/12 AQI + details + 5-day + footer, padding 32, gutter 24.
- The route sits at the root, so it covers the shell: no navigation rail on City weather (same as Search and Day detail; Open question 10).

**Collapsing title** (`_CollapsingTitle`): the page listens to the scroll of `WeatherView`'s `CustomScrollView` and shows the title once the hero's bottom edge has passed under the app bar. The offset must come from the rendered hero, not a hard-coded number (Open question 4). Hidden = `AnimatedOpacity` 0 + `ExcludeSemantics`.

### `FavoriteStarButton` (`features/weather/presentation/widgets/favorite_star_button.dart`)
- `const` constructor; inputs: `bool isFavorite`, `bool isAtLimit`, `VoidCallback? onPressed` (null while the state is unknown).
- Builds on `AppIconButton` (48 × 48, tooltip = label). Icon: `isFavorite` → `star_rounded`, `context.colors.sun`; else `star_outline_rounded`, `ink`, or `context.colors.inkFaint` when `isAtLimit`.
- Scale bounce on change: `AnimatedScale` or an implicit tween over `AppDurations.resolve(context, AppDurations.fast)` with `AppDurations.fastCurve`.
- `Semantics(toggled: isFavorite)` around the button.
- No business logic: the limit decision is in the cubit and the use case.

## 6. Domain

All pure Dart. No new entity in the weather feature.

**Favorites feature (`lib/features/favorites/domain/`), new**
- `repositories/favorites_repository.dart`:
  ```dart
  abstract interface class FavoritesRepository {
    /// Emits whether [city] (matched on exact lat/lon) is saved, now and on
    /// every change.
    Stream<bool> watchIsFavorite(City city);

    /// Emits how many cities are saved, now and on every change.
    Stream<int> watchCount();

    /// How many cities are saved.
    Future<Result<int>> count();

    /// Saves [city]. Saving a city that is already saved succeeds and writes
    /// nothing.
    Future<Result<void>> add(City city);

    /// Removes [city]. Removing a city that isn't saved succeeds.
    Future<Result<void>> remove(City city);
  }
  ```
  F7 extends it (`watchAll`, `reorder`, …); F4's methods stay.
- `entities/add_favorite_outcome.dart`: `enum AddFavoriteOutcome { added, limitReached }` (Open question 11). `added` also covers "was already saved".
- Use cases (`usecases/`, one per file, `@injectable`):
  - `WatchIsFavorite`: `Stream<bool> call(City city)` → `repository.watchIsFavorite(city)`.
  - `WatchFavoritesCount` (**new vs §9**, Open question 5): `Stream<int> call()` → `repository.watchCount()`.
  - `AddFavorite`: `static const maxFavorites = 10` (D6's single source; the ARB `{max}` and F7's counter read it). `Future<Result<AddFavoriteOutcome>> call(City city)`:
    1. `count()` → `Err(f)` → `Err(f)`.
    2. `count >= maxFavorites` → `Success(limitReached)`, no write. A city that is already saved while at the limit also returns `limitReached`. The UI never sends that case because it removes instead (AC-6.3).
    3. else `add(city)` → `Success` → `Success(added)`; `Err(f)` → `Err(f)`.
    Exhaustive `switch`es on `Result`, no `try/catch`.
  - `RemoveFavorite`: `Future<Result<void>> call(City city)` → `repository.remove(city)`.

**Weather feature:** no new use case. `GetCachedWeather(Coordinates)` and `FetchWeather(City)` are reused unchanged.

**Failures reachable:** weather: `NetworkFailure`, `ServerFailure`, `UnauthorizedFailure`, `NotFoundFailure`, `RateLimitFailure`, `CacheFailure`, `UnknownFailure`. Favourites: `CacheFailure` (and `UnknownFailure` via `guardResult`). No location failures. The sealed `Failure` set doesn't change.

## 7. Data

**Endpoints:** none new. `WeatherApi` `current` / `forecast` / `airPollution` with the route city's exact `lat`, `lon` (F3). `appid` + `units=metric` from `ApiKeyInterceptor`; never `lang`.

**Weather cache:** reused. `GetCachedWeather(Coordinates(lat: city.lat, lon: city.lon))` reads `weatherCacheKey`; `FetchWeather(city)` writes the row with the route city in `cityJson`. Home's GPS city and a searched city can share one D7 row (Open question 8).

**Favorites (`lib/features/favorites/data/`), new**
- `datasources/favorites_local_data_source.dart`: `@lazySingleton FavoritesLocalDataSource(AppDatabase)`:
  - `Stream<bool> watchIsFavorite(double lat, double lon)`: a `select` on `favorites` where `lat` and `lon` are equal, `.watch()` → `isNotEmpty`, `distinct()`.
  - `Stream<int> watchCount()`: `countAll()` as a `selectOnly(...).watchSingle()`, `distinct()`.
  - `Future<int> count()`.
  - `Future<void> insert({name, state, country, lat, lon, addedAt})`: `insert(..., mode: InsertMode.insertOrIgnore)` so a duplicate `(lat, lon)` is a no-op.
  - `Future<void> delete(double lat, double lon)`.
  - Drift / SQLite errors from the futures → `CacheException`.
- No DTO: the Drift `FavoriteRow` / `FavoritesCompanion` is the storage model, and the data source takes plain values. No mapper in F4, because nothing reads a whole row back yet (F7 adds `FavoriteCity` and its mapper).
- `repositories/favorites_repository_impl.dart`: `@LazySingleton(as: FavoritesRepository)`, depends on `FavoritesLocalDataSource`, `Clock` (for `addedAt = clock.now()`) and `AppLogger`.
  - `count` / `add` / `remove` through `guardResult` (`CacheException` → `CacheFailure`).
  - `watchIsFavorite` / `watchCount`: pass the data source stream through. A stream error is logged through `AppLogger` and swallowed (`handleError`), so subscribers keep the last value and no exception reaches the cubit (Open question 14).
- **Matching:** exact `lat` / `lon` as geocoding returned them, the same columns as the table's unique key, **not** the D7 rounding (Open question 15).

**Drift:** no schema change; `schemaVersion` stays 1; v1 tables untouched. F7's v1 → v2 step must give existing rows a `sortOrder` (for example by `addedAt`), because F4 writes v1 rows. Record this in F7's spec.

**SharedPreferences:** none.

**Cache rules:** D1 cache first, then network; stale after 10 minutes. D7: rounded key for the weather cache only.

## 8. State management

### `WeatherBloc` (changed, §10)

New `features/weather/presentation/bloc/weather_target.dart`: freezed sealed
```dart
sealed class WeatherTarget {
  const factory currentLocation() = CurrentLocationTarget; // Home: GPS, else home city
  const factory city(City city) = CityTarget;               // City weather
}
```
`WeatherBloc` takes it as an `@factoryParam` (Open question 2). `HomePage` changes one line to `getIt<WeatherBloc>(param1: const WeatherTarget.currentLocation())`. Events and states don't change.

| Event | `currentLocation` target | `city(c)` target |
|---|---|---|
| `requested` (restartable) | F3 pipeline, unchanged | `[loading, …]` city pipeline below |
| `refreshed` (droppable) | F3, unchanged | from `loaded(b)`: `[loaded(b, isRefreshing: true), …]` city pipeline with `onScreen: b`, no cache shown; from any other state `[]` |
| `locationAccessRequested`, `homeCityPicked`, `appSettingsRequested`, `locationSettingsRequested` | F3, unchanged | ignored: `[]` and no use case call |

**City pipeline** (`target = c`; it replaces steps 1–4 of F3's `_load`, then F3's steps 5–6 run unchanged):
1. `cached = GetCachedWeather(Coordinates(lat: c.lat, lon: c.lon))`. `Err` counts as a miss. A hit is shown with `city` replaced by `c` (AC-1.3).
2. If `showCache` and `cached != null` → `loaded(cached, now, isRefreshing: true)`.
3. `FetchWeather(c)` → `Success(b)` → `loaded(b)`; `Err(f)` → with a bundle to keep (cache or the previous content) → `loaded(kept.restampedAt(now), refreshFailure: f)`; otherwise `error(f)`.

No `ResolveWeatherLocation` or `GetCityFromCoordinates` call ever happens for a city target.

**Emission sequences, city target** (each one a `bloc_test`):

| Trigger | Situation | Emits |
|---|---|---|
| `requested` | no cache, fetch ok | `[loading, loaded(fresh)]` |
| | cache, fetch ok | `[loading, loaded(cached′, isRefreshing: true), loaded(fresh)]` (cached′ = cached with `city: c`) |
| | cache, fetch `Err(f)` | `[loading, loaded(cached′, isRefreshing: true), loaded(cached′ restamped, refreshFailure: f)]` |
| | no cache, fetch `Err(f)` | `[loading, error(f)]` |
| | cache read `Err(CacheFailure)`, fetch ok | `[loading, loaded(fresh)]` |
| | never | calls `ResolveWeatherLocation` / `GetCityFromCoordinates` |
| `refreshed` | from `loaded(b)`, fetch ok | `[loaded(b, isRefreshing: true), loaded(fresh)]` |
| | from `loaded(b)`, fetch `Err(NetworkFailure)` | `[loaded(b, isRefreshing: true), loaded(b restamped, refreshFailure: NetworkFailure)]` |
| | while a refresh runs | dropped |
| | from `initial` / `loading` / `error` | `[]` |
| Home-only events | any state | `[]`; the use cases are not called |

Every existing F3 Home `bloc_test` still passes with `WeatherTarget.currentLocation()`.

### `FavoriteToggleCubit` (new, §10)

`features/weather/presentation/cubit/favorite_toggle_cubit.dart` (Open question 6), `@injectable`, constructor: `WatchIsFavorite`, `WatchFavoritesCount`, `AddFavorite`, `RemoveFavorite`, `@factoryParam City city`.

State (`favorite_toggle_state.dart`, freezed sealed):
- `FavoriteToggleState.loading()`: before both streams have emitted. The star shows with `onPressed: null`.
- `FavoriteToggleState.ready({required bool isFavorite, required bool isAtLimit, @Default(false) bool isUpdating, FavoriteToggleNotice? notice})`
- `isAtLimit` = `count >= AddFavorite.maxFavorites`.
- `notice`: freezed sealed one-shot feedback: `FavoriteToggleNotice.limitReached()` | `FavoriteToggleNotice.failed(Failure failure)`.

Methods:
- `start()`: subscribes to `WatchIsFavorite(city)` and `WatchFavoritesCount()`, keeps the latest of each, and emits `ready` once both have a value, then on every change (`notice` cleared on stream-driven updates). Subscriptions are cancelled in `close()`.
- `toggle()`:
  - `loading` or `isUpdating` → nothing.
  - `isFavorite` → `ready(isUpdating: true, notice: null)` → `RemoveFavorite(city)` → `Success` → `isUpdating: false` (the stream flips the star); `Err(f)` → `isUpdating: false, notice: failed(f)`.
  - `!isFavorite && isAtLimit` → no use case call; emit `notice: null` (if set) and then `notice: limitReached()`, so the listener fires once per tap.
  - else → `ready(isUpdating: true, notice: null)` → `AddFavorite(city)` → `Success(added)` → `isUpdating: false`; `Success(limitReached)` → `isUpdating: false, notice: limitReached()`; `Err(f)` → `isUpdating: false, notice: failed(f)`.
  - All with exhaustive `switch`es; no `try/catch`.

**Sequences** (each one a `bloc_test`): start → `[ready(false, false)]` once both streams emit; stream `isFavorite` true → `ready(true, …)`; count 10 → `isAtLimit: true`; toggle add ok → `[ready(isUpdating: true), ready(isUpdating: false)]` then the stream's `ready(isFavorite: true)`; toggle remove ok; toggle at limit → `[ready(notice: limitReached)]` without calling `AddFavorite`; tap at limit twice → notice cleared and set again; add returns `limitReached` → notice; add / remove `Err(CacheFailure)` → `notice: failed`; toggle while `isUpdating` → nothing; toggle in `loading` → nothing; `close()` cancels both subscriptions.

**Page listeners** (`_CityWeatherView`):
- The shared refresh-failure listener (Open question 3).
- `BlocListener<FavoriteToggleCubit, FavoriteToggleState>` on a new non-null `notice` → `showAppSnackBar`: `limitReached` → `l10n.favoritesLimitReached(AddFavorite.maxFavorites)`; `failed(f)` → `FailureCopy.of(f, l10n).title`.

`AppSettingsCubit` is read for units only. No other Bloc.

## 9. Navigation

- `AppRouter.routes` gains a root route `AutoRoute(page: CityWeatherRoute.page, path: '/city/:lat/:lon')`, next to `/search` and `/city/day`. The two paths don't clash (two segments vs three).
- **Arguments:** a typed, non-serializable `City` (Open question 1 default: `CityWeatherPage({@PathParam('lat') required double lat, @PathParam('lon') required double lon, required City city, Key? key})`; callers push `CityWeatherRoute(lat: city.lat, lon: city.lon, city: city)`; the page uses `city` and asserts the path values match it in debug).
- **Entry:** Search result tap (F6, `SearchPurpose.browse`) and Favourites tile tap (F7). Neither exists yet (Open question 7). Router and widget tests push it directly.
- **Exits:** back → `context.router.maybePop()` (app bar back button); 5-day row → `DayDetailRoute(day:, city:, utcOffset:)`; error "Search again" → `SearchRoute()`.
- `app_router.gr.dart` regenerated and committed; `app_router_test.dart` covers the new route. No `Navigator.push`.

## 10. Copy and localization

Existing keys used: every key `WeatherView` and its widgets use (F3 §10), plus `retry`, `searchAgain`, `noConnectionShowingSaved`, `loading`, every `error*` key through `FailureCopy`. The back button's tooltip comes from `MaterialLocalizations` (en, hi).

New keys (all **new**):

| Key | EN | HI |
|---|---|---|
| `addToFavorites` | Add to favourites | पसंदीदा में जोड़ें *(needs native review)* |
| `removeFromFavorites` | Remove from favourites | पसंदीदा से हटाएँ *(needs native review)* |
| `favoritesLimitReached` | You can save up to {max} cities | आप ज़्यादा से ज़्यादा {max} शहर सहेज सकते हैं *(needs native review)* |

- `favoritesLimitReached` takes `{max}` (type `int`) from `AddFavorite.maxFavorites`, like `favoritesCount` (DESIGN.md v1.3), so D6 has one source. DESIGN.md §5.2's literal "10" is the rendered value.
- Each key gets an `@key` description in `app_en.arb`; `arb_test.dart` must pass; run `flutter gen-l10n` and commit the generated files.
- Spelling follows the existing ARB ("favourites"). Sentence case, no exclamation marks.

## 11. Accessibility

- **Hero and sections:** the F3 merged labels, unchanged (hero, hourly, daily `button: true`, AQI, wind, sunrise/sunset).
- **Star:** label = the tooltip ("Add to favourites" / "Remove from favourites", from `AppIconButton`), plus `Semantics(toggled: isFavorite)` (DESIGN.md §7). At the limit the button stays enabled (not `enabled: false`), so a screen reader can still reach it and hear the snackbar. The snackbar is announced by the framework.
- **App bar title:** excluded from semantics while hidden, so the city name isn't read twice. The hero's merged label carries it at the top.
- **Back button:** Material `BackButton` with its localized tooltip.
- **Tap targets:** star and back are 48 × 48. Daily rows are ≥ 56 high (F3).
- **Contrast:** filled star `sun` on `bg` (light) is about 1.8:1, below §7's 3:1 for meaningful icons. The state is also carried by shape (filled vs outline) and `toggled` (Open question 16). The outline star in `ink` / `inkFaint` is ≥ 4.5:1.
- **Text scale:** the F3 behaviour at 1.3 / 1.6 / 2.0 applies to the body. At 2.0 the app bar title stays one line with an ellipsis and the star keeps 48 dp. No overflow at 390 × 844 or 320 × 568.
- **Reduce motion:** `MediaQuery.disableAnimations` → star bounce and title fade use `AppDurations.resolve` (zero). The hero tint change is the existing F3 behaviour.
- **Traversal:** back → title (when shown) → star → hero → hourly → AQI → details → 5-day → footer.

## 12. Decisions that apply

- **D1:** `GetCachedWeather` before `FetchWeather` for the route city; cached first, then fresh; stale after 10 minutes. A fetch always follows a cache hit (F3 Open question 24).
- **D2:** units come from `AppSettingsCubit`; a change only re-renders; requests stay metric.
- **D3:** no `lang`; condition labels from ARB; a language change only re-renders. City names are shown as returned.
- **D4:** times in the city's local time through `DateFormatter` and `current.timezoneOffset` (inside `WeatherView`); `DayDetailRoute` gets `utcOffset`.
- **D5:** daily rows from `AggregateDailyForecast` inside the reused use cases.
- **D6:** `AddFavorite.maxFavorites = 10`, enforced in `AddFavorite`; the UI shows the "You can save up to 10 cities" snackbar.
- **D7:** weather cache key rounded to 2 decimals. Favourites match on exact coordinates (Open question 15).
- **Drift v1 → v2 rule:** F4 doesn't touch the `favorites` table or `schemaVersion`; `sortOrder` stays F7's migration.
- **"Dependency rule":** weather presentation imports favourites **domain** use cases only; favourites data is used only through `FavoritesRepository`; no feature imports another's `data/` or `presentation/`.
- **"Blocs depend on use cases only":** `FavoriteToggleCubit` takes four use cases plus the `City` param; `WeatherBloc` keeps its use cases plus `Clock` (F3 precedent) plus the `WeatherTarget` param.
- **"Don't add Blocs not in §10":** both `WeatherBloc` and `FavoriteToggleCubit` are in §10; no new Bloc.
- **"States and events freezed, no equatable; exhaustive switches; no try/catch in Blocs or widgets":** applies to `WeatherTarget`, `FavoriteToggleState`, `FavoriteToggleNotice`, `AddFavoriteOutcome`.
- **"No raw values in widgets":** star colours from `context.colors`, sizes from `AppIconButton` / tokens, motion from `AppDurations`.
- **"Condition tint only in the hero, Day summary, favourite wells and onboarding illustration":** the app bar and star stay neutral.
- **"Use `context.router` only"; "Widgets get Blocs via `BlocProvider(create: (_) => getIt<…>())`"** (with params).
- **"Don't change public contracts mid-phase without flagging":** `WeatherBloc`'s constructor (new param) and the shared-page refactor of `HomePage` are flagged (Open questions 2, 3).

## 13. Edge cases and errors

**Failure → UI (DESIGN.md §8.3, through `FailureCopy`):**

| Failure | No content on screen | Content on screen (refresh) | Star action |
|---|---|---|---|
| `NetworkFailure` | `AppErrorView` "You're offline" + Retry | keep content, snackbar "No connection. Showing saved weather" | — |
| `UnauthorizedFailure` | "Weather service unavailable" + Retry (+ dev hint) | keep, snackbar title | — |
| `RateLimitFailure` | "Too many requests" + Retry | keep, snackbar title | — |
| `NotFoundFailure` | "City not found" + "Search again" → `SearchRoute()` | keep, snackbar title | — |
| `ServerFailure` / `UnknownFailure` / `CacheFailure` | "Something went wrong" + Retry | keep, snackbar title | snackbar "Something went wrong", star unchanged |
| Location failures | not reachable | not reachable | — |

**Odd inputs and situations:**

| Case | Behaviour |
|---|---|
| Route city shares a D7 key with Home's GPS row under another name | Cached bundle shown with the route city's name; the fetch rewrites `cityJson` with the route city; Home later reuses that name on a cache hit (Open question 8) |
| Corrupt cache row | `CacheFailure` → miss → skeleton → fetch overwrites |
| Air quality call fails | `airQuality: null`, AQI card hidden (F3) |
| Cache days old, no network | Stale content, past slots dropped, empty sections hidden, refresh snackbar on pull |
| 10 favourites, city not saved | Star looks disabled; tap → limit snackbar, no write |
| 10 favourites, city saved | Remove works; star enabled after |
| Count changes to 10 in another page while this one is open | Star switches to the disabled look live (count stream) |
| `AddFavorite` sees 10 although the UI had 9 (race) | `limitReached` → same snackbar, nothing written |
| Double tap on the star | Second tap ignored while `isUpdating`; the unique `(lat, lon)` key also prevents a duplicate row |
| Same city saved with slightly different coordinates (another geocoding result) | Treated as a different city (exact match, Open question 15) |
| City with no `state` | Saved with `state = null` |
| Drift stream error | Logged; star keeps its last value (Open question 14) |
| Two City weather pages for the same city in the stack | Both stars update from the same stream |
| Units or language switched while on the page | Re-render only; no request |
| Retry tapped repeatedly | `restartable()`: newest wins |
| Page popped during a fetch | Bloc closed by `BlocProvider`; late results are dropped by bloc |
| Rotation / resize across breakpoints | Re-layout by width; state kept; the title visibility is recomputed from the new scroll position |
| Very long city name | Hero wraps to 2 lines then ellipsis (F3); app bar title one line, ellipsis |

## 14. Testing requirements

**Unit, domain (100 %)**
- `AddFavorite`: under the limit → `add` called, `Success(added)`; at 10 → `Success(limitReached)` and `add` **not** called; at 9 → added; `count` `Err` → `Err`, no `add`; `add` `Err` → `Err`.
- `RemoveFavorite`, `WatchIsFavorite`, `WatchFavoritesCount`: forwarding (stream values pass through, in order).
- `AddFavoriteOutcome` needs no test beyond its use in the above.

**Unit, data (≥ 90 %)**
- `FavoritesLocalDataSource` on `NativeDatabase.memory()`: `watchIsFavorite` emits `false`, then `true` after insert, then `false` after delete; `distinct` (no repeat on unrelated inserts); `watchCount` 0 → 1 → 0; `count`; insert duplicate `(lat, lon)` → still one row; null `state`; delete a missing row → no error; a Drift error (closed database) → `CacheException`.
- `FavoritesRepositoryImpl` (mocked data source, `FakeClock`, mocked `AppLogger`): `add` writes `addedAt = clock.now()` and the city fields; `CacheException` → `Err(CacheFailure)` for `add` / `remove` / `count`; streams pass through; a stream error is logged and doesn't reach the listener.
- Drift schema test still passes against `drift_schema_v1.json` (no change).

**Bloc (≥ 90 %)**
- `WeatherBloc`, city target: one `bloc_test` per row of §8's city table, named by behaviour, e.g. `'emits [loading, loaded(cached), loaded(fresh)] for a city when a cache exists and the fetch succeeds'`, `'never resolves the device location for a city target'`, `'shows the route city name over a cached bundle saved under another name'`, `'ignores locationAccessRequested for a city target'`, `'drops a second refresh for a city while one is running'`.
- `WeatherBloc`, Home target: all existing F3 tests updated to pass `WeatherTarget.currentLocation()` and still green.
- `FavoriteToggleCubit`: every sequence in §8, plus `close()` cancels both subscriptions (stream controllers report no listener).

**Widget**
- `CityWeatherPage` / `_CityWeatherView` with `MockBloc<WeatherEvent, WeatherState>`, `MockCubit<FavoriteToggleState>` and a mock `StackRouter`: each state renders the right widget (skeleton, content, stale, error); Retry dispatches `requested`; "Search again" pushes `SearchRoute()`; refresh snackbar once per failed refresh (Network vs other copy); day tap pushes `DayDetailRoute` with the tapped day, the bundle city and offset; pull to refresh completes when the state settles.
- App bar: title hidden at the top in content (and absent from the semantics tree), shown after scrolling past the hero, hidden again on scroll back; hidden in loading; shown in error; zero-duration under `disableAnimations`.
- Star: icon, colour and tooltip for not favourite / favourite / at limit; `toggled` semantics; tap calls `toggle()`; `onPressed: null` in `loading`; `limitReached` notice → snackbar "You can save up to 10 cities"; `failed` notice → "Something went wrong"; two limit notices in a row → two snackbars (replaced, not queued).
- `FavoriteStarButton` on its own: three visual states, 48 × 48 hit area, bounce skipped with `disableAnimations`.
- Layout: City weather at 390, 700 and 1194 widths (two panes only at ≥ 840); text scale 2.0 on 390 × 844 and 320 × 568 with no overflow; light and dark.
- Shared Home/City pieces (Open question 3): Home's existing widget tests pass unchanged apart from the `WeatherTarget` param.
- Router: `app_router_test.dart` resolves `CityWeatherRoute` at `/city/:lat/:lon` with its args; `/city/day` still resolves.
- `injection_test.dart`: `WeatherBloc` (both targets), `FavoriteToggleCubit` (with a `City`), the four favourites use cases, `FavoritesRepository`, `FavoritesLocalDataSource` resolve.
- `arb_test.dart`: the three new keys exist in en and hi with descriptions and placeholders.

**Golden (alchemist, DESIGN.md §9):** none of the §9 entries is new in F4 (`WeatherHeroCard`, `HourlyTile`, `DailyForecastRow`, `DetailTile`, `AirQualityCard` were done in F3). The existing goldens must not change; no `--update-goldens`. A `FavoriteStarButton` golden is optional (Open question 12).

**Integration:** none in F4 ("add favourite" is part of the Phase 9 flow).

**Coverage:** domain 100 % (favourites use cases), data and Bloc/Cubit ≥ 90 %, overall ≥ 80 % (`very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`).

## 15. Definition of done

- [ ] AC-1.1–1.3: City weather shows the route city's weather in `WeatherView`, identical to Home's body, under the route city's name; no refetch on units or language
- [ ] AC-2.1–2.3: cache first then network for the route city, skeleton with placeholder data, cache row replaced, stale at > 10 min
- [ ] AC-3.1–3.4: pull to refresh (droppable), refresh snackbars, error views with §8.3 copy, Retry, "Search again", no location UI
- [ ] AC-4.1–4.4: back, collapsing title (hidden at top, shown after the hero, hidden in loading, shown in error), neutral app bar
- [ ] AC-5.1–5.6: star icons, colours, tooltips, add/remove through use cases, live updates from Drift, bounce with reduce motion, taps ignored while updating, failure snackbar
- [ ] AC-6.1–6.4: D6 limit look and snackbar, cap enforced in `AddFavorite`, remove at the limit, idempotent add
- [ ] AC-7.1–7.2: Day detail push with typed args; `context.router` only
- [ ] `WeatherTarget` + `WeatherBloc` city target; every §8 city sequence covered by `bloc_test`; all F3 Home bloc and widget tests green
- [ ] Favourites domain (`FavoritesRepository`, `AddFavoriteOutcome`, 4 use cases) and data (`FavoritesLocalDataSource`, `FavoritesRepositoryImpl`) added; `.gitkeep` removed from `features/favorites/data` and `domain`
- [ ] `FavoriteToggleCubit` and `FavoriteStarButton` built; every §8 cubit sequence covered
- [ ] `CityWeatherRoute` registered, `app_router.gr.dart` regenerated
- [ ] ARB: 3 new keys in en + hi (Hindi flagged for review), `flutter gen-l10n` run, generated files committed
- [ ] Drift schema unchanged (`schemaVersion` 1, snapshot test green); existing goldens unchanged
- [ ] `dart run build_runner build --delete-conflicting-outputs` produces no diff
- [ ] `dart format --set-exit-if-changed lib test integration_test` passes
- [ ] `flutter analyze`: 0 issues
- [ ] `very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random` passes; domain 100 %, data and Bloc/Cubit ≥ 90 %
- [ ] `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json` builds
- [ ] Manual device check: deferred until F6 or F7 adds an entry point (Open question 7)
- [ ] `project-overview.md` (§5 route args, §9 `WatchFavoritesCount`, §10 `WeatherBloc` target and `FavoriteToggleCubit` home) and `DESIGN.md` (§8.2 new keys, any accepted default below) updated for what the user approves

## 16. Open questions

1. **[non-blocking] Route path vs the `City` argument.** §5 fixes `/city/:lat/:lon`, but the page needs the city's name, country and state too, and v1 has no deep links. auto_route fills path params only from `@PathParam` arguments, so a `City`-only page may leave the path unfilled. *Default:* keep the §5 path; `CityWeatherPage({@PathParam('lat') required double lat, @PathParam('lon') required double lon, required City city})`; callers push `CityWeatherRoute(lat: city.lat, lon: city.lon, city: city)`; the page uses `city` and asserts in debug that the path values match. The required typed `City` means the route can't be opened from a URL, which is fine for v1. *Alternatives:* (a) path `/city` with only `City` (changes §5); (b) `name` / `country` / `state` as `@QueryParam`s, which makes it deep-linkable but splits the entity.
2. **[non-blocking] How `WeatherBloc` learns its target.** §10 lists one `WeatherBloc` for Home and City weather; F3 hard-wired it to "resolve the location". *Default:* a freezed sealed `WeatherTarget` (`currentLocation()` | `city(City)`) passed as an `@factoryParam` (the `AppSettingsCubit` precedent), fixed for the Bloc's life. The Home-only events are ignored for a city target, and `HomePage` passes `currentLocation()`. This changes the Bloc's constructor (F3 public contract). *Alternative:* a new event `cityRequested(City)` that stores the target on first use, which leaves Home untouched but makes the Bloc's mode mutable.
3. **[non-blocking] Sharing page logic between Home and City weather.** `HomePage` holds the refresh-failure snackbar listener, the `_onRefresh` completer, the skeleton and the error-view mapping. Copying them into `CityWeatherPage` would be duplicate template code. *Default:* move the shared parts into `features/weather/presentation/widgets/` (for example a `WeatherStateBody` that renders `initial` / `loading` / `loaded` / `error` with the refresh listener, and takes a builder for `noLocation`, which only Home uses). `HomePage` keeps only its location UI. Home's behaviour and tests don't change. *Alternative:* accept the duplication in F4.
4. **[non-blocking] Detecting "scrolled past the hero".** DESIGN.md §6.5 says the title appears after scrolling past the hero, but `WeatherView` owns its `CustomScrollView` and doesn't expose the hero's height. F3 said F4 would reuse `WeatherView` "unchanged". *Default:* add one optional, additive callback to `WeatherView`, `ValueChanged<bool>? onHeroVisibilityChanged`, computed inside from the rendered hero (Home passes nothing; its goldens and tests don't change). *Alternative:* the page wraps `WeatherView` in a `NotificationListener<ScrollNotification>` and shows the title at any offset > 0, which is simpler but less faithful to the design.
5. **[non-blocking] The star needs the favourites count, and §9 has no use case for it.** DESIGN.md §5.2 wants a disabled-looking star at 10 favourites, so the cubit must know the count before the tap. §9's `WatchFavorites` needs the `FavoriteCity` entity with `sortOrder`, which only exists after F7's v2 migration. *Default:* add `WatchFavoritesCount` (`Stream<int>`) to §9 and leave `WatchFavorites` for F7. *Alternative:* skip the disabled look and show the snackbar only after `AddFavorite` reports the limit.
6. **[non-blocking] Where `FavoriteToggleCubit` and `FavoriteStarButton` live.** §10 scopes the cubit to City weather and DESIGN.md §5.2 lists the star under the weather feature, but the favourites logic is the favourites feature's. `city_weather_page.dart` is in weather (§13) and may not import `favorites/presentation/`. *Default:* both in `features/weather/presentation/` (`cubit/`, `widgets/`), depending only on favourites **domain** use cases. *Alternative:* put them in `favorites/presentation/` and add a documented exception to the dependency rule.
7. **[non-blocking] No way to reach City weather in the running app.** Search (F6) and the Favourites list (F7) are placeholders, so F4 can only be checked through widget and router tests. *Default:* accept it; the manual device check waits for F6. Don't wire a temporary entry point ("no 'while I'm here' features"). *Alternative:* build F6 next so the flow can be tried end to end.
8. **[non-blocking] One D7 cache row, two names.** `cached_weather` keys on rounded coordinates and stores one `cityJson`. Home's reverse-geocoded name (for example "Shivajinagar") and a searched "Pune" can share a row, so a cache hit may carry the other name, and each fetch overwrites the name the other screen reuses. *Default:* City weather always shows the route city's name (the Bloc replaces `city` on a cached bundle). Home keeps its F3 behaviour, so after a City weather fetch Home may show the searched name until its next geocoding. *Alternative:* add the name to the cache key (changes D7).
9. **[non-blocking] "Search again" on City weather.** `NotFoundFailure` offers "Search again". The user usually arrived from Search, so pushing Search again stacks Search → City → Search. *Default:* push `SearchRoute()` as Home does (one behaviour for one `ErrorAction`). *Alternative:* pop back when the previous route is Search.
10. **[non-blocking] Tablet chrome.** DESIGN.md doesn't say whether City weather keeps the navigation rail on tablets. *Default:* a root route like Search and Day detail, full screen over the shell, no rail. *Alternative:* nest it inside the shell's Home or Favourites stack so the rail stays visible.
11. **[non-blocking] How `AddFavorite` reports the limit.** D6 says "enforce in the use case", but §8's sealed `Failure` has no limit case, and `FailureCopy` would need error-view copy and an action for a snackbar-only message. *Default:* `Future<Result<AddFavoriteOutcome>>` with `enum AddFavoriteOutcome { added, limitReached }`, so the limit is a business outcome and `Failure` stays as locked in §8. *Alternative:* add `FavoritesLimitFailure` to `Failure` and `FailureCopy`, which touches every exhaustive `Failure` switch.
12. **[non-blocking] Goldens.** DESIGN.md §9 doesn't list `FavoriteStarButton` or the City weather page. *Default:* no new goldens; widget tests cover the star's states. *Alternative:* a `FavoriteStarButton` golden (off / on / at limit, light + dark), and §9 updated.
13. **[non-blocking] Artboards not checked.** `.claude/docs/design/screens/` doesn't exist, and the canvas wasn't opened. In particular, `CityWeather` may show whether the "favourite on" star sits on a `primary-container` circle (DESIGN.md §3.1 lists "star (favourite on) background" under `primary-container`, but §5.2 describes only the `sun` star). *Default:* DESIGN.md §5.2 wins (no background). Compare `CityWeather`, `CityWeatherScrolled` and `CityFavLimit` before building and flag differences.
14. **[non-blocking] Errors on Drift streams.** "No `try/catch` in Blocs" and "nothing above the repository sees an exception" leave stream errors undefined; `Stream<T>` contracts can't carry a `Result`. *Default:* the repository logs a stream error and swallows it, so the star keeps its last value. *Alternative:* `Stream<Result<bool>>`, with the cubit showing the failure.
15. **[non-blocking] Matching a city to a favourite.** The `favorites` table is unique on exact `(lat, lon)`; D7 rounds only the weather cache key. *Default:* exact match, consistent with the table, since the same city always comes back from geocoding with the same coordinates. Two geocoding results a few metres apart count as two cities. *Alternative:* match on the D7-rounded pair (needs a query on rounded values and changes what "duplicate" means for F7).
16. **[non-blocking] Filled star contrast in light theme.** `sun` (`#F2A93B`) on `bg` (`#F4F6F8`) is about 1.8:1, under §7's 3:1 for icons that carry meaning (dark theme is about 10:1). Shape (filled vs outline) and `toggled` semantics also carry the state, so colour isn't the only signal. *Default:* follow DESIGN.md §5.2 as written. *Alternative:* add an `ink` outline to the filled star or a `primary-container` well; this is a design change to agree first.
17. **[non-blocking] Removing a favourite from City weather has no Undo.** F7's swipe delete has an Undo snackbar; DESIGN.md §5.2 gives the star no feedback beyond the icon. *Default:* no snackbar on add or remove (only the limit and failure snackbars). *Alternative:* a "{city} removed" + Undo snackbar reusing `cityRemoved` / `undo`.
18. **[non-blocking] New Hindi strings.** The three §10 Hindi drafts need the user's native review in `app_hi.arb` before merge.

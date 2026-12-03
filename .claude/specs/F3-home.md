# Spec F3-home: Home (current location weather)

> Source: project-overview.md §1, §4 F3 (+ F2, F4, F5, F6, F8, F9 where they touch it), §5, §6 (flows 2, 4, 6, 7, 8), §7 (D1–D5, D7), §8, §9, §10, §11, §13, §14, §15 (Phase 5) · DESIGN.md §1–§3 (tints, AQI, type, spacing, radius, motion, breakpoints), §5.1, §5.2, §6.3, §6.4, §6.11, §7, §8.2–§8.4, §9 · CLAUDE.md "Architecture rules", "Product decisions", "UI rules", "Accessibility & localization", "Testing" · Status: draft · Written: 2026-12-03

## 1. Goal

The Home tab shows the weather where the user is, at a glance: a condition-tinted hero (city, temperature, condition, feels like, today's high and low), the next 24 hours, air quality, a details grid and a 5-day list whose rows open Day detail. It opens instantly from the cache and then refreshes from the network (D1), works offline with saved data, and has a designed state for every case: skeleton, content, stale, offline, no location and error. The location comes from GPS when permission is granted, otherwise from the home city saved in F2. In the template, F3 is the first full vertical slice and demonstrates these §1 patterns: **"REST API + Retrofit + interceptors"** (`WeatherApi`, `GeocodingApi` on core's `Dio`), **"Offline-first (cache first, then network)"** (Drift `cached_weather`, D1/D7), **"Device permissions and services"** (GPS through `LocationService`), and the pure domain aggregator (D5) with 100 % coverage.

## 2. Scope

**In:**
- Weather feature, all three layers: entities (§8), `WeatherRepository` + impl, `WeatherApi` (Retrofit: `/data/2.5/weather`, `/forecast`, `/air_pollution`), remote and local (Drift) data sources, DTOs + mappers, the D7 cache key, and the use cases `GetCachedWeather`, `FetchWeather`, `AggregateDailyForecast` (D5) and `ResolveWeatherLocation` (Open question 6).
- Location additions: `LocationRepository.getCurrentPosition()`, `GetCurrentPosition`; reverse geocoding (`GeocodingApi.reverse`, `GeocodingRepository`, `GetCityFromCoordinates`, `CityDto` + mapper).
- Settings addition: `SettingsRepository.getHomeCity()`, `SettingsLocalDataSource.readHomeCity()`, `GetHomeCity`.
- `WeatherBloc` (§10) for Home: `WeatherRequested`, `WeatherRefreshed` (droppable), plus the Home-only location events in §8 (Open question 7).
- `HomePage` at `/home` and the shared `WeatherView` with its widgets: `WeatherHeroCard`, `HourlyForecastStrip` / `HourlyTile`, `AirQualityCard`, `WeatherDetailsGrid` / `DetailTile` (incl. the sunrise/sunset tile), `DailyForecastList` / `DailyForecastRow` (temperature range bar), `LastUpdatedLabel`.
- Core presentation helpers named in §13: `UnitFormatter`, `DateFormatter`; plus `ConditionLabel` (D3), `ConditionTintMapper` (DESIGN.md §3.2), `CompassDirection`, and a `Clock` abstraction (Open question 12).
- The main shell slice needed to host a Home tab: `AdaptiveScaffold`, `AutoTabsRouter`, routes `/home`, `/favorites`, `/settings` with Favorites and Settings as blank placeholders (Open question 1, **blocking**).
- A placeholder `DayDetailRoute` (`/city/day`) with its typed argument, so a 5-day row can navigate (Open question 3).
- New ARB keys (en + hi) in §10, goldens from DESIGN.md §9 for the weather widgets, and all tests in §14.

**Out (deferred):**
- City weather page, `FavoriteStarButton`, `FavoriteToggleCubit`, a `WeatherBloc` "city" target: **F4 / Phase 5**. F3 builds `WeatherView` so F4 reuses it unchanged.
- Day detail content (`DaySummaryHeader`, `DayDetailSlotTile`): **F5 / Phase 5**. F3 only registers the route and its argument contract.
- Search page, `SearchBloc`, recents, direct geocoding (`GeocodingApi.direct`): **F6 / Phase 6**. Home only pushes the existing placeholder `SearchRoute`.
- Favorites tab content and the Drift v2 migration: **F7 / Phase 7**. Settings tab content, unit/theme/language pickers and the Home-city row: **F8 / Phase 4**.
- `ConnectivityCubit` and the app-wide `OfflineBanner` in the shell: **F9 / Phase 8** (Open question 2). F3 covers offline through cached content, the stale label, the "No connection" snackbar and the offline error view.
- Lottie, launcher icons, tablet polish beyond §3.10's two panes: **Phase 8**. Integration test (`app_flow_test.dart`) and CI: **Phase 9**.
- `CheckLocationPermission` (§9): not needed by F3 (Open question 8). City names in Hindi (`local_names`): not in v1 (Open question 20).
- Cache eviction for old `cached_weather` rows (Open question 17).

## 3. Dependencies

Already built and assumed:
- **Phase 2:** `Result` / `Success` / `Err`, sealed `Failure`, `guardResult` / `failureFor`, `guardRequest`, `createDio` (ApiKey → Retry → `TalkerLogInterceptor` → ErrorMapper; base URL `OPENWEATHER_BASE_URL`), `NetworkPolicy`, `AppLogger`, `AppBlocObserver`, Atmos theme (`context.colors` / `conditions` / `aqi` / `text`, `AppTextStyles.tempHero` / `tempLarge`, `AppSpacing`, `AppRadius`, `AppDurations.resolve`, `AppBreakpoints.windowSizeOf` / `pagePadding` / `maxContentWidth` / `paneGutter` / `isRailExtended`, `ConditionTintKey`, `AqiColors.backgroundFor` / `foregroundFor`), `WeatherIconMapper.iconFor(code:, isDay:)` + the 10 SVGs via flutter_gen, shared widgets (`AppLoader`, `AppErrorView` + `ErrorAction`, `FailureCopy`, `EmptyStateView`, `AppIconButton`, `SectionHeader`, `showAppSnackBar`, `OfflineBanner`), l10n (`context.l10n`, condition keys `cond*`, weather labels), `pumpApp` / `golden_frame` test helpers.
- **Phase 3:** `AppDatabase` v1 with `cached_weather` (`cacheKey` PK, `cityJson`, `payloadJson`, `fetchedAt`), `PreferencesStore` + `PreferenceKey.homeCity`, `NetworkInfo`, `LocationService.getCurrentPosition()` (low accuracy, 15 s limit then last known; throws the three location exceptions; never prompts).
- **F1:** `AppRouter`, `MainShellRoute` (`/`, guarded), `AppSettingsCubit` (state `AppSettings` with `units`), `App` with `MaterialApp.router`.
- **F2:** `City`, `LocationRepository` (+ impl), `RequestLocationPermission`, `OpenAppSettings`, `OpenLocationSettings`, `SetHomeCity`, `HomeCityDto` + `home_city_mapper` (both directions), `SearchRoute({SearchPurpose purpose})` returning `City?` (placeholder page), `showLocationAccessSheet` (in `features/onboarding/presentation/widgets/`, Open question 9).

Missing from the codebase, and needed by F3:
- **The main shell is a blank placeholder** (`MainShellPage` → `Scaffold()`), with no `AdaptiveScaffold` and no tab routes. Phase 4's shell slice was never built (Open question 1, **blocking**).
- `features/weather/` holds only `.gitkeep`. There is no `WeatherApi`, no weather entity, no `GeocodingApi` / `GeocodingRepository`, no `GetHomeCity`, no `UnitFormatter` / `DateFormatter` (both listed in §13 under `core/utils/`), no `ConnectivityCubit`.
- `test/fixtures/` has only `home_city.json`; F3 adds the OpenWeather fixtures.
- The artboard PNGs (`.claude/docs/design/screens/*.png`) are not in the repo. This spec was written from DESIGN.md §5.2, §6.4 and §6.11 (artboards `Main`, `HomeDark`, `HomeTablet`, `HomeMedium`, `HomeLoading`, `HomeOffline`, `HomeOfflineNoCache`, `HomeOfflineDark`, `HomeNoLocation`, `HomeError`, `HomeImperial`, `HomeHindi`, `HomeLargeText`, `ConditionTints`). The canvas was not opened; check those artboards before building (Open question 21).

## 4. User stories and acceptance criteria

**US-1: Home shows weather for the device's location.**
- AC-1.1 Given location permission is granted, services are on and a fix is available, when Home opens, then it fetches weather for the **device** coordinates and the hero shows the reverse-geocoded city name (`GetCityFromCoordinates`), not the home city.
- AC-1.2 The view shows, top to bottom (compact): hero → hourly strip → air quality → details → 5-day list → "Updated …" footer (DESIGN.md §5.2 `WeatherView` order; Open question 18).
- AC-1.3 Hero: location pin + city name (`headline`, max 2 lines, ellipsis) + caption "IN · Tue, 3 Dec" (country code · city-local date); `temp-hero` temperature with the unit superscript ("28" + "°C"); 96 dp condition icon; condition label (`title`, from `ConditionLabel`, D3); one line "Feels like 30° · H 31° · L 21°". All hero text uses the tint's `onContainer` / `onContainerMuted`.
- AC-1.4 The hero background is `context.conditions.of(ConditionTintMapper.keyFor(code:, isDay:))`. `clear` at night uses `clearNight`; every other group has one tint (DESIGN.md §3.2).
- AC-1.5 Hourly strip: section header "Next 24 hours", 8 tiles. Tile 1 is "Now" (current temperature and condition); tiles 2–8 are the next 7 forecast slots (Open question 10). Each tile: time `HH:mm` in **city local time** (D4), 32 dp icon (night variant from the slot's `isDay`), temperature (tabular), and rain chance in `context.colors.rain` only when ≥ 10 %.
- AC-1.6 5-day list: section header "5-day forecast", up to 5 rows from `AggregateDailyForecast` (D5). The first row reads "Today" when it is the city's current date; others use the short weekday ("Wed"). Each row: 28 dp icon of the dominant condition, rain chance (max of the day's slots, hidden < 10 %), min (`body`, muted) – range bar – max (`title`). The bar's fill spans the day's min..max within the overall min..max of the shown days, single `primary` fill on a `surface-2` track.
- AC-1.7 Details grid: Humidity (%), Wind (speed + compass label "NW" + arrow rotated by `windDeg`), Pressure, Visibility, Cloud cover (%), and one wide Sunrise / Sunset tile (times in city local time, D4) with a small sun arc. 2 columns (compact/medium), 3 columns (expanded), 1 column at text scale ≥ 1.6.
- AC-1.8 Air quality card: "Air quality" + AQI pill (`context.aqi.backgroundFor(aqi)` / `foregroundFor(aqi)`, number + label "Moderate"); a 5-segment scale with the active segment 12 tall and the others 6; PM2.5, PM10, O₃, NO₂ values (tabular) with "µg/m³". Hidden when air quality is unavailable (Open question 14).
- AC-1.9 Units follow `AppSettingsCubit.state.units`: metric shows °C, km/h, hPa, km; imperial shows °F, mph, inHg (2 decimals), mi (1 decimal under 10). Changing units rebuilds the view and makes **no** request (D2).
- AC-1.10 Changing the language rebuilds every label, condition and weekday and makes **no** request (D3).

**US-2: Fallback to the home city.**
- AC-2.1 Given GPS can't be used (permission `denied` / `deniedForever`, services off, or the fix fails) and a home city is saved, then Home shows weather for the home city, with its saved name.
- AC-2.2 Given GPS works, the home city is ignored, even when it is saved.

**US-3: No location source.**
- AC-3.1 Given GPS can't be used and no home city is saved, then Home shows `EmptyStateView`: `location_off_rounded` icon, title "Where should we look?", body "Turn on location or pick a city to see the forecast.", primary "Enable location", secondary "Search a city" (DESIGN.md §6.4, artboard `HomeNoLocation`).
- AC-3.2 "Enable location" runs `RequestLocationPermission` (services check, then the system prompt). The primary button shows its loading state meanwhile. Granted → Home loads (skeleton, then content). Plain `denied` → back to the empty state, nothing else.
- AC-3.3 `deniedForever` or services off → the shared location-access sheet opens with the `FailureCopy` for that failure ("Location access is off" / "Location services are off"). "Open settings" → `OpenAppSettings`; "Turn on location" → `OpenLocationSettings`; "Search a city" → AC-3.4; dismiss → nothing. Each tap that ends blocked opens the sheet again.
- AC-3.4 "Search a city" pushes `SearchRoute(purpose: SearchPurpose.pickHomeCity)`. A returned `City` is saved with `SetHomeCity` and Home loads it. `null` → nothing changes.

**US-4: Cache first, then network (D1, D7).**
- AC-4.1 Given a cached payload exists for the location's cache key, when Home opens, then the cached weather is shown **before** any network response, and a fetch starts straight away.
- AC-4.2 The cache key is `"<lat>,<lon>"`, each rounded to 2 decimals (`"18.52,73.86"`), so two GPS fixes a few metres apart share one row. `-0.00` is written `0.00`.
- AC-4.3 A successful fetch replaces the row for that key (city, payload, `fetchedAt`) and the view shows the fresh data.
- AC-4.4 Given no cache, then the loading state is `AppLoader` over `WeatherView(WeatherBundle.placeholder())` (skeleton, screen readers hear "Loading"), never a centred spinner.
- AC-4.5 Requests always send metric units and never `lang` (D2, D3; enforced by `ApiKeyInterceptor`, verified in data tests).

**US-5: Stale data.**
- AC-5.1 Given the shown data was fetched **more than** 10 minutes ago (`now − fetchedAt > 10 min`), then the hero shows a stale pill with a clock icon and "Updated 25 min ago", and the footer label turns `warning` with a clock icon.
- AC-5.2 At exactly 10 minutes the data is not stale. Fresh data shows no pill and an `ink-faint` footer ("Updated just now" under 1 minute).

**US-6: Pull to refresh.**
- AC-6.1 Pulling down on the content runs `WeatherRefreshed`. The content stays on screen; a second pull while one is running is dropped (`droppable()`).
- AC-6.2 Success → fresh data, not stale. The `RefreshIndicator` completes when the refresh settles.
- AC-6.3 `NetworkFailure` while content is shown → the content stays (now marked stale if > 10 min) and a snackbar says "No connection. Showing saved weather" (DESIGN.md §6.4).
- AC-6.4 Any other failure while content is shown → the content stays and a snackbar shows that failure's `FailureCopy` title (Open question 13).

**US-7: Errors without cache.**
- AC-7.1 Given no cache and the fetch (or reverse geocoding) fails, then Home shows `AppErrorView` with the §8.3 copy for the failure: `NetworkFailure` → "You're offline" / "Connect to the internet to load the forecast." / Retry (artboard `HomeOfflineNoCache`); 401 → "Weather service unavailable" (+ dev hint in the dev flavor); 429 → "Too many requests"; 5xx / unknown / cache → "Something went wrong".
- AC-7.2 "Retry" runs `WeatherRequested` again (skeleton, then content or the error).
- AC-7.3 `NotFoundFailure` (reverse geocoding found no place) → "City not found" / "Search again"; "Search again" pushes `SearchRoute(purpose: SearchPurpose.browse)`.

**US-8: Navigation from Home.**
- AC-8.1 The app bar (no title, `bg`, no scroll-under tint) has one trailing `AppIconButton` (`search_rounded`, tooltip "Search for a city") that pushes `SearchRoute()` (browse mode).
- AC-8.2 Tapping a 5-day row pushes `DayDetailRoute(day:, city:, utcOffset:)` with the tapped `DailyForecast`. No network call, no Bloc.
- AC-8.3 Navigation uses `context.router` only.

**US-9: Shell and layout.**
- AC-9.1 After onboarding (or on a returning launch) the shell opens on the Home tab. Compact: bottom `NavigationBar` with Home / Favourites / Settings (`home_rounded`, `star_rounded`, `settings_rounded`). Medium and expanded: `NavigationRail`, extended labels at ≥ 1200.
- AC-9.2 Compact (< 600): single column, horizontal padding 16. Medium (600–839): single column, max 640 wide, centred, padding 24. Expanded (≥ 840): two panes, left 5/12 = hero + hourly, right 7/12 = AQI + details + 5-day + footer, padding 32, gutter 24 (DESIGN.md §3.10, artboards `HomeMedium`, `HomeTablet`).
- AC-9.3 Light and dark themes use tokens only (artboards `Main`, `HomeDark`). No raw colours, sizes, radii or durations in widgets.

## 5. Screens and states

### Main shell `/` (minimal slice, Open question 1)
- `MainShellPage` → `AutoTabsRouter` with `HomeRoute`, `FavoritesRoute`, `SettingsRoute` → `AdaptiveScaffold` (`lib/app/view/adaptive_scaffold.dart`, DESIGN.md §5.1): `NavigationBar` (compact) ↔ `NavigationRail` (medium+, extended ≥ `AppBreakpoints.railExtended`). Indicator, height 72 and colours from `navigationBarTheme` / `navigationRailTheme`. Branch on width with `LayoutBuilder` + `AppBreakpoints.windowSizeOf`.
- `FavoritesPage` and `SettingsPage`: blank `@RoutePage` placeholders in `features/favorites/presentation/pages/` and `features/settings/presentation/pages/`, filled by F7 / F8.
- No offline banner in F3 (Open question 2).

### Home `/home`
Artboards: `Main`, `HomeDark`, `HomeTablet`, `HomeMedium`, `HomeLoading`, `HomeOffline`, `HomeOfflineNoCache`, `HomeOfflineDark`, `HomeNoLocation`, `HomeError`, `HomeImperial`, `HomeHindi`, `HomeLargeText`.

`HomePage` (`features/weather/presentation/pages/home_page.dart`, `@RoutePage`) → `BlocProvider(create: (_) => getIt<WeatherBloc>()..add(const WeatherEvent.requested()))` → private `_HomeView`: `Scaffold` (bg `bg`) with a transparent `AppBar` (search action) and a body switched exhaustively on `WeatherState`:

| State | UI |
|---|---|
| `initial` / `loading` | `AppLoader(child: WeatherView(bundle: WeatherBundle.placeholder(), …))`, not scrollable-refreshable |
| `loaded(bundle, isRefreshing: false, refreshFailure: null)`, `bundle.isStale == false` | **Content**: `WeatherView` in a `RefreshIndicator` |
| `loaded(...)`, `bundle.isStale == true` | **Stale**: content + hero stale pill + `warning` footer |
| `loaded(..., isRefreshing: true)` | Content as above; the pull indicator shows while the refresh runs. A cache-first load shows the cached bundle here without a visible indicator |
| `loaded(..., refreshFailure: NetworkFailure)` | **Offline with cache**: content (stale if > 10 min) + snackbar "No connection. Showing saved weather" (once per failed refresh) |
| `loaded(..., refreshFailure: other)` | Content + snackbar with `FailureCopy.of(f).title` |
| `noLocation(isRequesting, blockedBy)` | **Empty**: `EmptyStateView` (US-3). `isRequesting` → primary in loading state (needs an `isLoading` flag on `StateViewAction`, Open question 9). `blockedBy` → listener opens the location-access sheet |
| `error(failure)` | **Error / offline without cache**: `AppErrorView(failure:, onAction:)` |

`onAction` (exhaustive `switch` on `ErrorAction`): `retry` → `WeatherEvent.requested()`; `search` → push `SearchRoute()` (browse); `requestLocationPermission` → `locationAccessRequested`; `enableLocationService` → `locationSettingsRequested`; `openAppSettings` → `appSettingsRequested`. Only `retry` and `search` are reachable from `error` in practice (location failures end in `noLocation`).

### `WeatherView` (shared with F4)
`features/weather/presentation/widgets/weather_view.dart`. Inputs: `WeatherBundle bundle`, `Units units`, `DateTime now` (for relative time, from the state), `Future<void> Function()? onRefresh` (null → no `RefreshIndicator`, used by the skeleton), `ValueChanged<DailyForecast> onDayTap`. It reads its width with `LayoutBuilder` (DESIGN.md's `layout` input is derived, not passed).

- Compact / medium: one `CustomScrollView` with `SliverPadding` (`AppBreakpoints.pagePadding`) and, on medium, a `SliverConstrainedCrossAxis` / centred `ConstrainedBox` at `maxContentWidth`. Sections separated by `AppSpacing.s6`.
- Expanded: one scroll view whose content is a `Row` of two `Expanded(flex: 5)` / `Expanded(flex: 7)` columns separated by `AppBreakpoints.paneGutter` (one `RefreshIndicator` for both panes; Open question 19).
- Widgets (all `const` constructors, plain values or entities, no logic beyond formatting):
  - `WeatherHeroCard`: `radius-xl` container in the tint, padding `s5`. Stale pill top-right (Open question 15). At text scale ≥ 1.6 the 96 icon moves below the temperature. Tint change animates over `AppDurations.slow` (resolved for reduce motion).
  - `HourlyForecastStrip` (card, `radius-lg`) → horizontal `ListView` of `HourlyTile` (52 wide; height grows with text scale ≥ 1.3, never width-clipped). The "Now" tile has a `primary-container` background, `radius-md`.
  - `AirQualityCard` (card, `radius-lg`).
  - `WeatherDetailsGrid` → `DetailTile` (`surface`, `radius-md`, padding `s4`, icon 20 `ink-muted` + caption label, value Anek 24/30 semibold tabular, optional caption sub-value) and `SunriseSunsetTile` (spans the row, sun arc drawn with `context.colors.sun`; the dot sits at the position of `bundle.fetchedAt` between sunrise and sunset, hidden at night). The value style is a named `static const` built from `AppTextStyles` (no `TextTheme` slot for 24/30).
  - `DailyForecastList` (card, `radius-lg`) → `DailyForecastRow` (min height 56, chevron 20, `InkWell` → `onDayTap`) → `TemperatureRangeBar` (4 high, `radius-full`).
  - `LastUpdatedLabel`: caption, centred; `ink-faint` when fresh, `warning` + clock icon when stale.
- Sections with no data are omitted: no future slots → no hourly strip; no days → no 5-day list; `airQuality == null` → no AQI card (Open question 16).

### Day detail `/city/day` (route only in F3)
`DayDetailPage({required DailyForecast day, required City city, required Duration utcOffset})`: a blank placeholder with a back app bar, filled by F5 (Open question 3).

## 6. Domain

All pure Dart. Entities are freezed with no JSON.

**New: weather feature (`lib/features/weather/domain/`)**
- `entities/condition_group.dart`: `enum ConditionGroup { clear, clouds, rain, drizzle, thunderstorm, snow, atmosphere }` with `static ConditionGroup fromCode(int code)`: 2xx thunderstorm, 3xx drizzle, 5xx rain, 6xx snow, 7xx atmosphere, 800 clear, 801–804 clouds, anything else → clouds (matches `WeatherIconMapper`'s fallback).
- `entities/weather_condition.dart`: `WeatherCondition({required int code, required ConditionGroup group, required bool isDay})`. `isDay` is **new vs §8** (Open question 5): from the icon suffix `d`/`n` (current) or `sys.pod` (forecast).
- `entities/current_weather.dart`: `CurrentWeather({temp, feelsLike, tempMin, tempMax, int humidity, int pressure, windSpeed, int windDeg, int? visibility, int clouds, WeatherCondition condition, DateTime sunrise, DateTime sunset, Duration timezoneOffset})`. Temperatures °C, wind m/s, pressure hPa, visibility metres (nullable: the API omits it at times); times UTC.
- `entities/forecast_slot.dart`: `ForecastSlot({DateTime time, double temp, WeatherCondition condition, double pop, double windSpeed, int humidity})`. `time` UTC, `pop` 0–1.
- `entities/daily_forecast.dart`: `DailyForecast({DateTime date, double min, double max, WeatherCondition dominantCondition, List<ForecastSlot> slots, bool isToday})`, with a getter `double get pop` = max slot `pop` (0 when empty). `date` is the **city-local** calendar date as a UTC midnight `DateTime`. `isToday` is **new vs §8** (Open question 5).
- `entities/air_quality.dart`: `AirQuality({int aqi, double pm25, double pm10, double o3, double no2, double so2, double co})` (§8's `pm2_5` etc. in Dart naming), `aqi` 1–5, components in µg/m³.
- `entities/weather_snapshot.dart` (**new vs §8**, Open question 4): what the repository stores and returns, as fetched: `WeatherSnapshot({City city, CurrentWeather current, List<ForecastSlot> forecast, AirQuality? airQuality, DateTime fetchedAt})`.
- `entities/weather_bundle.dart`: `WeatherBundle({City city, CurrentWeather current, List<ForecastSlot> hourly, List<DailyForecast> daily, AirQuality? airQuality, DateTime fetchedAt, bool isStale})`, plus:
  - `static const staleAfter = Duration(minutes: 10)`, `hourlyCount = 8`, `dailyCount = 5`.
  - `factory WeatherBundle.assemble(WeatherSnapshot s, {required DateTime now, required List<DailyForecast> daily})`: `hourly` = forecast slots with `time > now`, sorted, first `hourlyCount`; `isStale` = `now.difference(s.fetchedAt) > staleAfter`.
  - `factory WeatherBundle.placeholder()`: fixed, plausible fake data for `AppLoader` (DESIGN.md §5.1), covered by a test.
  - Getter `({double high, double low}) get todayHighLow`: today's `DailyForecast` max/min when `daily.first.isToday`, else `current.tempMax` / `tempMin` (Open question 11).
- `entities/location_source.dart` (**new**, Open question 6): freezed sealed `LocationSource` = `.device(Coordinates coordinates)` | `.homeCity(City city)` | `.none()`.
- `repositories/weather_repository.dart`:
  ```dart
  abstract interface class WeatherRepository {
    /// The cached snapshot for [coordinates]' D7 key, or null when none.
    Future<Result<WeatherSnapshot?>> getCached(Coordinates coordinates);
    /// Current + forecast + air quality for [city], fetched in parallel and
    /// cached under [city]'s coordinates (D7).
    Future<Result<WeatherSnapshot>> fetch(City city);
  }
  ```
- Use cases (`usecases/`, one per file, `@injectable`):
  - `AggregateDailyForecast` (D5; the `ForecastAggregator` of CLAUDE.md, Open question 4): `List<DailyForecast> call(List<ForecastSlot> slots, {required Duration utcOffset, required DateTime now, double? currentTemp})`. Synchronous and pure. Rules, each tested:
    1. Shift each slot to city-local time (`time + utcOffset`) and group by local calendar date. A slot at local 00:00 belongs to the new day.
    2. Drop dates before the local "today" (`now + utcOffset`); keep the first `WeatherBundle.dailyCount` dates in order. A partial today and a partial last day are kept as they are.
    3. `min` / `max` = min / max slot `temp`; for today, `currentTemp` (when given) is folded in, so the hero and the "Today" row agree.
    4. `dominantCondition` = the most frequent `ConditionGroup`; ties go to the more severe group (thunderstorm > snow > rain > drizzle > atmosphere > clouds > clear). Within that group, the most frequent `code` (tie → the highest code). `isDay: true`.
    5. `slots` = that day's slots, sorted by time; `isToday` = date equals local today.
    6. Input order doesn't matter; empty input → empty list; slots exactly at `now` count.
  - `GetCachedWeather`: `Future<Result<WeatherBundle?>> call(Coordinates coordinates)` → `getCached` → `null` → `Success(null)`; snapshot → `Success(WeatherBundle.assemble(s, now: clock.now(), daily: aggregate(...)))`; `Err` passed through. Depends on `WeatherRepository`, `AggregateDailyForecast`, `Clock`.
  - `FetchWeather`: `Future<Result<WeatherBundle>> call(City city)` → `fetch` → assemble the same way (fresh, so `isStale == false`).
  - `ResolveWeatherLocation`: `Future<LocationSource> call()`: `GetCurrentPosition()` → `Success(c)` → `.device(c)`; any `Err` → `GetHomeCity()` → `Success(City)` → `.homeCity`; `Success(null)` or `Err` → `.none()`. Exhaustive switches, no wildcard.

**Changed: location feature**
- `LocationRepository` gains `Future<Result<Coordinates>> getCurrentPosition();` (contract change, announced in its F2 doc comment).
- New `repositories/geocoding_repository.dart`: `abstract interface class GeocodingRepository { Future<Result<City>> cityAt(Coordinates coordinates); }` (§11; F6 adds `search`).
- New use cases: `GetCurrentPosition` (`Future<Result<Coordinates>> call()`), `GetCityFromCoordinates` (`Future<Result<City>> call(Coordinates coordinates)`).

**Changed: settings feature**
- `SettingsRepository` gains `Future<Result<City?>> getHomeCity();` (contract change; F1/F2 reserved it).
- New use case `GetHomeCity` (`Future<Result<City?>> call()`), §9.

**Core (pure Dart)**
- `core/utils/clock.dart`: `abstract interface class Clock { DateTime now(); }`, and `core/utils/system_clock.dart`: `@LazySingleton(as: Clock) class SystemClock` returning `DateTime.now().toUtc()` (Open question 12).

**Failures reachable:** `NetworkFailure`, `ServerFailure`, `UnauthorizedFailure`, `NotFoundFailure` (reverse geocoding empty), `RateLimitFailure`, `CacheFailure`, the three location failures (only inside `ResolveWeatherLocation` and `RequestLocationPermission`), `UnknownFailure` (e.g. a GPS timeout with no last-known position).

## 7. Data

**Endpoints** (base `OPENWEATHER_BASE_URL`, `appid` and `units=metric` added by `ApiKeyInterceptor`; `lang` never sent):

| Client | Method | Endpoint | Query |
|---|---|---|---|
| `WeatherApi` | `current` | `GET /data/2.5/weather` | `lat`, `lon` |
| `WeatherApi` | `forecast` | `GET /data/2.5/forecast` | `lat`, `lon` (40 slots, 3-hourly) |
| `WeatherApi` | `airPollution` | `GET /data/2.5/air_pollution` | `lat`, `lon` |
| `GeocodingApi` | `reverse` | `GET /geo/1.0/reverse` | `lat`, `lon`, `limit=1` |

Requests use the exact coordinates; only the cache key is rounded (D7).

**Weather (`lib/features/weather/data/`)**
- `datasources/weather_api.dart`: `@RestApi() abstract class WeatherApi`, `@lazySingleton` with a `@factoryMethod` on core's `Dio` (Q2-C1).
- `models/` (freezed + json_serializable, one public class per file): `CurrentWeatherDto` (`main`, `wind`, `clouds`, `sys` {country, sunrise, sunset}, `weather[]` {id, icon}, `visibility?`, `timezone`, `dt`, `name`), `ForecastResponseDto` (`list[]` of `ForecastItemDto` {dt, main.temp, weather[], wind.speed, main.humidity, pop, sys.pod}, `city.timezone`), `AirPollutionDto` (`list[0]` {main.aqi, components}), plus the nested DTOs they need; `WeatherPayloadDto({CurrentWeatherDto current, ForecastResponseDto forecast, AirPollutionDto? air})` (the cache's `payloadJson`, the API's own shape); `WeatherCityDto` (name, state?, country, lat, lon) for `cityJson` (weather data can't import location's `CityDto`, the F2 precedent).
- `mappers/`: `weather_mapper.dart` (DTOs → `CurrentWeather`, `ForecastSlot`, `AirQuality`, `WeatherCondition`; unix seconds → UTC `DateTime`; `timezone` seconds → `Duration`; missing `pop` → 0; missing `wind.deg` → 0; empty `weather[]` → `ServerException` "no condition"), `weather_city_mapper.dart` (`City` ↔ `WeatherCityDto`).
- `datasources/weather_cache_key.dart`: `String weatherCacheKey(double lat, double lon)` → `toStringAsFixed(2)` each, `-0.00` normalised to `0.00`, joined with `,` (D7).
- `datasources/weather_remote_data_source.dart`: `@lazySingleton WeatherRemoteDataSource(WeatherApi)`: `current` / `forecast` / `airPollution`, each through `guardRequest`.
- `datasources/weather_local_data_source.dart`: `@lazySingleton WeatherLocalDataSource(AppDatabase)`: `Future<CachedWeatherRow?> read(String key)` and `Future<void> write({key, cityJson, payloadJson, fetchedAt})` (`insertOnConflictUpdate`). Drift / SQLite exceptions → `CacheException`.
- `repositories/weather_repository_impl.dart`: `@LazySingleton(as: WeatherRepository)`, depends on both data sources, `Clock` and `AppLogger`.
  - `getCached(c)`: `guardResult` → read row for `weatherCacheKey(c.lat, c.lon)` → decode `cityJson` + `payloadJson` → map to `WeatherSnapshot` with the row's `fetchedAt`. A row that doesn't decode → `CacheException` → `Err(CacheFailure)` (the Bloc treats it as a miss and the next fetch overwrites it).
  - `fetch(city)`: current and forecast in parallel (`Future.wait`), air quality in parallel but optional: its failure is logged and gives `airQuality: null` (Open question 14). If both required calls fail, the **current** call's exception wins. Then write the row (`fetchedAt = clock.now()`); a failed write is logged and the fresh snapshot is still returned.

**Location (`lib/features/location/data/`)**
- `datasources/geocoding_api.dart`: `@RestApi() abstract class GeocodingApi` with `reverse` only (F6 adds `direct`).
- `models/city_dto.dart` (name, state?, country, lat, lon; `local_names` ignored), `mappers/city_mapper.dart` (`CityDto.toEntity()`).
- `datasources/geocoding_remote_data_source.dart`: `cityAt(lat, lon)` via `guardRequest`; an empty list → `NotFoundException`.
- `repositories/geocoding_repository_impl.dart`: `@LazySingleton(as: GeocodingRepository)`, `guardResult`.
- `LocationRepositoryImpl.getCurrentPosition()` → `guardResult(_service.getCurrentPosition)`.

**Settings**
- `SettingsLocalDataSource.readHomeCity()` → `City?`: `getString(PreferenceKey.homeCity)` → `HomeCityDto.fromJson(jsonDecode(raw)).toEntity()`; missing → `null`; unparseable → `null` + a warning through `AppLogger` (same policy as the other settings).
- `SettingsRepositoryImpl.getHomeCity()` → `guardResult(() async => _local.readHomeCity())`.

**Drift:** no schema change (v1 `cached_weather` as is). Dates are stored as ISO-8601 text (existing build option). **SharedPreferences:** reads `homeCity` only; no new key.

**Cache rules:** D1 cache first then network, stale after 10 min (`WeatherBundle.staleAfter`); D7 key = rounded lat/lon. For GPS, the snapshot's `City` is the reverse-geocoded name with the **device** coordinates, so the next launch's lookup by device coordinates hits the same row, and the cached city name is reused without a geocoding call (§8 step 4).

## 8. State management

**`WeatherBloc`** (§10, `features/weather/presentation/bloc/weather_bloc.dart`, `@injectable`).

Constructor (use cases only): `ResolveWeatherLocation`, `GetCachedWeather`, `GetCityFromCoordinates`, `FetchWeather`, `RequestLocationPermission`, `SetHomeCity`, `OpenAppSettings`, `OpenLocationSettings`, `Clock` (for the state's `now`; Open question 12).

Events (`weather_event.dart`, freezed sealed):

| Event | Transformer | Used by |
|---|---|---|
| `WeatherEvent.requested()` → `WeatherRequested` | `restartable()` | first load, Retry, after a location change |
| `WeatherEvent.refreshed()` → `WeatherRefreshed` | `droppable()` (§10) | pull to refresh |
| `WeatherEvent.locationAccessRequested()` | `droppable()` | "Enable location" |
| `WeatherEvent.homeCityPicked(City city)` | sequential (default) | Search in pick mode returned a city |
| `WeatherEvent.appSettingsRequested()` / `.locationSettingsRequested()` | default | sheet buttons |

The last four are **new vs §10** (Open question 7).

States (`weather_state.dart`, freezed sealed):
- `WeatherState.initial()`
- `WeatherState.loading()`
- `WeatherState.loaded({required WeatherBundle bundle, required DateTime now, @Default(false) bool isRefreshing, Failure? refreshFailure})`
- `WeatherState.noLocation({@Default(false) bool isRequesting, Failure? blockedBy})`
- `WeatherState.error(Failure failure)`

The Bloc keeps the last loaded `City` in a private field for refreshes. All `Result`s and `LocationSource`s are read with exhaustive `switch`es; no `try/catch`.

**Load pipeline** (`_load({required bool showCache})`, shared by `requested` and `refreshed`):
1. `ResolveWeatherLocation()`.
2. `.none()` → emit `noLocation()`; stop.
3. `.homeCity(city)` → `cached = GetCachedWeather(Coordinates(city.lat, city.lon))`; `target = city`.
4. `.device(c)` → `cached = GetCachedWeather(c)`; `target = cached?.city.copyWith(lat: c.lat, lon: c.lon)` (reuse the cached name; no geocoding call) or else `GetCityFromCoordinates(c)` → `Success(g)` → `g.copyWith(lat: c.lat, lon: c.lon)`; `Err(f)` → emit `error(f)` (or keep the content on refresh with `refreshFailure: f`); stop.
5. If `showCache` and `cached != null`: emit `loaded(cached, isRefreshing: true)`. `Err(CacheFailure)` from the cache counts as a miss.
6. `FetchWeather(target)` → `Success(b)` → `loaded(b)`; `Err(f)` → with something on screen (cache or previous content): `loaded(thatBundle, refreshFailure: f)`; otherwise `error(f)`.

**Emission sequences** (each one a `bloc_test`):

| Trigger | Situation | Emits |
|---|---|---|
| `requested` | no source | `[loading, noLocation()]` |
| | home city, no cache, fetch ok | `[loading, loaded(fresh)]` |
| | home city, cache, fetch ok | `[loading, loaded(cached, isRefreshing: true), loaded(fresh)]` |
| | home city, cache, fetch `Err(f)` | `[loading, loaded(cached, isRefreshing: true), loaded(cached, refreshFailure: f)]` |
| | home city, no cache, fetch `Err(f)` | `[loading, error(f)]` |
| | cache read `Err(CacheFailure)`, fetch ok | `[loading, loaded(fresh)]` |
| | device, cache hit | no `GetCityFromCoordinates` call; `[loading, loaded(cached, isRefreshing: true), loaded(fresh)]`; fetch uses the device coordinates |
| | device, no cache, geocoding ok, fetch ok | `[loading, loaded(fresh)]` |
| | device, no cache, geocoding `Err(f)` | `[loading, error(f)]`; no fetch |
| `refreshed` | from `loaded(b)`, fetch ok | `[loaded(b, isRefreshing: true), loaded(fresh)]` |
| | from `loaded(b)`, fetch `Err(NetworkFailure)` | `[loaded(b, isRefreshing: true), loaded(b′, refreshFailure: NetworkFailure)]` where `b′` is `b` re-assembled with the current `now` (so stale updates) |
| | from `loaded(b)`, source now `none` | `[loaded(b, isRefreshing: true), noLocation()]` |
| | while a refresh runs | dropped |
| | from any other state | `[]` |
| `locationAccessRequested` | from `noLocation`, granted | `[noLocation(isRequesting: true), loading, …]` (then the `requested` pipeline) |
| | `Err(LocationPermissionDeniedFailure)` | `[noLocation(isRequesting: true), noLocation()]` |
| | `Err(LocationPermanentlyDeniedFailure)` / `Err(LocationServiceDisabledFailure)` | `[noLocation(isRequesting: true), noLocation(blockedBy: f)]` (repeats re-open the sheet) |
| | any other `Err` | `[noLocation(isRequesting: true), noLocation()]` |
| | not in `noLocation` | `[]` |
| `homeCityPicked(city)` | `SetHomeCity` (any result) | then the `requested` pipeline: `[loading, …]` |
| `appSettingsRequested` / `locationSettingsRequested` | calls the use case, ignores the result | `[]` |

Units and language are **not** Bloc concerns: `WeatherView` reads `AppSettingsCubit` (units) and `context.l10n`; switching them emits nothing here (D2, D3).

**Page listeners** (`_HomeView`): a `BlocListener` with `listenWhen` on the `refreshFailure` transition → `showAppSnackBar` (NetworkFailure → `noConnectionShowingSaved`, else `FailureCopy` title); one on `noLocation.blockedBy` becoming non-null → `showLocationAccessSheet` → exhaustive `switch` on `ErrorAction?` → `appSettingsRequested` / `locationSettingsRequested` / `_pickHomeCity()` / nothing. `_pickHomeCity()`: `final city = await context.router.push<City>(SearchRoute(purpose: SearchPurpose.pickHomeCity)); if (city != null && mounted) bloc.add(WeatherEvent.homeCityPicked(city));`. The `RefreshIndicator`'s future completes on the first state after `refreshed` with `isRefreshing == false` (or a non-`loaded` state).

**No other Bloc.** `AppSettingsCubit` is read, not changed. `ConnectivityCubit` is deferred (Open question 2).

## 9. Navigation

- `AppRouter.routes` becomes:
  - `OnboardingRoute` `/onboarding` (unchanged)
  - `MainShellRoute` `/` (initial, `OnboardingGuard`) with children `HomeRoute` `home` (initial), `FavoritesRoute` `favorites`, `SettingsRoute` `settings`
  - `SearchRoute` `/search` (unchanged)
  - **new** `DayDetailRoute` `/city/day`: `DayDetailPage({required DailyForecast day, required City city, required Duration utcOffset, Key? key})`. Non-serializable (no deep link). `city` gives F5 its subtitle; `utcOffset` lets it show slot times in city time (D4). Adding `city` and `utcOffset` beyond `day` is a contract choice for F5 (Open question 3).
- Entry: the shell's default tab, after `OnboardingGuard`.
- Exits: search icon → `SearchRoute()`; empty state / sheet "Search a city" → `push<City>(SearchRoute(purpose: pickHomeCity))`; error "Search again" → `SearchRoute()`; 5-day row → `DayDetailRoute`. Tab switches go through `AutoTabsRouter.setActiveIndex`.
- `app_router.gr.dart` regenerated and committed. Only `context.router` / `AutoTabsRouter` APIs; no `Navigator.push`.

## 10. Copy and localization

Existing keys used: `tabHome`, `tabFavorites`, `tabSettings`, `next24Hours`, `fiveDayForecast`, `details`, `humidity`, `wind`, `pressure`, `visibility`, `cloudCover`, `sunrise`, `sunset`, `airQuality`, `now`, `today`, `updatedAgo`, `retry`, `searchHint` (search tooltip, Open question 22), `searchCity`, `searchAgain`, `loading`, every `cond*` key, and every `error*` key through `FailureCopy`.

New keys (all **new**; Hindi drafts "needs native review" unless DESIGN.md gives them):

| Key | EN | HI |
|---|---|---|
| `homeNoLocationTitle` | Where should we look? | हम कहाँ का मौसम देखें? *(needs native review)* |
| `homeNoLocationBody` | Turn on location or pick a city to see the forecast. | पूर्वानुमान देखने के लिए लोकेशन चालू करें या कोई शहर चुनें। *(needs native review)* |
| `enableLocation` | Enable location | लोकेशन चालू करें *(needs native review)* |
| `noConnectionShowingSaved` | No connection. Showing saved weather | इंटरनेट कनेक्शन नहीं है। सहेजा गया मौसम दिख रहा है *(needs native review)* |
| `updatedJustNow` | Updated just now | अभी-अभी अपडेट हुआ *(needs native review)* |
| `updatedHoursAgo` | Updated {hours} h ago | {hours} घंटे पहले अपडेट हुआ *(needs native review)* |
| `updatedDaysAgo` | `{days, plural, =1{Updated 1 day ago} other{Updated {days} days ago}}` | `{days} दिन पहले अपडेट हुआ` *(needs native review)* |
| `heroCaption` | {country} · {date} | {country} · {date} |
| `feelsLikeHighLow` | Feels like {feelsLike} · H {high} · L {low} | महसूस होता है {feelsLike} · अधिकतम {high} · न्यूनतम {low} |
| `heroSemanticLabel` | {city}, {temp} degrees, {condition}, feels like {feelsLike}, high {high}, low {low} | {city}, {temp} डिग्री, {condition}, महसूस होता है {feelsLike}, अधिकतम {high}, न्यूनतम {low} *(needs native review)* |
| `hourlySemanticLabel` | {time}, {temp} degrees, {condition} | {time}, {temp} डिग्री, {condition} *(needs native review)* |
| `hourlySemanticLabelWithRain` | {time}, {temp} degrees, {condition}, {percent} percent chance of rain | {time}, {temp} डिग्री, {condition}, बारिश की संभावना {percent} प्रतिशत *(needs native review)* |
| `dailySemanticLabel` | {day}, high {high}, low {low}, {condition}, opens details | {day}, अधिकतम {high}, न्यूनतम {low}, {condition}, विवरण खोलें *(needs native review)* |
| `aqiSemanticLabel` | Air quality {aqi} of 5, {label} | वायु गुणवत्ता 5 में से {aqi}, {label} *(needs native review)* |
| `aqiGood` / `aqiFair` / `aqiModerate` / `aqiPoor` / `aqiVeryPoor` | Good / Fair / Moderate / Poor / Very poor | अच्छा / ठीक / मध्यम / खराब / बहुत खराब (DESIGN.md §3.3) |
| `pollutantPm25` / `pollutantPm10` / `pollutantO3` / `pollutantNo2` | PM2.5 / PM10 / O₃ / NO₂ | same |
| `unitMicrogramsPerCubicMetre` | µg/m³ | µg/m³ |
| `windSemanticLabel` | `Wind {speed} {units, select, imperial{miles per hour} other{kilometres per hour}} from {direction}` | `हवा {speed} {units, select, imperial{मील प्रति घंटा} other{किलोमीटर प्रति घंटा}} {direction} से` *(needs native review)* |
| `compassShort` | `{direction, select, n{N} ne{NE} e{E} se{SE} s{S} sw{SW} w{W} other{NW}}` | `{direction, select, n{उ} ne{उपू} e{पू} se{दपू} s{द} sw{दप} w{प} other{उप}}` *(needs native review)* |
| `compassLong` | `{direction, select, n{north} ne{north-east} e{east} se{south-east} s{south} sw{south-west} w{west} other{north-west}}` | `{direction, select, n{उत्तर} ne{उत्तर-पूर्व} e{पूर्व} se{दक्षिण-पूर्व} s{दक्षिण} sw{दक्षिण-पश्चिम} w{पश्चिम} other{उत्तर-पश्चिम}}` *(needs native review)* |
| `sunriseSunsetSemanticLabel` | Sunrise {sunrise}, sunset {sunset} | सूर्योदय {sunrise}, सूर्यास्त {sunset} |
| `degreesValue` | {value}° | {value}° |
| `percentValue` | {value}% | {value}% |
| `unitCelsius` / `unitFahrenheit` | °C / °F | °C / °F |
| `unitKmh` / `unitMph` | km/h / mph | किमी/घंटा / मील/घंटा *(needs native review)* |
| `unitHpa` / `unitInHg` | hPa / inHg | hPa / inHg |
| `unitKm` / `unitMi` | km / mi | किमी / मील *(needs native review)* |
| `valueWithUnit` | {value} {unit} | {value} {unit} |

- `feelsLike` and `highLow` stay (F5 uses `highLow`). `offlineBanner` is unused until Phase 8.
- Each new key gets an `@key` description (and placeholder types) in `app_en.arb`; `arb_test.dart` must still pass. Run `flutter gen-l10n` and commit the generated files.
- Condition labels follow D3 through `ConditionLabel.of(code, l10n)` (exhaustive over code ranges): 2xx `condThunderstorm`; 3xx `condDrizzle`; 500, 501, 511, 520, 521 `condRain`; 502–504, 522, 531 `condHeavyRain`; other 5xx `condRain`; 6xx `condSnow`; 701 `condMist`; 711 `condSmoke`; 721 `condHaze`; 731, 751, 761, 762 `condDust`; 741 `condFog`; 771, 781 → Open question 23; 800 `condClear`; 801–802 `condPartlyCloudy`; 803–804 `condCloudy`; unknown → `condCloudy`.
- Formatting (DESIGN.md §8.4): temperatures rounded (`-0` shown as `0`), unit symbol only in the hero; times `HH:mm` (`DateFormat.Hm(locale)`) in city time (D4); weekdays `DateFormat.E(locale)`, "Today" for the current city date; hero date `DateFormat.MMMEd(locale)`; numbers through `NumberFormat` for the locale. Sentence case, no exclamation marks.

## 11. Accessibility

- **Merged labels** (DESIGN.md §7): hero = one `Semantics(label: heroSemanticLabel)` with children excluded ("Pune, 28 degrees, partly cloudy, feels like 30, high 31, low 21"; values follow the chosen units). Hourly tile = `hourlySemanticLabel` / `…WithRain` ("18:00, 27 degrees, partly cloudy, 20 percent chance of rain"; "Now" for the first tile). Daily row = `dailySemanticLabel`, `button: true`. AQI = `aqiSemanticLabel` ("Air quality 3 of 5, moderate"). Wind tile = `windSemanticLabel` ("Wind 12 kilometres per hour from north-west"). Sunrise/sunset tile = `sunriseSunsetSemanticLabel`. Other detail tiles = `MergeSemantics` of label + value.
- Weather SVGs use `excludeFromSemantics: true` everywhere in F3 (a condition label is always in the merged label). The sun arc, range bar, AQI scale and wind arrow are decorative.
- Section headers are `SectionHeader` (`header: true`). The empty state and error titles are headers (existing widgets).
- **Tap targets:** search `AppIconButton` 48 × 48 with tooltip; daily rows ≥ 56 high, full width; nav destinations from the Material themes.
- **Contrast:** hero text `onContainer` (≥ 10:1) / `onContainerMuted` (≥ 4.5:1); rain caption `colors.rain` (≥ 4.5:1 on `surface` and `primary-container`); stale pill per Open question 15; AQI text uses `aqi.foregroundFor`.
- **Text scale:** 1.0 baseline; at 1.3 hourly tiles grow in height (strip height = tallest tile, never clipped); at 1.6 the details grid is one column and the hero icon moves below the temperature; at 2.0 nothing overflows on 390 × 844 or 320 × 568 (artboard `HomeLargeText`). Long city names wrap to 2 lines then ellipsis.
- **Reduce motion:** `MediaQuery.disableAnimations` → hero tint change and any `AnimatedSwitcher` use `AppDurations.resolve` (zero); `AppLoader` already switches to a still effect.
- **Traversal order:** hero → hourly → AQI → details → 5-day → footer; on expanded, left pane then right pane (`FocusTraversalGroup` per pane, `OrderedTraversalPolicy` if needed).
- Snackbars are announced by the framework; the empty-state/sheet flow reuses F2's accessible sheet.

## 12. Decisions that apply

- **D1:** `GetCachedWeather` before `FetchWeather`; the cached bundle is emitted first; stale = older than 10 min (`WeatherBundle.staleAfter`). A fetch always follows a cache hit (Open question 24).
- **D2:** `ApiKeyInterceptor` sends `units=metric`; all conversion is in `UnitFormatter`; a units change re-renders only.
- **D3:** no `lang`; condition text from `ConditionLabel` (ARB); weekday/date text from `intl` for the app locale; a language change re-renders only. The cache is locale-free.
- **D4:** every time (hourly, sunrise/sunset, weekday, "Today", the hero date) is `utc + current.timezoneOffset`, never the device zone. `DateFormatter` is the only place this shift happens.
- **D5:** daily rows come only from `AggregateDailyForecast` over the 3-hour slots (100 % tested).
- **D6:** not applicable (no favourites UI on Home).
- **D7:** `weatherCacheKey` rounds to 2 decimals; GPS jitter reuses one row.
- **CLAUDE.md "Dependency rule":** weather domain imports location and settings **domain** only (`City`, `Coordinates`, use cases); weather data has its own `WeatherCityDto`; core imports no feature (so `Units` moves or the formatter takes a core type, Open question 25).
- **"Data chain":** `WeatherApi` / `GeocodingApi` → remote data sources (`guardRequest`) → repository impls (`guardResult`) → `Result`. No DTO or exception above the repository.
- **"Blocs depend on use cases only":** `WeatherBloc` takes use cases (plus `Clock`, Open question 12). No `try/catch` in the Bloc or widgets; exhaustive switches over `Result`, `Failure`, `LocationSource`, `ErrorAction`, `WeatherState`.
- **"No raw values in widgets"** and **"Condition tint only in the hero, Day summary, favourite wells, onboarding illustration":** in F3 the tint appears only in `WeatherHeroCard`.
- **"Loading = Skeletonizer with placeholder data"**: `AppLoader` + `WeatherBundle.placeholder()`.
- **"Layout branches on width, never Platform"**: `LayoutBuilder` + `AppBreakpoints` in `WeatherView` and `AdaptiveScaffold`.
- **"Device access only through abstractions"**: GPS via `LocationService` → `LocationRepository` → `GetCurrentPosition`.
- **"Flavor-only behaviour on `AppConfig.flavor`"**: the 401 dev hint comes from `AppErrorView`'s existing flavor check.
- **"Weather icons via `WeatherIconMapper` and flutter_gen"**: no string asset paths.

## 13. Edge cases and errors

**Failure → UI (DESIGN.md §8.3, through `FailureCopy`):**

| Failure | No content on screen | Content on screen (refresh) |
|---|---|---|
| `NetworkFailure` | `AppErrorView` "You're offline" + Retry | keep content, snackbar "No connection. Showing saved weather" |
| `UnauthorizedFailure` | "Weather service unavailable" + Retry (+ dev hint) | keep content, snackbar "Weather service unavailable" |
| `RateLimitFailure` | "Too many requests" + Retry | keep content, snackbar "Too many requests" |
| `ServerFailure` / `UnknownFailure` / `CacheFailure` | "Something went wrong" + Retry | keep content, snackbar "Something went wrong" |
| `NotFoundFailure` (reverse geocoding) | "City not found" + "Search again" → Search (browse) | keep content, snackbar "City not found" |
| Location failures, no home city | `noLocation` empty state (not `AppErrorView`) | `noLocation` |
| `LocationPermanentlyDenied` / `ServiceDisabled` after "Enable location" | location-access sheet | — |

**Odd inputs and situations:**

| Case | Behaviour |
|---|---|
| GPS jitter between launches | Same D7 key → cache hit, cached city name reused, no geocoding call |
| User moved > ~1 km | New key → cache miss → skeleton → geocoding + fetch |
| GPS fix slow (up to 15 s) | Skeleton until the fix; cache lookup needs coordinates (Open question 26) |
| GPS fix times out with no last-known position | `UnknownFailure` → falls back to home city, else `noLocation` |
| Permission granted but services off, home city saved | Home city |
| Reverse geocoding returns `[]` (sea, remote area) and no cache | `error(NotFoundFailure)` |
| Reverse geocoding offline, cache exists | Cached city name, cached data, then `refreshFailure: NetworkFailure` |
| Air pollution call fails, weather OK | `airQuality: null`, AQI card hidden, no error |
| Forecast and current both fail | The current call's failure is shown |
| Cached payload days old | Current conditions shown as stale; past slots dropped; hourly strip / 5-day list hidden when empty (Open question 16) |
| Late evening: today has 1 slot left | "Today" row from that slot plus the current temp; 5 rows total; last row may be partial |
| After local midnight before the first slot | No "Today" row if no slot falls on today; first row is tomorrow's weekday; hero H/L falls back to `current.tempMax/Min` |
| Negative / half-hour offsets (e.g. −03:30, +05:45) | Grouping and times use the exact `Duration`; tested |
| `visibility` missing | Visibility tile hidden, the grid reflows (Open question 16) |
| `wind.deg` missing | 0 (north); `pop` missing → 0 |
| Temperature −0.4 °C | "0°", never "-0°" |
| AQI outside 1–5 from the API | Mapping clamps to 1–5 and logs (`AqiColors.backgroundFor` throws otherwise) |
| Empty `weather[]` in a payload | `ServerException` → `ServerFailure` (fetch) / `CacheFailure` (cache) |
| Corrupt cache row | `CacheFailure` → treated as a miss; the next fetch overwrites it |
| Cache write fails after a fetch | Fresh data shown; warning logged |
| Units / language switched while loading | View re-renders; no request (D2, D3) |
| Double pull-to-refresh | Second one dropped |
| Retry tapped repeatedly | `restartable()`: the newest request wins |
| "Enable location" tapped twice | Second tap dropped while `isRequesting` |
| Search popped with `null` | Nothing changes |
| Home city saved by F2 but write had failed | In-memory value used this session; next launch may show `noLocation` |
| Tablet rotation | Re-layout by width; state kept (Bloc above `LayoutBuilder`) |

## 14. Testing requirements

**Unit, domain (100 %)**
- `ConditionGroup.fromCode`: every range boundary (199, 200, 232, 299, 300, 321, 499, 500, 531, 600, 622, 701, 781, 799, 800, 801, 804, 805).
- `AggregateDailyForecast`: empty → `[]`; 40 slots over 6 local days → 5 days; local-midnight boundary with +05:30, −08:00, +05:45 and 0 offsets; days before today dropped; partial today with one slot; `currentTemp` folded into today only; min/max; dominant by frequency; tie by severity; tie by code within a group; `isDay: true`; `pop` = max; unsorted input; `isToday` true only for the local today.
- `WeatherBundle.assemble`: hourly filter (> now), sort, cap 8; `isStale` at 9:59, 10:00 (false), 10:00.001 (true); `todayHighLow` both branches; `placeholder()` builds.
- `GetCachedWeather` (null, hit, `Err`), `FetchWeather` (ok, `Err`), `ResolveWeatherLocation` (device; each location failure → home city; no home city → none; `GetHomeCity` `Err` → none), `GetCurrentPosition`, `GetCityFromCoordinates`, `GetHomeCity` (forwarding).
- Entities: equality and the `DailyForecast.pop` getter.

**Unit, data (≥ 90 %)**
- DTOs `fromJson` from fixtures `test/fixtures/current_weather.json`, `forecast.json`, `air_pollution.json`, `reverse_geocoding.json`, `reverse_geocoding_empty.json`, plus variants with missing `visibility`, `wind.deg`, `pop`, `state`; `WeatherPayloadDto` / `WeatherCityDto` round trips.
- Mappers: unix → UTC, `timezone` → `Duration`, `d`/`n` → `isDay`, AQI clamp, empty `weather[]` → `ServerException`.
- `weatherCacheKey`: rounding, jitter → same key, negative coordinates, `-0.00` → `0.00`.
- `WeatherRemoteDataSource` and `GeocodingRemoteDataSource` with `http_mock_adapter` on the **real** `createDio` chain (zero retry delays): paths, `lat`/`lon`, `appid`, `units=metric`, no `lang`, `limit=1`; 401 / 404 / 429 / 500 / connection error → the typed exceptions; reverse `[]` → `NotFoundException`.
- `WeatherLocalDataSource` on `NativeDatabase.memory()`: read miss, write + read, overwrite same key, a Drift error → `CacheException`.
- `WeatherRepositoryImpl` (mocked sources, fake `Clock`): cache hit / miss / corrupt row; fetch ok writes the row with `clock.now()`; air failure → `null` and a warning; current-vs-forecast failure priority; cache write failure still `Success`.
- `GeocodingRepositoryImpl`, `LocationRepositoryImpl.getCurrentPosition`, `SettingsLocalDataSource.readHomeCity` (missing, valid, unparseable + warning), `SettingsRepositoryImpl.getHomeCity`.

**Unit, core**
- `UnitFormatter` (metric/imperial for temperature incl. −0, wind m/s → km/h and mph, pressure hPa → inHg 2 dp, visibility m → km/mi with 1 dp under 10, percent), `DateFormatter` (offset shift, `HH:mm`, weekday, "Today", en and hi), `ConditionLabel` (every row of §10's table), `ConditionTintMapper` (every group, clear day/night), `CompassDirection.fromDegrees` (0, 22.4, 22.5, 337.5, 359, 360), `SystemClock` returns UTC.

**Bloc (≥ 90 %):** one `bloc_test` per row of §8's table, named by behaviour, e.g. `'emits [loading, loaded(cached, refreshing), loaded(fresh)] when a cache exists and the fetch succeeds'`, `'reuses the cached city name and skips reverse geocoding for a device location'`, `'drops a second refresh while one is running'`, `'emits noLocation with blockedBy when location services are off'`, `'saves the picked home city and loads it'`. Plus: `restartable` for `requested`, no emission on units/locale changes.

**Widget**
- `HomePage` / `_HomeView` with `MockBloc<WeatherEvent, WeatherState>` and a mock `StackRouter`: each state renders the right widget; retry/search/enable-location/search-a-city dispatch the right events or pushes; push result `City` → `homeCityPicked`, `null` → nothing; snackbar once per failed refresh (Network vs other copy); sheet opens on `blockedBy` and maps its `ErrorAction`s; search icon pushes `SearchRoute()`; day tap pushes `DayDetailRoute` with the tapped day.
- `WeatherView`: compact / 700 / 1194 widths (two panes only at ≥ 840, content ≤ 640 on medium); metric vs imperial strings; en vs hi; stale vs fresh; sections hidden when empty; text scale 1.3 (hourly height grows), 1.6 (one-column grid, hero icon below), 2.0 on 390 × 844 and 320 × 568 with no overflow; dark theme; `disableAnimations`.
- Semantics: hero, hourly, daily (`button`), AQI, wind and sunrise/sunset labels exactly as §11; SVGs excluded.
- Individual widgets: `HourlyTile` (rain hidden < 10 %, "Now" style), `DailyForecastRow` (range bar geometry for edge cases min == max and overall min == max), `AirQualityCard` (1–5), `LastUpdatedLabel` (just now / min / h / days, stale colour), `SunriseSunsetTile` (night hides the dot).
- `AdaptiveScaffold` / `MainShellPage`: bar on compact, rail on medium, extended rail ≥ 1200, tab switching, Home is the initial tab.
- Router: `app_router_test.dart` updated (children of `/`, `/city/day`); guard flow still lands on the shell's Home tab.
- `injection_test.dart`: `WeatherBloc`, all new use cases, `WeatherRepository`, `GeocodingRepository`, `WeatherApi`, `GeocodingApi`, data sources and `Clock` resolve.

**Golden (alchemist, DESIGN.md §9; file names unique across the suite):** `WeatherHeroCard`* (clear-day, clear-night, rain, thunder, atmosphere) light + dark, phone + tablet, text scale 1.0 + 2.0; `HourlyTile` light + dark; `DailyForecastRow`* light + dark, 1.0 + 2.0; `DetailTile` light + dark; `AirQualityCard` (AQI 1, 3, 5) light + dark. The existing `AppErrorView`, `EmptyStateView`, `OfflineBanner`, `OptionSheet` goldens must not change (no `--update-goldens` for them).

**Integration:** none in F3; `first launch → … → Home` is Phase 9 (§14).

**Coverage:** domain 100 %, data and Bloc ≥ 90 %, overall ≥ 80 % (`very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`).

## 15. Definition of done

- [x] AC-1.1–1.10: Home renders hero, hourly, AQI, details, 5-day and footer from GPS weather, in both unit systems and both languages, with no refetch on units/language change
- [x] AC-2.1–2.2: home-city fallback, GPS wins when available
- [x] AC-3.1–3.4: "Where should we look?" empty state, "Enable location" flow with the shared sheet, "Search a city" saves and loads the home city
- [x] AC-4.1–4.5: cache first then network, D7 key, skeleton with placeholder data, metric only, no `lang`
- [x] AC-5.1–5.2: stale pill and footer at > 10 min; not stale at exactly 10 min
- [x] AC-6.1–6.4: pull to refresh (droppable), offline snackbar, other-failure snackbar, content kept
- [x] AC-7.1–7.3: error views with §8.3 copy, Retry, "Search again"
- [x] AC-8.1–8.3: search action, Day detail push with typed argument, `context.router` only
- [x] AC-9.1–9.3: shell with bar/rail, compact/medium/expanded layouts, tokens only in light and dark
- [x] Weather domain (entities, `WeatherRepository`, 4 use cases), data (`WeatherApi`, DTOs, mappers, data sources, cache key, repository impl), `GeocodingApi.reverse` + `GeocodingRepository` + `GetCityFromCoordinates`, `GetCurrentPosition`, `GetHomeCity`, `Clock` added; `.gitkeep` removed from folders that now hold files
- [x] `WeatherBloc` with every §8 sequence covered by `bloc_test`
- [x] Core `UnitFormatter`, `DateFormatter`, `ConditionLabel`, `ConditionTintMapper`, `CompassDirection` with unit tests
- [x] ARB: every §10 key in en + hi (Hindi drafts flagged), `flutter gen-l10n` run, generated files committed
- [x] Goldens from §14 generated (intended new visuals) and existing goldens unchanged
- [x] `dart run build_runner build --delete-conflicting-outputs` produces no diff (freezed, json_serializable, retrofit, injectable, auto_route, flutter_gen)
- [x] `dart format --set-exit-if-changed lib test integration_test` passes
- [x] `flutter analyze`: 0 issues
- [x] `very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random` passes; domain 100 %, data and Bloc ≥ 90 %
- [x] `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json` builds
- [ ] Manual check on a device: GPS path, home-city path, airplane mode with and without cache
- [x] `project-overview.md` (§8 entities, §9 use cases, §10 events, §11 geocoding/cache), `CLAUDE.md` (aggregator name) and `DESIGN.md` (§8.2 keys, any accepted default below) updated for what the user approves

## 16. Open questions

1. **[blocking] The main shell doesn't exist, but Home is a tab inside it.** `MainShellPage` is a blank `Scaffold`, and Phase 4's shell slice (`AdaptiveScaffold`, `AutoTabsRouter`, `/home` `/favorites` `/settings`) was never built; CLAUDE.md says to build one phase at a time. *Default assumed:* F3 builds the minimal shell slice (the F1 precedent of pulling Phase 4 pieces forward): `AdaptiveScaffold` per DESIGN.md §5.1, the three tab routes, and blank `FavoritesPage` / `SettingsPage` placeholders that F7 / F8 fill in place. The alternative is to build the Phase 4 shell slice first as its own change and start F3 after it. Needs a go-ahead either way.
   **Answer (user):** build the minimal shell in F3 (default confirmed).
2. **[non-blocking] Offline banner: F3 vs Phase 8.** Overview F3 says "cached data with an offline banner", DESIGN.md §6.4 draws it, but F9 makes the banner app-wide through `ConnectivityCubit`, and §15 puts the offline banner in Phase 8. *Default:* defer `ConnectivityCubit` and the shell banner to Phase 8. F3's offline behaviour is the cached content, the stale label, the "No connection" snackbar and the offline error view. If the banner is wanted now, F3 adds `ConnectivityCubit` (needs a home: `lib/app/cubit/`? and either a `WatchConnectivity` use case or a documented exception to "Blocs depend on use cases only", since `NetworkInfo` is a core abstraction, not a use case).
3. **[non-blocking] Day detail doesn't exist yet (F5), but 5-day rows navigate to it.** *Default:* the F2 precedent: register `DayDetailRoute` at `/city/day` with a blank placeholder page. Its arguments are `day` (`DailyForecast`, CLAUDE.md), **plus** `city` (for the "Tuesday · Pune" subtitle in DESIGN.md §6.6) and `utcOffset` (F5 must show slot times in city time, D4, and `DailyForecast` doesn't carry the offset). F5 may revise the contract; the alternative is to add `utcOffset` to `DailyForecast`.
4. **[non-blocking] Where D5's aggregation and bundle assembly live.** §9 lists `AggregateDailyForecast` as a use case, CLAUDE.md and D5 call it `ForecastAggregator`, and §8 has no raw "as fetched" type, but the cache stores the API payload, which must be re-assembled against the current time (stale flag, past slots). *Default:* one class, `AggregateDailyForecast` (use-case naming, §9), is D5's aggregator; the repository returns a new `WeatherSnapshot` (as fetched); `GetCachedWeather` / `FetchWeather` assemble `WeatherBundle` with `WeatherBundle.assemble`. Update CLAUDE.md / D5 wording to "`AggregateDailyForecast` (the forecast aggregator)", and add `WeatherSnapshot` to §8.
5. **[non-blocking] Entity fields beyond §8.** Night icons and the clear-night tint need day/night per condition, and "Today" needs to be known per day. *Default:* add `isDay` to `WeatherCondition` (from the API's `d`/`n` icon suffix and `sys.pod`) and `isToday` to `DailyForecast` (set by the aggregator). Alternative: compute `isDay` from sunrise/sunset (only possible for today) and "Today" in presentation from a clock.
6. **[non-blocking] Location-source logic as a use case not in §9.** "GPS if granted, else home city, else empty state" is business logic, which CLAUDE.md wants in the domain at 100 %. *Default:* new `ResolveWeatherLocation` use case returning a new sealed `LocationSource` (`device` / `homeCity` / `none`), built from `GetCurrentPosition` and `GetHomeCity` (a use case composing use cases). Alternative: the Bloc calls the two use cases itself.
7. **[non-blocking] `WeatherBloc` events beyond §10.** The empty state's "Enable location" / "Search a city" and the sheet's settings buttons need use cases, and widgets can't call them. §10 lists only `WeatherRequested` / `WeatherRefreshed`, and CLAUDE.md forbids new Blocs without asking. *Default:* add `locationAccessRequested`, `homeCityPicked`, `appSettingsRequested` and `locationSettingsRequested` to `WeatherBloc` (Home only; F4's city target never sends them). The cleaner alternative is a Home-only `HomeLocationCubit` that owns these four actions and tells `WeatherBloc` to reload, which needs an addition to §10.
8. **[non-blocking] `CheckLocationPermission` (§9) isn't needed.** `LocationService.getCurrentPosition()` already checks services and permission and never prompts. *Default:* don't build `CheckLocationPermission` in F3; add it when a caller needs it (or drop it from §9).
9. **[non-blocking] Shared pieces that now live in the wrong place.** (a) `showLocationAccessSheet` is in `features/onboarding/presentation/widgets/`, and features may not import another feature's presentation. *Default:* move it to `lib/core/widgets/location_access_sheet.dart` unchanged (tests move with it). (b) `EmptyStateView`'s `StateViewAction` has no loading flag, but "Enable location" needs one (AC-3.2). *Default:* add an optional `isLoading` to `StateViewAction` (existing goldens unchanged).
10. **[non-blocking] What "Now" and "next 24 hours" mean.** DESIGN.md says 8 tiles with the first labelled "Now"; overview says the next 24 hours in 3-hour steps. The first forecast slot can be up to 3 h ahead, so labelling it "Now" would disagree with the hero. *Default:* tile 1 = "Now" from `CurrentWeather` (no rain chance; the current endpoint has no `pop`), tiles 2–8 = the first 7 future slots. `WeatherBundle.hourly` keeps 8 slots so F4/F5 can use them.
11. **[non-blocking] Hero "today's high and low".** `CurrentWeather.tempMin/tempMax` from `/weather` are the spread across the area right now, not the day's range, and would disagree with the "Today" row. *Default:* the hero uses the "Today" row's min/max (with the current temperature folded in, D5 rule 3) and falls back to `tempMin/tempMax` only when no slot falls on today.
12. **[non-blocking] A `Clock` abstraction.** Staleness, hourly filtering and "Updated X min ago" all need "now", and tests need it fixed; the stack has no clock package. *Default:* `Clock` (interface) + `SystemClock` in `core/utils`, injected into the use cases, `WeatherRepositoryImpl` and `WeatherBloc` (the state carries `now`, so widgets stay pure). The Bloc taking a non-use-case dependency is a small exception to "Blocs depend on use cases only"; the alternative is a `GetCurrentTime` use case.
13. **[non-blocking] Snackbar for non-network refresh failures.** DESIGN.md only specifies the offline one. *Default:* show the failure's `FailureCopy` title ("Too many requests", …) and keep the content.
14. **[non-blocking] Air quality failure.** "Current + forecast + AQI in parallel" doesn't say whether an AQI failure fails the whole load. *Default:* AQI is optional: on failure `airQuality` is `null`, the card is hidden and the warning is logged; current and forecast are required.
15. **[non-blocking] Stale pill colours.** DESIGN.md §5.2 says "`warning`-on-container style", which isn't a defined token pair, and `warning` on every tint isn't contrast-checked. *Default:* a `surface` pill (`radius-full`) with `warning` text and a clock icon (≥ 4.5:1 per §3.1). Check against the `HomeOffline` artboard.
16. **[non-blocking] Missing data inside a payload.** *Default:* sections with no data are hidden rather than shown empty: no future slots → no hourly strip; no days → no 5-day list; no AQI → no card; no `visibility` → no visibility tile (the grid reflows). The alternative is an em dash placeholder value.
17. **[non-blocking] Cache growth.** `cached_weather` gets a row per rounded location and is never pruned. *Default:* no eviction in F3 (rows are a few KB); revisit with F8's "Clear cache" or by pruning rows older than 7 days.
18. **[non-blocking] Section order.** Overview F3 lists hero, hourly, 5-day, details, AQI; DESIGN.md §5.2 orders Hero → Hourly → AQI → Details → 5-day. *Default:* DESIGN.md (it is the UI source of truth and matches §7's traversal order).
19. **[non-blocking] Expanded layout scrolling.** DESIGN.md doesn't say whether the two panes scroll together. *Default:* one scroll view and one `RefreshIndicator` for both panes. Check against `HomeTablet`.
20. **[non-blocking] City names in Hindi.** Reverse geocoding returns `local_names.hi` for many places. *Default:* show `name` as returned in both languages (consistent with D3's locale-free cache, and Search results will be English too).
21. **[non-blocking] Artboards not checked.** `.claude/docs/design/screens/` doesn't exist, and this spec did not open the canvas. The project memory also mentions a `HomeLocationNeeded` artboard that DESIGN.md §6.11 doesn't list (it may show the `LocationPermissionDeniedFailure` error view instead of "Where should we look?"). *Default:* DESIGN.md §6.4 wins (`HomeNoLocation`, "Where should we look?"); compare the listed artboards before building and flag differences.
22. **[non-blocking] Search button tooltip.** DESIGN.md doesn't give one. *Default:* reuse `searchHint` ("Search for a city") rather than adding a key.
23. **[non-blocking] Condition codes with no ARB key.** 771 (squalls) and 781 (tornado) have no `cond*` key. *Default:* `condThunderstorm` for both (nearest storm label; the icon mapper already shows `mist` for 7xx). Alternative: add `condSquall` / `condTornado`. 511 (freezing rain) → `condRain`.
24. **[non-blocking] Fetch when the cache is still fresh.** D1 and CLAUDE.md say "cached data first, then fresh", but a cache under 10 minutes old is as new as the API's own update cycle. *Default:* always fetch after showing the cache (simplest, matches CLAUDE.md). Alternative: skip the fetch on `requested` when the cache is fresh, saving quota (pull to refresh would still fetch).
25. **[non-blocking] `UnitFormatter` in core needs the unit type, which lives in the settings domain.** Core imports no feature today (overview §11). *Default:* move `Units` from `features/settings/domain/entities/units.dart` to `lib/core/utils/units.dart` (the stored names don't change, so saved settings still load) and update the imports in settings and `App`. This touches an F1 public type, hence the flag. Alternative: keep `Units` in settings and put `UnitFormatter` in a weather/presentation helper, which F7 (favourites temperatures) couldn't reuse.
26. **[non-blocking] Instant start with GPS.** The cache lookup needs coordinates, and a low-accuracy fix can take seconds, so a GPS user sees the skeleton briefly even with a cache (D1 "instant startup" only fully holds for the home city). *Default:* accept it. Alternative: add `getLastKnownPosition()` to `LocationService` and use it for the cache lookup before the fresh fix.
27. **[non-blocking] Relative time doesn't tick.** "Updated X min ago" and the stale flag are computed when a state is emitted; with the app left open (or resumed), they don't advance until the next refresh. *Default:* no timer and no lifecycle listener (the F2 precedent). Alternative: dispatch `WeatherRefreshed` on `AppLifecycleState.resumed` when the data is stale.
28. **[non-blocking] Time format.** DESIGN.md §8.4 says `HH:mm`, while §7's example reads "6 PM". *Default:* 24-hour `HH:mm` in both languages, read as written by screen readers.
29. **[non-blocking] New Hindi strings.** Every §10 row marked "needs native review" is a draft; the user reviews `app_hi.arb` before merge.

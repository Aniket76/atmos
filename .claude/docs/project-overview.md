# Weather App (Flutter Demo): Project Overview
 
> Companion to `tech-stack.md`. That file covers packages and tools. This file covers **everything else**: purpose, features, screens, flows, domain, data, flavors, structure and build phases.
> Status: v1 plan. Last updated 2026-12-02 (Phase 3 storage details in §11, `specs/phase-3-storage-services.md`).
 
---
 
## 1. Purpose
 
This is a production-grade weather app built on the OpenWeather free APIs. It also serves as a **reference template for all future Flutter projects**. Each feature is included because it demonstrates a reusable pattern, not because a weather app strictly needs it.
 
| Pattern the template must demonstrate | Where it lives |
|---|---|
| REST API + Retrofit + interceptors | Weather and geocoding calls |
| Offline-first (cache first, then network) | Home and City weather |
| Local database with migrations | Favorites, recent searches, weather cache |
| Device permissions and services | Location (Onboarding, Home) |
| Debounced search with cancellation | Search |
| Reactive streams from the database | Favorites list, favorite star |
| App-wide state | Theme, units, language, connectivity |
| Route guards and typed route arguments | Onboarding guard, Day detail |
| Flavors, environment config, crash reporting | dev and prod builds |
| Localization and accessibility | Every screen |
| Full test pyramid | Unit → Bloc → widget → golden → integration |
 
---
 
## 2. App identity
 
| Item | Value |
|---|---|
| Dart/Flutter package name | `weather_app` (imports use `package:weather_app/...`) |
| Android application ID | `com.aniketvishal.weather_app`, set in `android/app/build.gradle` |
| iOS bundle identifier | `com.aniketvishal.weatherApp`, set in the Xcode project |
 
---
 
## 3. Scope
 
**In scope (v1):** Android and iOS, light and dark themes, English and Hindi, phones in portrait plus an adaptive tablet layout, offline support, two flavors (dev and prod).
 
**Out of scope (v1):** login or accounts, a custom backend, push notifications, home-screen widgets, maps or radar, weather alerts, web and desktop.
 
---
 
## 4. Features
 
### F1. Splash and bootstrap
- The native splash stays visible while `bootstrap.dart`, in this order: holds the splash, loads the env, sets up Firebase for the flavor (reserved until the Firebase projects exist), registers DI with the saved preferences pre-loaded (this registers the Drift database, which opens lazily on its first query), initializes Talker and installs the global error handlers (`FlutterError.onError`, `PlatformDispatcher.instance.onError`), loads the saved settings, then calls `runApp`.
- Saved settings (theme, locale) load **before the first frame**, so the theme never flickers.
- The splash is removed, then the router decides the start screen: Onboarding on first launch, otherwise the main shell.
### F2. Onboarding and location permission (first launch only)
- One screen explains why location is needed, with two buttons: **"Use my location"** and **"Search a city instead"**.
- Permission granted: onboarding is marked complete and the user goes to the main shell. Home gets the GPS position itself (F3); onboarding takes no fix.
- Location services are checked before the prompt. If they are off, a bottom sheet offers to turn them on, with search as the fallback.
- Permission denied (can ask again): the screen goes back to idle with nothing shown, and the next tap asks again.
- "Search a city instead": opens Search in pick mode, which returns the picked `City`. Onboarding saves it as the **home city**, completes, and the user goes to the main shell.
- Permission permanently denied: a bottom sheet offers to open system settings, with search as the fallback.
- **Pattern:** auto_route `OnboardingGuard` using `redirectUntil`, so navigation continues to Home once onboarding is done.
### F3. Home (current location weather)
- **Hero:** city name, current temperature, condition (own SVG icon), "feels like", today's high and low.
- **Hourly strip:** the next 24 hours in 3-hour steps (from the 5-day forecast).
- **5-day list:** daily high, low and dominant condition. Tapping a day opens Day detail (F5).
- **Details grid:** humidity, wind speed and direction, pressure, visibility, cloud cover, sunrise and sunset (in the city's local time).
- **Air quality card:** AQI 1–5 with a label and the main pollutants.
- Pull to refresh, plus a "Last updated X min ago" label.
- **Offline:** cached data first, then the network (D1). Failed refreshes keep the cached data and show a snackbar. With no cache, a full error view with a retry button. The app-wide offline strip (F9, `ConnectivityCubit`) shows above it.
- **Location source:** GPS if permission is granted, otherwise the saved home city. If neither exists, an empty state with "Enable location" and "Search a city" buttons.
### F4. City weather (pushed)
- The same `WeatherView` as Home, but for any city opened from Search or Favorites.
- An app bar **star** to add or remove the city from favorites. It updates live by watching the database.
- **Pattern:** reusing one view with different inputs, and route arguments for the city.
### F5. Day detail (pushed)
- The day's 3-hour breakdown: time, temperature, condition, chance of rain, wind, humidity.
- Receives the `DailyForecast` entity, the `City` and the city's UTC offset as **typed route arguments** (`day`, `city`, `utcOffset`). No API call and no Bloc; units come from the app-wide `AppSettingsCubit`.
- **Pattern:** auto_route typed, non-serializable arguments.
### F6. Search
- A search field with a **debounce of about 400 ms** and **restartable** events, so older requests are cancelled when a new one starts.
- Results come from OpenWeather direct geocoding (at most 5): city, state, country code.
- An empty query shows **recent searches** (last 10, stored in Drift) with a "Clear all" option.
- Tapping a result or a recent saves it to recents, then opens City weather (F4). During onboarding or when changing the home city, it returns the picked city to the caller, which saves it as the home city. Pick mode also shows and saves recents.
- States: idle (recents), loading, results, no results, offline (a failed search shows a notice and the recents), error.
### F7. Favorites (tab)
- A list of saved cities, each showing its cached current temperature and condition. Pull to refresh updates all of them.
- **Capped at 10 favorites** to stay within the free-plan API quota.
- Swipe to delete with an **Undo** snackbar.
- **Drag to reorder.** The `sortOrder` column is added in a **Drift v1 → v2 migration**, so the template contains a real migration and its test.
- Tapping a city opens City weather. The empty state has a call to action to Search.
### F8. Settings (tab)
- **Units:** metric or imperial. Instant, with no refetch (D2).
- **Theme:** system, light or dark.
- **Language:** English or Hindi. Instant, with no refetch (D3).
- **Home city:** shows the current one; tap to change it (opens Search).
- **About:** version, build number, flavor, open-source licenses.
- **Developer section (dev flavor only):** Talker log viewer, "Force crash" (throws a test error through the global handlers to `CrashReporter`; Crashlytics records it once Firebase lands), "Clear cache" (deletes the weather cache only).
### F9. Cross-cutting
- **Connectivity:** a global `ConnectivityCubit` drives an app-wide offline banner.
- **Shared UI states:** `AppLoader` (skeletonizer), `AppErrorView` (message plus retry), `EmptyStateView`.
- **Flavor banner:** a "DEV" ribbon on dev builds.
- **Accessibility:** semantic labels on icons and values, text scaling up to 200%, contrast of at least 4.5:1, tap targets of at least 48dp.
- **Adaptive layout:** on tablets, a two-pane Home (hero and hourly on the left, details and daily on the right) and a navigation rail instead of bottom tabs.
---
 
## 5. Screens
 
| # | Screen | Type | Route |
|---|---|---|---|
| 1 | Splash | Native splash + bootstrap | — |
| 2 | Onboarding | Full screen, guarded | `/onboarding` |
| 3 | Main shell | Bottom tabs (rail on tablets) | `/` |
| 3a | Home | Tab | `/home` |
| 3b | Favorites | Tab | `/favorites` |
| 3c | Settings | Tab | `/settings` |
| 4 | Search | Pushed, full screen | `/search` |
| 5 | City weather | Pushed | `/city/:lat/:lon` (typed `City` argument; the path params are filled from it; no deep links in v1) |
| 6 | Day detail | Pushed | `/city/day` (typed `DailyForecast`, `City` and `Duration utcOffset` arguments; no deep links in v1) |
| 7 | Logs (dev only) | Pushed | `/dev/logs` |
 
That's **7 distinct screens plus 3 tabs**.
 
**Bottom sheets and dialogs:** location permission denied, units picker, theme picker, language picker, clear-recents confirmation.
 
### Navigation tree
 
```
Splash
 └─ [OnboardingGuard] ─ first launch ─→ Onboarding ──┬─→ (location granted) ──────────┐
                                                     └─→ Search (pick home city) ─────┤
                                                                                      ▼
Main shell (AutoTabsRouter) ←──────────────────────────────────────────────────────────┘
 ├─ Home ──────────┬─→ Search ──→ City weather ──→ Day detail
 │                 └─→ Day detail
 ├─ Favorites ─────────→ City weather ──→ Day detail
 └─ Settings ──────┬─→ Search (change home city)
                   └─→ Logs (dev only)
```
 
---
 
## 6. Key user flows
 
1. **First launch:** native splash → bootstrap → OnboardingGuard → Onboarding → (grant location **or** pick a city in Search) → Home.
2. **Returning launch:** splash → bootstrap → Home shows cached weather right away (marked stale if older than 10 min) → background refresh → fresh data.
3. **Search to favorite:** Home → Search → type (debounced) → select a result → City weather → tap the star → the city appears in the Favorites tab live.
4. **Day detail:** any weather view → tap a day in the 5-day list → Day detail (typed argument, no network).
5. **Settings change:** Settings → units, theme or language → the whole app updates instantly, with no refetch.
6. **Offline with cache:** cached weather plus the offline banner. Pull to refresh shows a "No connection" message.
7. **Offline without cache:** full error view with Retry.
8. **Errors:** 401 (bad key) shows a config error message (with a dev hint in the dev flavor). 404 shows "City not found". 429 shows "Too many requests, try later". Location services off prompts the user to enable them. Permission denied falls back to the home city or search.
---
 
## 7. Key product decisions
 
| ID | Decision | Reason |
|---|---|---|
| D1 | Cache first, then network. Show cache immediately and mark it stale after 10 minutes | Instant startup, works offline. OpenWeather updates about every 10 minutes |
| D2 | **Always fetch metric and convert units in the presentation layer** | Switching units is instant, and the cache stays valid for every unit |
| D3 | **Don't use OpenWeather's `lang` parameter.** Map condition codes to our own ARB strings | Switching language is instant, the cache works for every locale, and icons and text always match |
| D4 | Display times in the **city's** local time using the API timezone offset | Correct sunrise and sunset for remote cities |
| D5 | Build the daily forecast from the 3-hour data in a pure domain use case, `AggregateDailyForecast` (the forecast aggregator) | The free plan has no daily endpoint. This is business logic, so it belongs in the domain and gets full unit tests |
| D6 | Cap favorites at 10 | Refreshing all favorites stays within free-plan limits |
| D7 | Cache key = lat/lon rounded to 2 decimal places | Avoids duplicate cache entries from GPS jitter |
 
---
 
## 8. Domain model
 
### Entities (freezed, pure Dart)
- `City`: name, state (nullable), country (ISO 3166 alpha-2 code), lat, lon
- `CurrentWeather`: temp, feelsLike, tempMin, tempMax, humidity, pressure, windSpeed, windDeg, visibility, clouds, condition, sunrise, sunset, timezoneOffset
- `WeatherCondition`: code, group (clear, clouds, rain, drizzle, thunderstorm, snow, atmosphere), `isDay`
- `ForecastSlot`: time, temp, condition, pop, windSpeed, humidity
- `DailyForecast`: date, min, max, dominantCondition, slots, `isToday`; a `pop` getter (the day's highest slot pop)
- `AirQuality`: aqi (1–5), pm25, pm10, o3, no2, so2, co (optional on the bundle)
- `WeatherSnapshot`: the weather as fetched (city, current, forecast slots, air quality, fetchedAt); what the repository returns and the cache holds
- `WeatherBundle`: city, current, hourly, daily, airQuality, fetchedAt, isStale; built with `WeatherBundle.assemble`, restamped with `restampedAt`
- `LocationSource`: where a weather request's coordinates came from (GPS or home city)
- `AppSettings`: units, themeMode, locale
- `FavoriteCity`: city, sortOrder, addedAt
- `RecentSearch`: city, searchedAt
### Failures (sealed)
`NetworkFailure`, `ServerFailure`, `UnauthorizedFailure` (401), `NotFoundFailure` (404), `RateLimitFailure` (429), `CacheFailure`, `LocationPermissionDeniedFailure`, `LocationPermanentlyDeniedFailure`, `LocationServiceDisabledFailure`, `UnknownFailure`
 
---
 
## 9. Use cases (strict: one class per action)
 
| Feature | Use cases |
|---|---|
| onboarding | `GetOnboardingStatus`, `CompleteOnboarding` |
| location | `CheckLocationPermission` (only if a phase needs it), `RequestLocationPermission`, `GetCurrentPosition`, `GetCityFromCoordinates`, `OpenAppSettings`, `OpenLocationSettings` |
| weather | `GetCachedWeather`, `FetchWeather` (current + forecast + AQI in parallel, then cached), `AggregateDailyForecast`, `ResolveWeatherLocation` (GPS, then home city), `ClearWeatherCache` (Settings → Developer; clears `cached_weather` only) |
| search | `SearchCities`, `GetRecentSearches`, `SaveRecentSearch`, `ClearRecentSearches` |
| favorites | `WatchFavorites`, `WatchIsFavorite`, `WatchFavoritesCount` (F4, for the star's limit look), `AddFavorite` (returns `AddFavoriteOutcome`: `added` or `limitReached`; owns `maxFavorites = 10`, D6), `RemoveFavorite`, `ReorderFavorites`, `RestoreFavorite` (Undo: puts a removed favourite back at its old place with its old `addedAt`, and enforces D6 like `AddFavorite`), `RefreshFavoritesWeather` (composes weather's `FetchWeather` for every favourite in parallel) |
| connectivity | `WatchConnectivity` (current status, then changes; wraps core's `NetworkInfo`, no repository) |
| settings | `GetSettings`, `UpdateUnits`, `UpdateThemeMode`, `UpdateLocale`, `GetHomeCity`, `SetHomeCity` |
 
---
 
## 10. State management map
 
| Bloc/Cubit | Scope | Type | Notes |
|---|---|---|---|
| `AppSettingsCubit` | App-wide | Cubit | Theme, units, locale; the update methods emit at once, then save (`UpdateUnits` / `UpdateThemeMode` / `UpdateLocale`) |
| `SettingsCubit` | Settings tab | Cubit | Home city tile (re-read when the tab becomes active), saving a picked home city, dev Clear cache; uses `GetHomeCity`, `SetHomeCity`, `ClearWeatherCache` |
| `ConnectivityCubit` | App-wide | Cubit | Offline banner; `unknown` / `online` / `offline`; lives in `features/connectivity/presentation/cubit/`; created and started in `App` (not lazy); no Bloc listens to it |
| `OnboardingCubit` | Onboarding | Cubit | Permission flow |
| `WeatherBloc` | Home, City weather | Bloc (takes a `WeatherTarget`: `currentLocation` for Home, `city` for City weather; the Home-only events are ignored for a city) | `WeatherRequested` (restartable), `WeatherRefreshed` (droppable); Home only: `LocationAccessRequested` (droppable), `HomeCityPicked`, `AppSettingsRequested`, `LocationSettingsRequested`. Emits cached data, then fresh |
| `SearchBloc` | Search | Bloc | `Started` (loads recents), `QueryChanged` (debounce 400 ms + restartable; a repeat of the query already showing or running is dropped before `restartable`, so it can't cancel the search), `ResultSelected`, `RecentsCleared` (droppable) |
| `FavoritesCubit` | Favorites tab | Cubit | Watches the Drift stream with cache-first tiles (`GetCachedWeather`), refreshes missing or stale weather on open and everything on pull, removes with Undo via `RestoreFavorite`, reorders |
| `FavoriteToggleCubit` | City weather | Cubit | Star state via `WatchIsFavorite` + `WatchFavoritesCount`; lives in `weather/presentation/cubit/` and depends on favourites domain use cases only |
 
---
 
## 11. Data layer
 
### Remote: Retrofit clients (one per feature, sharing core's `Dio`)
| Endpoint | Purpose | Client |
|---|---|---|
| `GET /data/2.5/weather` | Current weather | `WeatherApi` (weather) |
| `GET /data/2.5/forecast` | 5-day / 3-hour forecast | `WeatherApi` (weather) |
| `GET /data/2.5/air_pollution` | Air quality | `WeatherApi` (weather) |
| `GET /geo/1.0/direct` | City search | `GeocodingApi` (location) |
| `GET /geo/1.0/reverse` | Coordinates → city | `GeocodingApi` (location) |

Each client lives in its feature's `data/datasources/`, with its DTOs in that feature's `data/models/`, so core never imports feature code. `GeocodingApi.reverse` sends `limit=1`. Search uses geocoding through location's domain contract (`GeocodingRepository`), not its data layer.

Device location (service status, permission, system settings) goes through a separate contract, `LocationRepository`. `LocationRepositoryImpl` wraps core's `LocationService` directly, with no data source in between, because the service already is the device-side source and already throws typed exceptions.
 
**Interceptor order:** ApiKey (adds `appid`, `units=metric`) → Retry (dio_smart_retry) → Talker logger → ErrorMapper
 
**Chain:** feature Retrofit client (`WeatherApi`, `GeocodingApi`) → `RemoteDataSource` (DioException → typed exceptions) → `RepositoryImpl` (exceptions → `Result<T>` with `Failure`)
 
### Local: Drift `AppDatabase`
| Table | Columns | Since |
|---|---|---|
| `cached_weather` | cacheKey (PK), cityJson, payloadJson, fetchedAt | v1 |
| `favorites` | id, name, state, country, lat, lon, addedAt | v1 |
| `favorites.sortOrder` | int | **v2 migration** |
| `recent_searches` | id, name, state, country, lat, lon, searchedAt (keep last 10) | v1 |

`cached_weather` rows hold `WeatherCityDto` and `WeatherPayloadDto` JSON (air quality is optional). A bad cached row is treated as a cache miss; a bad network payload is a `ServerFailure`.

F4 writes v1 `favorites` rows. The v1 → v2 step (F7) adds `sortOrder` and backfills existing rows by `addedAt`, ties by `id`. `AddFavorite` appends (highest `sortOrder` + 1), and the list is read ordered by `sortOrder`, `addedAt`, `id`. Removing leaves gaps; the order still holds.

`favorites` and `recent_searches` are unique on (lat, lon); `state` is nullable. F6 saves a recent search as an upsert on (lat, lon) and trims to the newest `SaveRecentSearch.maxRecents` (10) in the same transaction, ordered by `searchedAt` desc then `id` desc. `SearchCities` reads location's `GeocodingRepository.search`. Dates are stored as ISO-8601 text. Each version has a schema snapshot in `drift_schemas/`, and `test/core/storage/database/app_database/migration_test.dart` checks the tables against it (P3.5–P3.9).
 
### Local: SharedPreferences
`units`, `themeMode`, `locale`, `onboardingCompleted`, `homeCity` (JSON)

`homeCity` is stored as `{"name", "country", "lat", "lon", "state"}` through settings' own `HomeCityDto`; `state` may be null. Never rename its fields.

The keys are the `PreferenceKey` enum. `SharedPreferencesWithCache` loads them before `runApp` (allowlist = the enum), and data sources read and write through `PreferencesStore` (P3.1–P3.3). `units`, `themeMode` and `locale` are written as enum names; a failed write keeps the value for the session and is logged.
 
---
 
## 12. Flavors
 
| | dev | prod |
|---|---|---|
| App display name | Weather Dev | Weather |
| Android application ID | `com.aniketvishal.weather_app.dev` | `com.aniketvishal.weather_app` |
| iOS bundle identifier | `com.aniketvishal.weatherApp.dev` | `com.aniketvishal.weatherApp` |
| Entry point | `lib/main_dev.dart` | `lib/main_prod.dart` |
| Env file | `env/dev.json` | `env/prod.json` |
| Firebase project | weather-app-dev | weather-app-prod |
| App icon | Icon with a DEV badge | Standard icon |
| DEV ribbon, log viewer, force crash | ✅ | ❌ |
| Talker log level | Verbose | Errors only |
| Crashlytics | Enabled | Enabled |
 
Android: `productFlavors` with `applicationIdSuffix ".dev"` for dev. iOS: Debug-dev / Release-dev / Debug-prod / Release-prod build configurations with xcconfigs and schemes `dev` and `prod`. Per-flavor Firebase files: `android/app/src/{dev,prod}/google-services.json` and `ios/config/{dev,prod}/GoogleService-Info.plist`, copied in by a build-phase script.
 
---
 
## 13. Folder structure
 
```
weather_app/
├── CLAUDE.md                         # conventions for Claude Code
├── docs/
│   ├── tech-stack.md
│   └── project-overview.md           # this file
├── specs/                            # one spec per build phase (section 15)
├── drift_schemas/                    # Drift schema snapshot per version (make-migrations)
├── env/                              # dev.json, prod.json (gitignored), example.json
├── assets/  icons/weather/ fonts/ lottie/ images/
├── android/  ios/                    # native flavor config
├── lib/
│   ├── main_dev.dart  main_prod.dart
│   ├── bootstrap.dart
│   ├── app/
│   │   ├── app.dart
│   │   ├── router/      app_router.dart, guards/onboarding_guard.dart
│   │   ├── theme/       app_theme.dart, tokens/, extensions/
│   │   └── view/        main_shell_page.dart, adaptive_scaffold.dart, offline_banner_host.dart
│   ├── core/
│   │   ├── config/      env.dart, flavor.dart, app_config.dart
│   │   ├── di/          injection.dart, register_module.dart
│   │   ├── network/     interceptors/, network_info.dart   (Dio only; Retrofit clients live in features)
│   │   ├── error/       exceptions.dart, failures.dart, result.dart
│   │   ├── storage/     database/app_database.dart (+ tables/, migrations/), preferences/
│   │   ├── location/    location_service.dart
│   │   ├── monitoring/  crash_reporter.dart, app_logger.dart, app_bloc_observer.dart
│   │   ├── l10n/        arb/app_en.arb, arb/app_hi.arb
│   │   ├── utils/       unit_formatter.dart, date_formatter.dart, weather_icon_mapper.dart, clock.dart, system_clock.dart, units.dart, condition_label.dart, condition_tint_mapper.dart, compass_direction.dart
│   │   ├── extensions/
│   │   └── widgets/     app_loader, app_error_view, failure_copy, empty_state_view, location_access_sheet, offline_banner, flavor_banner
│   └── features/
│       ├── onboarding/  data/ domain/ presentation/
│       ├── location/    data/ domain/  (LocationRepository, GeocodingApi, GeocodingRepository)
│       ├── weather/     data/ domain/ presentation/  (WeatherApi, home_page, city_weather_page, day_detail_page, cubit/favorite_toggle_cubit, widgets/ incl. weather_state_view)
│       ├── search/      data/ domain/ presentation/
│       ├── connectivity/ domain/ presentation/  (WatchConnectivity, ConnectivityCubit; no data/)
│       ├── favorites/   data/ domain/ presentation/
│       ├── settings/    data/ domain/ presentation/
│       └── dev_tools/   presentation/ (logs_page)
├── test/                             # mirrors lib/, plus fixtures/ and goldens/
├── integration_test/                 # app_flow_test.dart
└── .github/workflows/ci.yaml
```
 
### Feature folder template
 
```
features/<feature>/
├── data/
│   ├── datasources/     <feature>_api.dart (Retrofit), <feature>_remote_data_source.dart, <feature>_local_data_source.dart
│   ├── models/          *_dto.dart (freezed + json_serializable)
│   ├── mappers/         dto ↔ entity
│   └── repositories/    <feature>_repository_impl.dart
├── domain/
│   ├── entities/
│   ├── repositories/    <feature>_repository.dart (abstract contract)
│   └── usecases/        one file per use case
└── presentation/
    ├── bloc/ or cubit/
    ├── pages/
    └── widgets/
```
 
---
 
## 14. Quality targets
 
- **Coverage:** domain 100%, data and blocs at least 90%, overall at least 80% (enforced in CI with very_good_cli).
- **Goldens (alchemist):** hero card, forecast tile, favorite tile, error and empty states, in light and dark on phone and tablet sizes.
- **Integration flow:** first launch → onboarding via search → Home → add favorite → switch units → offline mode.
- **CI (GitHub Actions):** format → analyze → build_runner check → tests with coverage → build both flavors.
---
 
## 15. Build phases (each becomes a spec in `specs/`)
 
1. **Project setup:** create the project (`weather_app`), set the IDs, native flavors, env files, lints, folder skeleton, CLAUDE.md
2. **Core:** DI, Result and Failures, Dio + Retrofit + interceptors, Talker, crash reporter, theme, l10n scaffold, shared widgets
3. **Storage and services:** Drift v1, preferences, NetworkInfo, LocationService
4. **Settings and onboarding:** AppSettingsCubit, router + OnboardingGuard, main shell
5. **Weather:** full vertical slice (Home, City weather, Day detail)
6. **Search**
7. **Favorites,** including the Drift v2 migration
8. **Polish:** offline banner, accessibility, tablet layout, Lottie and app icons (the native splash moved to F1, built with Phase 4)
9. **Testing and CI:** goldens, integration test, GitHub Actions
---
 
## 16. Defaults assumed (change any of these if needed)
 
- Minimum OS versions: Flutter's current defaults at project creation
- Tablet adaptive layout: **included** in v1
- Second language: **Hindi**
- Favorites reorder with the v2 migration: **included**
 
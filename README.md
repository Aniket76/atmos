# Atmos (weather_app)

A production-grade Flutter weather app for Android and iOS, built on the [OpenWeather](https://openweathermap.org/api) free APIs.

It has two jobs:

1. **A real app.** Current weather, hourly and 5-day forecasts, air quality, city search, favorites, offline support, English and Hindi, light and dark themes, and an adaptive tablet layout.
2. **A reference template for future Flutter projects.** Every feature exists to demonstrate a reusable pattern (see [Patterns this template demonstrates](#patterns-this-template-demonstrates)), so the code is written to be copied as-is.

> **Design idea:** "The sky sets the mood, the layout stays calm." The app chrome is neutral and never changes. One condition-tinted hero card per weather view is the only place colour follows the weather.

## Status

All nine features (F1–F9) are built and merged to `main`. What is still open:

| Item | State |
|---|---|
| Android and iOS release builds of both flavors | Not yet verified (F9 checklist) |
| Manual device pass (airplane mode, screen readers, 200 % font, tablet) | Not yet done |
| Firebase Crashlytics | Wired behind `CrashReporter`; per-flavor config files not added yet, builds work without them |
| Lottie animations and launcher icons (with the DEV badge) | Deferred to a separate polish spec; `assets/lottie/` is empty |
| GitHub Actions CI (`.github/workflows/ci.yaml`) | Not added yet; the same gates run locally (see [Quality gates](#quality-gates)) |
| Integration test (`integration_test/app_flow_test.dart`) | Planned, not written yet |
| Hindi copy | Needs review by a native speaker |

## Scope

**In scope (v1):** Android and iOS, light and dark themes, English and Hindi, phones in portrait plus an adaptive tablet layout, offline support, and two flavors (dev and prod).

**Out of scope (v1):** accounts or login, a custom backend, push notifications, home-screen widgets, maps or radar, weather alerts, web and desktop.

## Features

### F1. Splash and bootstrap
- The native splash stays up while `bootstrap.dart` loads the env, sets up Firebase (reserved), registers dependency injection with the saved preferences pre-loaded, starts the logger, installs the global error handlers, and loads saved settings. Then it calls `runApp`.
- Theme and language load **before the first frame**, so the theme never flickers.
- The router then picks the start screen: Onboarding on first launch, otherwise the main shell.

### F2. Onboarding and location permission (first launch only)
- One screen explains why location is needed, with **Use my location** and **Search a city instead**.
- Location services are checked before the permission prompt. If they are off, a bottom sheet offers to turn them on, with search as the fallback.
- Permission denied: the screen returns to idle and the next tap asks again. Permanently denied: a bottom sheet offers to open system settings, with search as the fallback.
- "Search a city instead" opens Search in pick mode. The picked city becomes the **home city**.
- Pattern: an auto_route `OnboardingGuard` using `redirectUntil`.

### F3. Home (current location weather)
- **Hero:** city name, temperature, condition (own SVG icon), feels like, today's high and low.
- **Hourly strip:** the next 24 hours in 3-hour steps.
- **5-day list:** daily high, low and dominant condition. Tapping a day opens Day detail.
- **Details grid:** humidity, wind speed and direction, pressure, visibility, cloud cover, sunrise and sunset in the city's local time.
- **Air quality card:** AQI 1–5 with a label and the main pollutants.
- Pull to refresh and a "Last updated X min ago" label.
- **Location source:** GPS if permitted, otherwise the saved home city. If neither exists, an empty state offers "Enable location" and "Search a city".

### F4. City weather (pushed)
- The same weather view as Home, for any city opened from Search or Favorites.
- An app bar **star** adds or removes the city from favorites and updates live from the database.

### F5. Day detail (pushed)
- The day's 3-hour breakdown: time, temperature, condition, chance of rain, wind and humidity.
- Receives the `DailyForecast`, the `City` and the UTC offset as **typed route arguments**. No network call and no Bloc.

### F6. Search
- A search field with a **400 ms debounce** and **restartable** events, so older requests are cancelled when a new one starts.
- Up to 5 results from OpenWeather direct geocoding, showing city, state and country code.
- An empty query shows the **last 10 recent searches** (stored in Drift) with "Clear all".
- States: idle (recents), loading, results, no results, offline, error.

### F7. Favorites (tab)
- Saved cities with cached temperature and condition. Pull to refresh updates all of them.
- **Capped at 10 favorites** to stay within free-plan API limits.
- Swipe to delete with an **Undo** snackbar, and drag to reorder.
- The `sortOrder` column arrives through a real **Drift v1 → v2 migration**, with a migration test.

### F8. Settings (tab)
- **Units** (metric or imperial), **Theme** (system, light, dark) and **Language** (English or Hindi). All apply instantly with no refetch.
- **Home city:** shows the current one and opens Search to change it.
- **About:** version, build number, flavor and open-source licenses.
- **Developer section (dev flavor only):** Talker log viewer, Force crash, Clear cache.

### F9. Cross-cutting
- **Connectivity:** a global `ConnectivityCubit` drives an app-wide offline strip.
- **Shared states:** `AppLoader` (skeleton placeholders), `AppErrorView` (message plus retry) and `EmptyStateView`.
- **Flavor banner:** a DEV ribbon on dev builds.
- **Accessibility:** merged semantic labels, text scaling up to 200 %, contrast of at least 4.5:1, 48 dp tap targets, reduce-motion support and a visible keyboard focus ring.
- **Adaptive layout:** on tablets, a navigation rail replaces the bottom tabs and Home becomes two panes.

## Screens and navigation

| Screen | Type | Route |
|---|---|---|
| Splash | Native splash + bootstrap | none |
| Onboarding | Full screen, guarded | `/onboarding` |
| Main shell | Bottom tabs (rail on tablets) | `/` |
| Home | Tab | `/home` |
| Favorites | Tab | `/favorites` |
| Settings | Tab | `/settings` |
| Search | Pushed | `/search` |
| City weather | Pushed | `/city/:lat/:lon` |
| Day detail | Pushed | `/city/day` |
| Logs (dev only) | Pushed | `/dev/logs` |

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

There are no deep links in v1.

## Key user flows

1. **First launch:** splash → bootstrap → onboarding → grant location or pick a city → Home.
2. **Returning launch:** Home shows cached weather at once (marked stale after 10 minutes), refreshes in the background, then shows fresh data.
3. **Search to favorite:** Home → Search → type → pick a result → City weather → tap the star → the city appears in Favorites live.
4. **Settings change:** units, theme or language change the whole app instantly, with no refetch.
5. **Offline with cache:** cached weather plus the offline strip; a refresh shows a "No connection" message.
6. **Offline without cache:** a full error view with Retry.
7. **Errors:** 401 shows a config error (with a hint in dev), 404 "City not found", 429 "Too many requests", location services off prompts to enable them, and a denied permission falls back to the home city or search.

## Product decisions

| ID | Decision | Why |
|---|---|---|
| D1 | Cache first, then network. Mark the cache stale after 10 minutes | Instant startup and offline use; OpenWeather updates about every 10 minutes |
| D2 | Always fetch metric. Convert units only in the presentation layer | Switching units is instant and the cache is valid for every unit |
| D3 | Never send OpenWeather's `lang` parameter. Map condition codes to our own strings | Switching language is instant and icons and text always match |
| D4 | Show times in the **city's** local time using the API timezone offset | Correct sunrise and sunset for remote cities |
| D5 | Build the daily forecast from 3-hour data in a pure domain use case (`AggregateDailyForecast`) | The free plan has no daily endpoint; this is business logic and is fully unit tested |
| D6 | Cap favorites at 10, enforced in the use case | Refreshing all favorites stays inside free-plan limits |
| D7 | Cache key is lat/lon rounded to 2 decimals | Avoids duplicate entries from GPS jitter |

## Architecture

Clean Architecture, feature-first. Each feature has `data / domain / presentation`.

```
presentation  →  domain  ←  data
```

- **Domain** is pure Dart: freezed entities, abstract repository contracts returning `Future<Result<T>>` or `Stream<T>`, and use cases (one class per action, one public `call()`).
- **Data** is a fixed chain: Retrofit client → `RemoteDataSource` (turns `DioException` into typed exceptions) → `RepositoryImpl` (turns exceptions into `Result` with a sealed `Failure`). Nothing above the repository sees an exception or a DTO.
- **Presentation** uses Cubit for simple state and Bloc for event-driven flows. Blocs depend on use cases only, never on repositories or data sources.
- **Errors:** a native Dart 3 sealed `Result<T>` (`Success` / `Err`) and a sealed `Failure`, handled with exhaustive `switch`. No `try/catch` in Blocs or widgets.
- **DI:** get_it + injectable, with injectable environments mapped to flavors.
- **Routing:** auto_route with typed routes and class-based guards. Day detail takes a typed, non-serializable argument.
- **Interceptor order (fixed):** ApiKey (`appid`, `units=metric`) → Retry → Talker logger → ErrorMapper.
- **Device access** goes through abstractions only: `NetworkInfo`, `LocationService`, `CrashReporter`.

### Domain model

Entities: `City`, `CurrentWeather`, `WeatherCondition`, `ForecastSlot`, `DailyForecast`, `AirQuality`, `WeatherSnapshot`, `WeatherBundle`, `LocationSource`, `AppSettings`, `FavoriteCity`, `RecentSearch`.

Failures: `NetworkFailure`, `ServerFailure`, `UnauthorizedFailure` (401), `NotFoundFailure` (404), `RateLimitFailure` (429), `CacheFailure`, `LocationPermissionDeniedFailure`, `LocationPermanentlyDeniedFailure`, `LocationServiceDisabledFailure`, `UnknownFailure`.

### State management

| Bloc / Cubit | Scope | Role |
|---|---|---|
| `AppSettingsCubit` | App-wide | Theme, units and locale |
| `ConnectivityCubit` | App-wide | Drives the offline strip |
| `OnboardingCubit` | Onboarding | Permission flow |
| `WeatherBloc` | Home, City weather | Cached data first, then fresh. Refresh is `droppable()` |
| `SearchBloc` | Search | 400 ms debounce plus `restartable()` |
| `FavoritesCubit` | Favorites tab | Watches the database stream, undo, reorder |
| `FavoriteToggleCubit` | City weather | Star state and the 10-favorite limit |
| `SettingsCubit` | Settings tab | Home city tile, dev Clear cache |

### Data layer

**Remote (OpenWeather free plan):**

| Endpoint | Purpose |
|---|---|
| `GET /data/2.5/weather` | Current weather |
| `GET /data/2.5/forecast` | 5-day / 3-hour forecast |
| `GET /data/2.5/air_pollution` | Air quality |
| `GET /geo/1.0/direct` | City search |
| `GET /geo/1.0/reverse` | Coordinates to city |

**Local, Drift `AppDatabase`** (schema snapshots in `drift_schemas/`):

| Table | Notes |
|---|---|
| `cached_weather` | Cache keyed by rounded lat/lon (D7), with `fetchedAt` |
| `favorites` | Unique on (lat, lon); `sortOrder` added in the v2 migration |
| `recent_searches` | Unique on (lat, lon); trimmed to the newest 10 |

**Local, SharedPreferences:** `units`, `themeMode`, `locale`, `onboardingCompleted` and `homeCity`.

## Design system (Atmos)

- **Solid colour only:** no gradients, blur or photo backgrounds. The weather tint appears only in the hero, the Day summary header, favorite icon wells and the onboarding illustration.
- **Tokens, not raw values:** widgets use `context.colors`, `context.conditions`, `context.aqi`, `context.text`, `AppSpacing`, `AppRadius`, `AppDurations` and `AppBreakpoints`. Never `Color(0x…)` or hard-coded sizes.
- **Fonts are bundled** (Anek Latin, Anek Devanagari, Mukta), so the app works offline. No `google_fonts`.
- **Own SVG weather icons** in `assets/icons/weather/`, chosen by `WeatherIconMapper` from the condition code.
- **Every data view has designed states:** loading (skeleton with placeholder data, never a centred spinner), content, stale, offline, empty and error.
- **Layout branches on width**, never on platform.

Full token tables, components, screen states and copy are in [`.claude/docs/DESIGN.md`](.claude/docs/DESIGN.md).

## Accessibility and localization

- Text contrast of at least 4.5:1 and non-text contrast of at least 3:1 in both themes.
- Tap targets of at least 48 dp, and layouts that survive 2.0× text scale.
- Merged semantic labels for the hero, hourly tiles, daily rows, air quality and wind. Every icon-only button has a tooltip.
- Reduce-motion support and a visible keyboard focus ring.
- All user-facing strings, including semantics labels and snackbars, live in ARB files (`lib/core/l10n/arb/app_en.arb` and `app_hi.arb`). Sentence case, no exclamation marks.

## Flavors

| | dev | prod |
|---|---|---|
| App name | Weather Dev | Weather |
| Android ID | `com.aniketvishal.weather_app.dev` | `com.aniketvishal.weather_app` |
| iOS bundle ID | `com.aniketvishal.weatherApp.dev` | `com.aniketvishal.weatherApp` |
| Entry point | `lib/main_dev.dart` | `lib/main_prod.dart` |
| Env file | `env/dev.json` | `env/prod.json` |
| iOS scheme / configs | `dev` / `Debug-dev`, `Release-dev`, `Profile-dev` | `prod` / `Debug-prod`, `Release-prod`, `Profile-prod` |
| DEV ribbon, log viewer, force crash | Yes | No |
| Talker log level | Verbose | Errors only |

Flavor-only behaviour is gated on `AppConfig.flavor`, never on `kDebugMode`. Android flavor resources live in `android/app/src/<flavor>/`. iOS flavor settings live in `ios/Flutter/<flavor>.xcconfig`.

## Tech stack

| Area | Packages |
|---|---|
| State and DI | flutter_bloc, bloc, bloc_concurrency, stream_transform, get_it, injectable |
| Networking | dio, retrofit, dio_smart_retry, connectivity_plus |
| Models | freezed, json_serializable |
| Routing | auto_route |
| Storage | drift, drift_flutter, shared_preferences |
| Device | geolocator, package_info_plus |
| UI and assets | flutter_svg, lottie, skeletonizer, flutter_native_splash |
| Localization | intl, flutter_localizations |
| Logging and monitoring | talker_flutter, talker_dio_logger, talker_bloc_logger, firebase_core, firebase_crashlytics |
| Testing | flutter_test, integration_test, bloc_test, mocktail, http_mock_adapter, alchemist |
| Code generation | build_runner, freezed, json_serializable, retrofit_generator, injectable_generator, auto_route_generator, drift_dev, flutter_gen_runner |
| Linting | very_good_analysis |

The full locked list, and the list of packages deliberately **not** used (go_router, equatable, hive, hydrated_bloc, fpdart and others), is in [`.claude/docs/tech-stack.md`](.claude/docs/tech-stack.md).

## Getting started

Requires Flutter with Dart SDK `^3.13.5`.

1. **Add your API key.** Copy `env/example.json` to `env/dev.json` and `env/prod.json`, then set `OPENWEATHER_API_KEY`. The real env files are gitignored; never commit a key. The app refuses to start if the key is missing.
2. **Install the test runner once:** `dart pub global activate very_good_cli`, and add `$HOME/.pub-cache/bin` to your `PATH`.
3. **Get dependencies:** `flutter pub get`
4. **Run a flavor.** There is no plain `lib/main.dart`; always pass the flavor, entry point and env file:

```bash
flutter run --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json
flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
```

VS Code users can pick **dev** or **prod** from the Run and Debug menu (`.vscode/launch.json`).

### Code generation

Generated files (`*.g.dart`, `*.freezed.dart`, `*.gr.dart`, `*.config.dart`, Drift output) are committed. Regenerate before finishing any change.

```bash
dart run build_runner build --delete-conflicting-outputs   # one-off
dart run build_runner watch --delete-conflicting-outputs   # while developing
flutter gen-l10n                                           # after editing ARB files
dart run drift_dev make-migrations                         # whenever a table changes
```

### Quality gates

```bash
dart format --set-exit-if-changed lib test integration_test
flutter analyze
very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random
flutter test --update-goldens test/goldens   # only when a visual change is intended
```

### Builds

```bash
flutter build apk --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json
flutter build ipa --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
```

### Installing on a real iPhone

Set your signing Team in `ios/Runner.xcworkspace` (Runner target → Signing & Capabilities), turn on Developer Mode on the phone, then:

```bash
flutter run --release -d <iphone-id> --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
```

A free Apple ID works, but the app expires after 7 days. Use TestFlight (paid account) to share builds.

### Firebase (Crashlytics)

The per-flavor slots are wired but empty until the Firebase projects exist. Builds work without them. To connect Firebase, install the FlutterFire CLI and run `flutterfire configure` once per flavor. Write the output to:

- `android/app/src/<flavor>/google-services.json` (the Gradle plugins switch on automatically once a file is present)
- `ios/config/<flavor>/GoogleService-Info.plist` (copied in by the "Copy GoogleService-Info.plist" build phase)

## Testing

A pyramid, bottom to top: unit → Bloc → widget → golden → integration. Tests mirror `lib/` under `test/`, with JSON fixtures in `test/fixtures/`.

| Target | Coverage |
|---|---|
| Domain | 100 % |
| Data and Blocs | at least 90 % |
| Overall | at least 80 % |

- **Mocks:** mocktail only.
- **HTTP:** `http_mock_adapter` against the real Dio and interceptor setup.
- **Blocs:** `bloc_test`, with a test for every event and failure path.
- **Drift:** an in-memory database plus a migration test against the generated schema snapshots.
- **Goldens:** alchemist, in light and dark, on phone and tablet sizes, at text scale 1.0 and 2.0 where marked.
- **Accessibility:** audits of every screen, reduce-motion behaviour and reading order live in `test/a11y/`.
- **Integration (planned):** first launch → onboarding via search → Home → add favorite → switch units → offline mode.

## Project structure

```
weather_app/
├── CLAUDE.md                  # conventions for Claude Code
├── .claude/
│   ├── docs/                  # project-overview, tech-stack, DESIGN
│   ├── specs/                 # one spec per feature (F1–F9)
│   └── plans/                 # one implementation plan per feature
├── specs/                     # phase specs (setup, core)
├── drift_schemas/             # Drift schema snapshot per version
├── env/                       # dev.json, prod.json (gitignored), example.json
├── assets/                    # icons/weather, fonts, lottie, images
├── android/  ios/             # native flavor config
├── lib/
│   ├── main_dev.dart  main_prod.dart
│   ├── bootstrap.dart
│   ├── app/                   # app, router + guards, theme + tokens, shell, offline strip host
│   ├── core/                  # config, di, network, error, storage, location, monitoring, l10n, utils, widgets
│   └── features/
│       ├── onboarding/   location/   weather/   search/
│       ├── favorites/    settings/   connectivity/   dev_tools/
├── test/                      # mirrors lib/, plus fixtures, goldens, a11y
└── integration_test/
```

Each feature follows one template:

```
features/<feature>/
├── data/           datasources (Retrofit, remote, local), models (DTOs), mappers, repositories
├── domain/         entities, repository contracts, use cases
└── presentation/   bloc or cubit, pages, widgets
```

## Build history

The app was built in two stages, each driven by a written spec:

1. **Phases 1–3:** project setup and flavors, the core layer (DI, errors, networking, logging, theme, localization), and storage and device services.
2. **Features F1–F9:** splash, onboarding, home, city weather, day detail, search, favorites, settings and cross-cutting polish. Each has a spec in `.claude/specs/` and a plan in `.claude/plans/`.

## Documentation

| File | Contents |
|---|---|
| [`.claude/docs/project-overview.md`](.claude/docs/project-overview.md) | Features, screens, flows, decisions, entities, use cases, data layer, flavors, folder structure |
| [`.claude/docs/tech-stack.md`](.claude/docs/tech-stack.md) | Locked packages and the "not using" list |
| [`.claude/docs/DESIGN.md`](.claude/docs/DESIGN.md) | Atmos design system: tokens, components, screen states, accessibility, copy, goldens |
| [`.claude/specs/`](.claude/specs/) and [`specs/`](specs/) | Per-feature and per-phase specs |
| [`.claude/plans/`](.claude/plans/) | Per-feature implementation plans |
| [`CLAUDE.md`](CLAUDE.md) | Working rules for Claude Code in this repo |

## Patterns this template demonstrates

| Pattern | Where it lives |
|---|---|
| REST API with Retrofit and interceptors | Weather and geocoding calls |
| Offline-first (cache, then network) | Home and City weather |
| Local database with migrations | Favorites, recent searches, weather cache |
| Device permissions and services | Location in Onboarding and Home |
| Debounced search with cancellation | Search |
| Reactive streams from the database | Favorites list and the favorite star |
| App-wide state | Theme, units, language, connectivity |
| Route guards and typed route arguments | Onboarding guard, Day detail |
| Flavors, environment config, crash reporting | dev and prod builds |
| Localization and accessibility | Every screen |
| Full test pyramid | Unit, Bloc, widget, golden, integration |

## App identity

| | |
|---|---|
| Dart package | `weather_app` |
| Android ID | `com.aniketvishal.weather_app` |
| iOS bundle ID | `com.aniketvishal.weatherApp` |

# CLAUDE.md — weather_app
 
Flutter weather app (Android + iOS) on the OpenWeather free APIs. It is also the **reference template for all future Flutter projects**, so every pattern here must be clean enough to copy as-is. Correctness and consistency matter more than speed.
 
## Source of truth
 
All project documents live in **`.claude/docs/`**. Look there first whenever you need product, stack or design context. Read these before you write code. Don't restate them here; open them.
 
When a doc mentions `docs/<file>` (for example, DESIGN.md's header or the folder tree in project-overview.md §13), read it as `.claude/docs/<file>`.
 
| File | What it owns | Read when |
|---|---|---|
| `.claude/docs/project-overview.md` | Features F1–F9, screens, routes, flows, decisions D1–D7, entities, failures, use cases, Bloc map, data layer, flavors, folder structure, build phases | Every task |
| `.claude/docs/tech-stack.md` | Locked packages and the "not using" list | Before adding any import or dependency |
| `.claude/docs/DESIGN.md` | Atmos design system: tokens, theme mapping, components, screen states, a11y, copy, goldens | Before writing any widget, theme, copy or golden |
| `specs/<phase>.md` | The current build phase's spec | Before starting that phase |
 
Precedence: **spec for the current phase > `.claude/docs/` > this file's defaults > your judgement.** If two sources disagree, stop and flag it; don't pick one silently.
 
## How we work (spec-driven)
 
1. Work on **one phase at a time** (phases 1–9 in `project-overview.md` §15). Only build what the current spec asks for. No "while I'm here" features.
2. Before coding a phase, list the files you'll create or change and any open questions. Wait for a go-ahead if the spec is ambiguous.
3. Build bottom-up inside a feature: **domain → data → presentation**, with tests at each layer.
4. A phase is done only when: codegen is clean, `flutter analyze` has zero issues, format passes, all tests pass, and coverage targets hold.
5. At the end, summarise what changed, what's tested, and anything you deferred. Tick off the spec's checklist.
6. Never change a locked decision (stack, D1–D7, folder layout, tokens) without asking. Propose the change and the reason instead.
## Commands
 
```bash
# Dependencies & codegen
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # one-off
dart run build_runner watch --delete-conflicting-outputs   # while developing
flutter gen-l10n                                           # after editing ARB files
 
# Run (always pass flavor, entry point and env file)
flutter run --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json
flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
 
# Quality gates (same order as CI)
dart format --set-exit-if-changed lib test integration_test
flutter analyze
very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random
flutter test --update-goldens test/goldens          # only when a visual change is intended
flutter test integration_test/app_flow_test.dart --flavor dev --dart-define-from-file=env/dev.json
 
# Drift schema (whenever a table changes)
dart run drift_dev make-migrations
 
# Builds
flutter build apk --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json
flutter build ipa --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
```
 
Generated files (`*.g.dart`, `*.freezed.dart`, `*.gr.dart`, `*.config.dart`, drift output) **are committed**. CI fails if running build_runner produces a diff, so always regenerate before finishing.
 
## Identity & environment
 
- Package: `weather_app` → always import as `package:weather_app/...` (no relative imports across features).
- Android ID `com.aniketvishal.weather_app` (dev adds `.dev`). iOS bundle `com.aniketvishal.weatherApp` (dev adds `.dev`).
- Env via `--dart-define-from-file`. `env/dev.json` and `env/prod.json` are **gitignored**; `env/example.json` is committed and must list every key. Read values only in `core/config/env.dart` with `String.fromEnvironment`. Never hard-code or log the API key (`OPENWEATHER_API_KEY`).
- Flavor-only behaviour (DEV ribbon, log viewer, force crash, clear cache, dev error hints) is gated on `AppConfig.flavor`, never on `kDebugMode`.
## Architecture rules
 
Clean Architecture, feature-first. Each feature: `data/ domain/ presentation/` (template in `project-overview.md` §13).
 
**Dependency rule:** presentation → domain ← data. Domain is pure Dart: no Flutter, Dio, Drift, freezed-json or plugin imports. Features never import another feature's `data/` or `presentation/`; share through `core/` or a domain contract.
 
**Domain**
- Entities: freezed, no JSON.
- Repositories: abstract contracts returning `Future<Result<T>>` or `Stream<T>`.
- Use cases: **one class per action**, one public `call()` method, `@injectable`. Pure logic like `AggregateDailyForecast` (D5's forecast aggregator) lives here with 100% test coverage.
**Data**
- Chain: the feature's Retrofit client (`WeatherApi`, `GeocodingApi`, in `data/datasources/`, sharing core's `Dio`) → `RemoteDataSource` (catches `DioException`, throws typed exceptions from `core/error/exceptions.dart`) → `RepositoryImpl` (catches exceptions, returns `Result` with a sealed `Failure`). Nothing above the repository sees an exception or a DTO.
- DTOs: freezed + json_serializable in `models/`, with explicit mappers in `mappers/`. Never pass DTOs to presentation.
- Interceptor order is fixed: ApiKey (`appid`, `units=metric`) → Retry → Talker logger → ErrorMapper.
- Local data: Drift `AppDatabase` (cache, favorites, recents) and SharedPreferences (settings, onboarding flag, home city). Only data sources touch these.
**Error handling**
- Native Dart 3 sealed `Result<T>` (`Success` / `Err`) and sealed `Failure` in `core/error/`. Use exhaustive `switch`, never `is` chains with a default fallback.
- No fpdart/dartz. No `try/catch` in Blocs or widgets.
- Failure → user copy mapping is in `DESIGN.md` §8.3 and lives in one place (`FailureCopy`, used by `AppErrorView` and the location sheet).
**State management**
- Cubit for simple state, Bloc for event-driven flows; exact list in `project-overview.md` §10. Don't add Blocs that aren't in that table without asking.
- States and events are freezed (sealed unions). No equatable.
- Event transformers from `bloc_concurrency` / `stream_transform`: `SearchBloc.QueryChanged` = debounce ~400 ms + `restartable()`; `WeatherBloc.WeatherRefreshed` = `droppable()`.
- Blocs depend on use cases (and the `Clock` abstraction) only, never on repositories or data sources.
- `WeatherBloc` emits cached data first, then fresh (D1).
**DI**
- get_it + injectable. Annotate classes (`@injectable`, `@lazySingleton`, `@LazySingleton(as: Contract)`); third-party instances go in `register_module.dart`. Injectable environments map to flavors.
- Widgets get Blocs via `BlocProvider(create: (_) => getIt<...>())`. No `getIt` calls inside widget build logic beyond that.
**Routing**
- auto_route, typed routes, generated `app_router.gr.dart`. `OnboardingGuard` uses `redirectUntil`.
- Day detail receives a `DailyForecast` entity as a typed, non-serializable argument. No network, no Bloc.
- Use `context.router` APIs only; never `Navigator.push` directly.
## Product decisions you must not break
 
- **D1** Cache first, then network. Stale after 10 minutes.
- **D2** Always fetch metric. Convert units only in presentation (`UnitFormatter`). Switching units never triggers a fetch.
- **D3** Never send OpenWeather's `lang` param. Map condition codes to our ARB strings. Switching language never triggers a fetch.
- **D4** Show times in the city's local time using the API timezone offset, not the device timezone.
- **D5** Daily forecast is built from 3-hour data by the domain `ForecastAggregator`.
- **D6** Max 10 favorites; enforce in the use case, and show the snackbar in the UI.
- **D7** Cache key = lat/lon rounded to 2 decimals.
- Favorites `sortOrder` arrives via a **Drift v1 → v2 migration**, with a migration test. Never edit v1 tables in place; bump `schemaVersion` and add a step.
- Recent searches are capped at 10.
## UI rules (summary of DESIGN.md — read the full file)
 
- **No raw values in widgets.** Never write `Color(0x…)`, `EdgeInsets.all(16)`, `BorderRadius.circular(12)`, a font size or a `Duration` in a widget. Use `context.colors`, `context.conditions`, `context.aqi`, `context.text`, `AppSpacing`, `AppRadius`, `AppDurations`, `AppBreakpoints`.
- Prefer component themes set in `AppTheme` over per-widget styling.
- Condition tint appears **only** in the hero, Day summary header, favourite icon wells and the onboarding illustration. Solid fills only: no gradients, blur or photos.
- Fonts are bundled (Anek Latin/Devanagari, Mukta) with `fontFamilyFallback` on every style. No google_fonts. Use tabular figures for numbers in lists.
- Weather icons: SVGs in `assets/icons/weather/` via `WeatherIconMapper` (pure, unit-tested). Reference assets through flutter_gen (`Assets.icons.weather...`), not string paths.
- Every data view has designed states: loading (Skeletonizer with placeholder data, never a centred spinner), content, stale, offline, empty, error.
- Layout branches on width (`AppBreakpoints` + `LayoutBuilder`), never on `Platform`. Tablet = navigation rail + two-pane Home.
- Widgets: `const` constructors, no business logic, take entities or plain values. Split large `build` methods into small private widget classes, not helper methods that return widgets.
## Accessibility & localization
 
- Text contrast ≥ 4.5:1, tap targets ≥ 48 dp, layouts must survive 2.0× text scale (behaviour at 1.3 and 1.6 is in DESIGN.md §7).
- Every icon-only button has a `tooltip` and a semantics label. Hero, hourly tile, daily row, AQI and wind use the merged labels in DESIGN.md §7.
- Respect `MediaQuery.disableAnimations`.
- **All user-facing strings go in ARB** (`lib/core/l10n/arb/app_en.arb` + `app_hi.arb`). Add both languages in the same change; mark Hindi as needing native review if unsure. No string literals in widgets, including semantics labels and snackbars.
- Sentence case everywhere; no exclamation marks.
## Testing
 
Pyramid: unit → bloc → widget → golden → integration. Tests mirror `lib/` under `test/`. JSON fixtures in `test/fixtures/`.
 
- **Coverage:** domain 100%, data and blocs ≥ 90%, overall ≥ 80%.
- Mocks: mocktail only. HTTP: `http_mock_adapter` against the real Dio + interceptor setup. Blocs: `bloc_test`. Drift: in-memory database (`NativeDatabase.memory()`), plus a migration test using generated schema snapshots.
- Goldens with alchemist: list and variants in DESIGN.md §9 (light + dark, phone + tablet, text scale 1.0 and 2.0 where marked).
- Every new use case, mapper, formatter and aggregator gets unit tests in the same change. Every Bloc gets a `bloc_test` for each event and failure path.
- Test names describe behaviour: `'emits [loading, success] when FetchWeather succeeds'`.
- Never update goldens to make a failing test pass unless the visual change was intended; say so in your summary.
## Code style
 
- Lints: `very_good_analysis`. Zero warnings; don't add `// ignore:` without a comment explaining why.
- Files `snake_case.dart`, one public class per file (freezed unions excepted). Suffixes: `_page`, `_view`, `_bloc`, `_cubit`, `_state`, `_event`, `_dto`, `_mapper`, `_repository`, `_repository_impl`, `_data_source`, `_api`, `_use_case` (class names drop the suffix: `FetchWeather`).
- Public APIs get short `///` doc comments. Explain *why* in comments, not *what*.
- Logging through Talker (`AppLogger`) only; no `print`/`debugPrint`. Crashes go through the `CrashReporter` abstraction, never Crashlytics directly.
- Device/platform access only through abstractions: `NetworkInfo`, `LocationService`, `CrashReporter`.
## Dependencies (`pubspec.yaml`)
 
Group packages by purpose. Every group starts with a one-line comment saying what it's for. Packages are A–Z **inside** a group, groups are separated by one blank line, and the order below is fixed. (`sort_pub_dependencies` is turned off in `analysis_options.yaml` for this.)
 
| Section | Group (comment starts with) | Packages |
|---|---|---|
| `dependencies` | `# Flutter SDK:` | flutter |
| | `# State management:` | bloc, bloc_concurrency, flutter_bloc, stream_transform |
| | `# Dependency injection:` | get_it, injectable |
| | `# Networking:` | connectivity_plus, dio, dio_smart_retry, retrofit |
| | `# Models:` | freezed_annotation, json_annotation |
| | `# Routing:` | auto_route |
| | `# Local storage:` | drift, drift_flutter, shared_preferences |
| | `# Device services:` | geolocator, package_info_plus |
| | `# UI & assets:` | flutter_native_splash, flutter_svg, lottie, skeletonizer |
| | `# Localization:` | flutter_localizations, intl |
| | `# Logging:` | talker_* |
| | `# Firebase:` | every `firebase_*` package |
| `dev_dependencies` | `# Testing:` | alchemist, bloc_test, flutter_test, http_mock_adapter, integration_test, mocktail, shared_preferences_platform_interface |
| | `# Code generation:` | build_runner and every `*_generator` / `*_dev` / `*_runner` / freezed / json_serializable |
| | `# App assets tooling:` | flutter_launcher_icons |
| | `# Linting:` | very_good_analysis |
 
When adding a package (only after it's approved; see Don'ts):
1. `flutter pub add <pkg>` (or `dev:<pkg>`) to get the latest compatible version. pub inserts it alphabetically, so **move it into its group** right away.
2. If no group fits, add a new group with its own one-line comment in a sensible place, and mention it in your summary.
3. Keep `.claude/docs/tech-stack.md` in sync when the locked list changes.
## Don'ts
 
- Don't add packages outside `.claude/docs/tech-stack.md`. In particular, never use: go_router, equatable, hive/isar, hydrated_bloc, flutter_secure_storage, permission_handler, flutter_flavorizr, envied/flutter_dotenv, google_fonts, fpdart/dartz. If you think a new package is needed, ask first.
- Don't hand-edit generated files.
- Don't commit `env/dev.json`, `env/prod.json` or real Firebase config secrets beyond the per-flavor files the setup requires.
- Don't edit native flavor config (`build.gradle`, xcconfigs, schemes, the Firebase copy build phase) outside Phase 1 without asking.
- Don't change public contracts (repository interfaces, entities, route args) mid-phase without flagging it.
## Git
 
- Small commits per logical step, Conventional Commits (`feat(weather): …`, `test(search): …`, `chore: …`).
- Run the quality gates before every commit. Don't commit or push unless asked.
 
# Phase 2 — Core

> Source: `project-overview.md` §15 phase 2; `DESIGN.md` §0 ("Building the theme (Phase 2, Core) → §2, §3, §4"), §3.8; `tech-stack.md`.
> Visual reference: "Weather App — UI" canvas and the Atmos design-system artifact (links in DESIGN.md §0).
> Status: slice A done (PR #2, follow-ups PR #3). Slice B built 2026-12-02 on `feat/phase-2-errors-di`, awaiting review. Slices C–E specified below, not started.

Phase 2 is large, so it ships in slices, each with its own review stop:

| Slice | Scope | Status |
|---|---|---|
| **A. Design foundation** | Tokens, typography + bundled fonts, theme extensions, `AppTheme` light/dark with component themes, weather SVGs + `WeatherIconMapper` | **Done** (PR #2) |
| **B. Errors & DI** | `Result`, `Failure`, exceptions, `guardResult`, get_it + injectable (`register_module.dart` moves to C, see P2.B6) | **Built**, awaiting review |
| C. Networking & logging | `register_module.dart`, Dio, interceptors (ApiKey → Retry → Talker → ErrorMapper), Talker `AppLogger`, `CrashReporter`, `AppBlocObserver`, global error handlers. Retrofit clients are per feature and arrive with their DTOs (Q2-C1) | Specified |
| D. l10n scaffold | ARB files (EN + HI), `flutter gen-l10n`, locale wiring | Specified |
| E. Shared widgets | `AppButton`, `AppIconButton`, `AppLoader`, `AppErrorView`, `EmptyStateView`, `OfflineBanner`, `FlavorBanner`, `SectionHeader`, `AppSnackBar`, `OptionSheet`, `ConfirmDialog`, goldens. Needs D for copy | Specified |

## Slice A — design foundation

### Decisions taken

| # | Decision | Why |
|---|---|---|
| P2.A1 | **Static font instances.** Anek Latin and Anek Devanagari exist upstream only as variable fonts, so they were instanced with fontTools at `wght` 400/500/600/700, `wdth` 100. Mukta's static files are used as published. All are OFL, from `google/fonts`. | Flutter selects static faces by `FontWeight` reliably. A variable font needs `fontVariations` on every style, and that silently breaks when a widget calls `copyWith(fontWeight: …)`. Total size is about 3.3 MB. |
| P2.A2 | **Font licences registered** at startup via `registerFontLicenses()` (lazy: files are read only when the licences page opens). | The OFL requires the licence to ship with the fonts, and Settings → "Open-source licences" (§5.5) shows `LicenseRegistry`. |
| P2.A3 | **flutter_gen** writes to `lib/gen/` (`Assets`, `FontFamily`), with the `flutter_svg` integration. | CLAUDE.md: reference assets through flutter_gen, never string paths. Typography uses `FontFamily.*` constants too. |
| P2.A4 | `ConditionColors` uses **one named field per tint** plus an exhaustive `switch` in `of()`, not the `Map` sketched in DESIGN.md §4.3. | Const instances and no `!` on a map lookup; the exhaustive switch matches the CLAUDE.md error-handling style. DESIGN.md §4.3 is updated. |
| P2.A5 | **`AppShadows` ThemeExtension** + `context.shadows` for `shadow-float` / `shadow-sheet`. | Shadows differ per theme (§3.7) and DESIGN.md had no home for them. |
| P2.A6 | ColorScheme slots that DESIGN.md §4.2 doesn't name are mapped too: `secondary*` = `primary*`, `surfaceContainerLow` = `surface`, `surfaceContainerHighest` = `surface-3`, `inverse*` for the snackbar, `surfaceTint` transparent. | Material widgets read these by default (for example, the nav indicator reads `secondaryContainer`). Unmapped, they'd show seed-generated colours that aren't in the palette. |
| P2.A7 | `WeatherIconMapper.iconFor(code:, isDay:)` returns a flutter_gen `SvgGenImage` and groups codes by hundreds. **Unknown codes fall back to `clouds`.** | Pure and unit-tested. A neutral icon beats a blank one if OpenWeather adds a code. |
| P2.A8 | `AppDurations.resolve(context, d)` returns `Duration.zero` under `MediaQuery.disableAnimations`. | One place to respect reduce-motion (§3.9) instead of ad-hoc checks in widgets. |
| P2.A9 | `App` uses `AppTheme.light()` / `dark()` with `ThemeMode.system` and the `motion-base` cross-fade. | `AppSettingsCubit` takes over the theme mode in Phase 4. |
| P2.A10 | Contrast is **tested**: `test/app/theme/contrast_test.dart` checks every documented text pair in both themes against WCAG thresholds. | DESIGN.md §7 makes contrast promises. A token change that breaks them should fail CI. |

### Deliverables

#### Assets
- [x] `assets/fonts/`: Anek Latin, Anek Devanagari, Mukta at 400/500/600/700
- [x] `assets/fonts/licenses/`: `ofl_anek_latin.txt`, `ofl_anek_devanagari.txt`, `ofl_mukta.txt`
- [x] `assets/icons/weather/`: the 10 SVGs from the Atmos design system (§3.8 names)
- [x] `pubspec.yaml`: `flutter.assets`, `flutter.fonts`, `flutter_gen` config

#### `lib/app/theme/`
- [x] `tokens/app_palette.dart`, `app_spacing.dart`, `app_radius.dart`, `app_durations.dart`, `app_breakpoints.dart`, `app_typography.dart`
- [x] `extensions/app_colors.dart`, `app_shadows.dart`, `condition_tint.dart`, `condition_colors.dart`, `aqi_colors.dart`, `context_theme_x.dart`
- [x] `app_theme.dart`: ColorScheme mapping and every component theme listed in DESIGN.md §4.3
- [x] `font_licenses.dart`

#### Elsewhere
- [x] `lib/core/utils/weather_icon_mapper.dart`
- [x] `lib/gen/` (generated, committed)
- [x] `lib/app/app.dart` uses the theme; `lib/bootstrap.dart` registers font licences
- [x] DESIGN.md synced (v1.1 changelog)

#### Tests
- [x] Tokens: spacing, radius, durations (+ reduce-motion), breakpoints
- [x] Extensions: values, `copyWith`, `lerp`, `of` / `backgroundFor` / `foregroundFor`, error cases
- [x] `AppTheme`: ColorScheme mapping, extensions registered, text theme, every component theme
- [x] `context.*` getters in light and dark
- [x] WCAG contrast for every documented pair
- [x] `WeatherIconMapper`: every code group, day/night, fallback; every SVG exists and renders
- [x] Font licences registered

### Open questions and mismatches (all resolved)

- **Q2-A1 (accessibility): resolved 2026-12-02.** Light `rain` `#2F78B5` was 3.74:1 on `primary-container` (the current hourly tile). You chose option 1, so light `rain` is now **`#26699F`**: 4.64:1 on primary-container, 5.83:1 on surface, 5.38:1 on bg. The contrast test for that pair is no longer skipped, and DESIGN.md §3.1 and §5.2 are updated.
- **Q2-A2: resolved 2026-12-02.** The bottom navigation bar is **72** everywhere. The code already used 72. On the canvas, the 26 phone nav bars went from 80 to 72, with the spacers and the snackbars above them moved to match. The design system's Navigation preview and README now say 72 too.
- **Q2-A3: resolved 2026-12-02.** DESIGN.md §0 now says the canvas has **57** artboards (it said 28), and §6.11 lists every artboard. The canvas readme's mention of PNG exports in `.claude/docs/design/screens/` is left as is: no exports exist.
- **Q2-A4: resolved 2026-12-02.** Unknown condition codes keep the `clouds` icon (P2.A7). New icons get added if a real need shows up.
- **Design sources synced:** the canvas and the Atmos design system now use `rain` `#26699F`, matching DESIGN.md and `AppPalette`.

Phase 1 leftovers and project inputs (answered 2026-12-02):
- **Platform folders:** keep `linux/`, `macos/`, `windows/` and `web/` for now. Revisit later.
- **Git identity:** repo-local `user.email` and `user.name` ("Aniket Vishal") are set.
- **OpenWeather key:** set in `env/dev.json` and `env/prod.json`; for now both flavors use the same key.
- **Firebase: deferred.** Slice C ships `CrashReporter` with a no-op implementation behind the abstraction. Firebase Crashlytics is plugged in when the projects exist (the Phase 1 wiring already waits for the config files).
- **Hindi copy:** the user is a native speaker and reviews the `app_hi.arb` strings, so no "needs native review" markers are needed.
- **Lottie: not used for now.** Onboarding and empty states use the static weather SVGs (the DESIGN.md §6.1 fallback). `assets/lottie/` stays empty.

### Done when
- [x] `dart run build_runner build --delete-conflicting-outputs` produces no diff
- [x] `dart format --set-exit-if-changed lib test integration_test` passes
- [x] `flutter analyze` reports zero issues
- [x] `very_good test --coverage --min-coverage 80` passes (every new file 100 %)
- [x] `flutter build apk --debug --flavor dev -t lib/main_dev.dart` succeeds

---

## Slice B — errors and DI

> Source: project-overview §8 (Failures), §11 (chain), §13 (`core/error`, `core/di`); CLAUDE.md "Error handling", "DI".

### Decisions taken

| # | Decision | Why |
|---|---|---|
| P2.B1 | `Failure` and `Result<T>` are **freezed sealed unions** (`@freezed sealed class`). Variants are real classes (`NetworkFailure`, `Success<T>`, `Err<T>`) that an exhaustive `switch` can name. | Value equality and `toString` for free, which Bloc states and `bloc_test` need. Still native Dart 3 `sealed`; no fpdart. Same tool as every other model (tech-stack: "freezed everywhere"). |
| P2.B2 | `build.yaml` turns off freezed's `when` / `map` helpers project-wide. | CLAUDE.md requires an exhaustive `switch`. Not generating the helpers makes that the only option. |
| P2.B3 | Only `ServerFailure` carries data (`statusCode`, nullable). Other failures have no fields. | The UI picks copy by type (DESIGN.md §8.3). The status code helps logs. Detail strings live on exceptions, which never leave the data layer. |
| P2.B4 | `AppException` is a plain `sealed class … implements Exception` with an optional log-only `message`. There is one exception per failure, except `UnknownFailure`, which has none. Its `toString` names the type explicitly because `runtimeType` is minified in release builds. | Exceptions are thrown, not compared, so freezed adds nothing. Anything unexpected is by definition not a typed exception. |
| P2.B5 | **`guardResult<T>(action)`** in `core/error/result_guard.dart` is the one place that maps exceptions to failures. `AppException` → its failure (exhaustive `failureFor`), any other `Exception` → `UnknownFailure`, and an `Error` is **rethrown**. | Each `RepositoryImpl` still "catches exceptions and returns `Result`" (CLAUDE.md), without copying the mapping into every method. An `Error` is a bug and should reach the global handler and crash reporter (slice C), not turn into a quiet "Something went wrong". |
| P2.B6 | **`register_module.dart` moves to slice C.** | It's for third-party instances, and slice B has none: Dio and Talker arrive in C, SharedPreferences in Phase 3. An empty module would just be noise in the template. |
| P2.B7 | `configureDependencies(AppConfig config)` registers the config by hand, then runs the generated `getIt.init(environment: environmentFor(flavor))`. Flavor maps 1:1 to injectable's `Environment.dev` / `Environment.prod`, through an exhaustive switch. It is `async` even though `init` is sync today. | The config is a runtime value from dart-defines, so it can't be annotated. Keeping the function `async` means slice C and Phase 3 (`@preResolve` for SharedPreferences and the database) won't change the signature or `bootstrap.dart`. |
| P2.B8 | `App` still receives `AppConfig` through its constructor (the same instance that's in DI). | CLAUDE.md: no `getIt` in widgets outside `BlocProvider(create:)`. |

### Deliverables
- [x] `build.yaml`: freezed `map: false`, `when: false`
- [x] `lib/core/error/failures.dart` (+ `.freezed.dart`): the 10 failures from project-overview §8
- [x] `lib/core/error/result.dart` (+ `.freezed.dart`): `Result<T>` = `Success<T>(value)` | `Err<T>(failure)`
- [x] `lib/core/error/exceptions.dart`: `AppException` + 9 typed exceptions
- [x] `lib/core/error/result_guard.dart`: `guardResult`, `failureFor`
- [x] `lib/core/di/injection.dart` (+ `injection.config.dart`): `getIt`, `configureDependencies`, `environmentFor`
- [x] `lib/bootstrap.dart` awaits `configureDependencies(config)` before `runApp`

### Tests
- [x] `test/core/error/failures_test.dart`: equality, `statusCode`, an exhaustive switch over every case, `toString`
- [x] `test/core/error/result_test.dart`: both cases through a switch, value equality, `Success` ≠ `Err`
- [x] `test/core/error/exceptions_test.dart`: every `toString` with and without a message, `ServerException` fields
- [x] `test/core/error/result_guard_test.dart`: success, every exception → failure, other `Exception` → unknown, `Error` rethrown, and the `Result<T>` type argument is kept (a bare `const Result.err` infers `Result<Never>` and breaks equality; caught by the tests)
- [x] `test/core/di/injection_test.dart`: config registered as a singleton (dev and prod), a second call without a reset throws, flavor → environment

### Done when
- [x] `dart run build_runner build --delete-conflicting-outputs` produces no diff
- [x] `dart format --set-exit-if-changed lib test integration_test` passes
- [x] `flutter analyze` reports zero issues
- [x] `very_good test --coverage --min-coverage 80` passes (every new file 100 %)
- [x] `flutter build apk --debug --flavor dev -t lib/main_dev.dart` succeeds

---

## Slice C — networking and logging (specified, not started)

> Source: project-overview §11 (remote, interceptor order), §12 (Talker level per flavor), F1 (error handlers), F8 (dev logs); CLAUDE.md "Data", "Code style".

### Scope
- `core/monitoring/app_logger.dart`: `AppLogger` wraps one `Talker`. Methods: `debug`, `info`, `warning`, `error(message, [error, stack])`. Log level comes from the flavor: dev = verbose, prod = errors only (§12). The only logging entry point (no `print` / `debugPrint`).
- `core/monitoring/crash_reporter.dart`: an abstract `CrashReporter` (`recordError(error, stack, {fatal})`, `log(message)`, `setCollectionEnabled(bool)`), plus `LogOnlyCrashReporter`, which forwards to `AppLogger`. It is registered for both flavors until Firebase exists (decided 2026-12-02). Crashlytics later becomes a second implementation, with no change for callers.
- `core/monitoring/app_bloc_observer.dart`: `AppBlocObserver` extends `TalkerBlocObserver` and also sends `onError` to `CrashReporter`.
- `core/di/register_module.dart`: `Talker`, `Dio` (base URL from `AppConfig`, connect and receive timeouts 10 s, the interceptors in the fixed order).
- `core/network/interceptors/`:
  - `api_key_interceptor.dart`: adds `appid` and `units=metric` (D2). Never adds `lang` (D3).
  - Retry: `dio_smart_retry` `RetryInterceptor`, configured in the module. **2 retries** (1 s, 3 s) on connection errors, timeouts and 5xx. **No retry on 4xx, including 429**, because retrying a rate limit burns the free-plan quota.
  - Talker logger: `TalkerDioLogger`, with the **`appid` value redacted** from logged URLs. The logger sits after ApiKey, so without this the key would appear in the dev log viewer. Tested.
  - `error_mapper_interceptor.dart`: rewrites `DioException.error` into the matching `AppException`. Mapping: connection error or timeout → `NetworkException`; 401 → `UnauthorizedException`; 404 → `NotFoundException`; 429 → `RateLimitException`; other status → `ServerException(statusCode)`; `badCertificate` → `NetworkException`; `cancel` is left alone. A data source then only does `on DioException catch (e) { throw e.error is AppException ? e.error : const ServerException(); }`, through a shared helper.
- `bootstrap.dart`: `FlutterError.onError` and `PlatformDispatcher.instance.onError` → `CrashReporter` + `AppLogger`. Set `Bloc.observer`. All of this happens before DI resolves anything else.

### Open questions
- **Q2-C1: resolved 2026-12-02, option 1 (one Retrofit client per feature).** The question was where `OpenWeatherApi` and its DTOs live. A single typed client in `core/network/api/` would have made core import feature DTOs. The decision:
  - `WeatherApi` (`/data/2.5/weather`, `/forecast`, `/air_pollution`) lives in `features/weather/data/datasources/weather_api.dart`, with its DTOs in `features/weather/data/models/`.
  - `GeocodingApi` (`/geo/1.0/direct`, `/geo/1.0/reverse`) lives in `features/location/data/datasources/geocoding_api.dart`, with `CityDto` in `features/location/data/models/`.
  - Both are `@lazySingleton` with a `@factoryMethod` that takes the one core `Dio`. Core keeps Dio and the interceptors and imports nothing from features. `core/network/api/` is removed.
  - **Search reaches geocoding through a domain contract.** It can't import `location/data/`, so the `SearchCities` use case (in `search/domain/usecases/`) depends on location's domain contract `GeocodingRepository`, as CLAUDE.md allows ("share through core or a domain contract"). Recent searches stay in search's own data layer.
  - The new file suffix `_api` is added to CLAUDE.md. project-overview §11 and §13 and the CLAUDE.md data chain are updated.
  - Slice C ships Dio, the interceptors and their tests (against `http_mock_adapter` routes, with no Retrofit client). Each client arrives with its DTOs in the phase that first calls it.
- **Q2-C2 [non-blocking]:** retry policy as above (2 retries, no 429). Default: as written.

### Tests
`http_mock_adapter` against the real Dio + interceptor chain: `appid` / `units` added and `lang` absent; each status and connection error → the right `AppException`; retry count on 5xx and none on 401/404/429; the logged URL never contains the key; `AppLogger` levels per flavor; `LogOnlyCrashReporter` forwards; `AppBlocObserver` reports errors; the global handlers forward to `CrashReporter`.

---

## Slice D — l10n scaffold (specified, not started)

> Source: DESIGN.md §8; CLAUDE.md "Accessibility & localization".

### Scope
- `l10n.yaml`: `arb-dir: lib/core/l10n/arb`, `template-arb-file: app_en.arb`, `output-dir: lib/core/l10n/gen`, `output-class: AppLocalizations`, `nullable-getter: false`. Generated files are committed.
- `lib/core/l10n/arb/app_en.arb` + `app_hi.arb`, with these keys (feature phases add their own keys later):
  - every key in DESIGN.md §8.2 (tabs, onboarding, weather labels, offline banner, search, favourites, settings);
  - the §8.3 failure copy: a title, body and action label per failure, plus the dev hint for 401;
  - condition labels `condClear` … `condSmoke` (D3);
  - common actions used by slice E: `cancel`, `searchAgain`, `openSettings`, `turnOnLocation`, `searchCity`.
  - Hindi: I write it, and you review it as the native speaker (no "needs review" markers).
- `lib/core/l10n/l10n.dart`: `extension on BuildContext { AppLocalizations get l10n }`.
- `App`: `localizationsDelegates`, `supportedLocales: [en, hi]`. `locale` stays null (follows the system) until `AppSettingsCubit` (Phase 4).

### Tests
- ARB parity: both files have the same keys and the same placeholders.
- Copy rules on English: no `!`, and nothing longer than one sentence in titles.
- `App` resolves `en` and `hi`, and a widget reads `context.l10n` in both.

---

## Slice E — shared widgets (specified, not started)

> Source: DESIGN.md §5.1, §7, §8.3, §9. Depends on slice D.

### Scope (all in `lib/core/widgets/`, one widget per file)
`AppButton` (primary / secondary / text, `isLoading`, `expanded`), `AppIconButton` (required `tooltip`, `tonal`), `AppLoader` (a generic `Skeletonizer` wrapper themed with Atmos; the caller passes the placeholder data, because `WeatherBundle.placeholder()` only arrives in Phase 5), `AppErrorView` (takes a `Failure` and maps it to §8.3 copy with an exhaustive switch; shows the dev hint only in the dev flavor), `EmptyStateView`, `OfflineBanner` (slides in with `motion-base`, announced once), `FlavorBanner`, `SectionHeader`, `showAppSnackBar`, `OptionSheet<T>`, `ConfirmDialog`. `AdaptiveScaffold` stays in Phase 4 (it lives in `app/view` and needs the router).

### Open questions
- **Q2-E1 [non-blocking]: DESIGN.md §8.3 has no copy for `CacheFailure` or `LocationPermissionDeniedFailure`.** Default: `CacheFailure` uses the generic "Something went wrong" row. `LocationPermissionDeniedFailure` → "Location access needed" / "Allow location to see weather where you are, or search for a city." / actions "Allow location · Search a city". DESIGN.md §8.3 gets both rows.
- **Q2-E2 [non-blocking]: how widgets learn the flavor** (dev hint, `FlavorBanner`) without calling `getIt`. Default: `App` puts `RepositoryProvider<AppConfig>.value` above `MaterialApp`, and widgets call `context.read<AppConfig>()`.

### Tests
A widget test for every widget (variants, callbacks, semantics, 48 dp targets, tooltips, reduce-motion). alchemist goldens from DESIGN.md §9 for `AppErrorView`, `EmptyStateView`, `OfflineBanner` and `OptionSheet` in light and dark, on phone and tablet.

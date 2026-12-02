# Phase 2 — Core

> Source: `project-overview.md` §15 phase 2; `DESIGN.md` §0 ("Building the theme (Phase 2, Core) → §2, §3, §4"), §3.8; `tech-stack.md`.
> Visual reference: "Weather App — UI" canvas and the Atmos design-system artifact (links in DESIGN.md §0).
> Status: slice A done (PR #2, follow-ups PR #3). Slice B done (PR #4). Slice C done (PR #5). Slice D done (PR #6). Slice E built 2026-12-02 on `feat/phase-2-shared-widgets`, awaiting review.

Phase 2 is large, so it ships in slices, each with its own review stop:

| Slice | Scope | Status |
|---|---|---|
| **A. Design foundation** | Tokens, typography + bundled fonts, theme extensions, `AppTheme` light/dark with component themes, weather SVGs + `WeatherIconMapper` | **Done** (PR #2) |
| **B. Errors & DI** | `Result`, `Failure`, exceptions, `guardResult`, get_it + injectable (`register_module.dart` moves to C, see P2.B6) | **Done** (PR #4) |
| **C. Networking & logging** | `register_module.dart`, Dio, interceptors (ApiKey → Retry → Talker → ErrorMapper), Talker `AppLogger`, `CrashReporter`, `AppBlocObserver`, global error handlers. Retrofit clients are per feature and arrive with their DTOs (Q2-C1) | **Done** (PR #5) |
| **D. l10n scaffold** | ARB files (EN + HI), `flutter gen-l10n`, locale wiring | **Done** (PR #6) |
| **E. Shared widgets** | `AppButton`, `AppIconButton`, `AppLoader`, `AppErrorView`, `EmptyStateView`, `OfflineBanner`, `FlavorBanner`, `SectionHeader`, `AppSnackBar`, `OptionSheet`, `ConfirmDialog`, goldens. Needs D for copy | **Built**, awaiting review |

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

## Slice C — networking and logging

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
- **Q2-C2 [non-blocking]:** retry policy as above (2 retries, no 429). Built as written (`NetworkPolicy`).
- **Q2-C3: resolved 2026-12-02, option 1 (accept the duplicate).** A bug thrown inside a Bloc event handler is reported twice. bloc 9 calls `onError`, so `AppBlocObserver` reports it as non-fatal. Then it **rethrows**, so `PlatformDispatcher.onError` reports it again as fatal. This only happens for real bugs: Blocs never `try/catch`, and use cases return `Result`. Options: (1) accept the duplicate (current); (2) have `AppBlocObserver` report only errors that aren't rethrown, which bloc doesn't expose, so it would mean dropping its report entirely and relying on the global handler (but then `addError` calls go unreported). You decided the duplicate is fine for now and not worth more effort.

### Decisions taken (while building)

| # | Decision | Why |
|---|---|---|
| P2.C1 | **`LogOnlyCrashReporter` has its own file** (`log_only_crash_reporter.dart`), next to the `CrashReporter` interface. | CLAUDE.md: one public class per file. |
| P2.C2 | **A reporter only reports; callers log.** The global handlers and `AppBlocObserver` log the error through Talker themselves, then call `CrashReporter`. `LogOnlyCrashReporter` adds only a *debug* trace ("Crash report not sent (fatal): …"). | Otherwise every crash is logged twice with the log-only reporter. When Crashlytics replaces it, crashes still show in the dev log viewer, because logging never depended on the reporter. |
| P2.C3 | `setCollectionEnabled({required bool enabled})` takes a **named** bool. Every method returns `Future<void>`. | `very_good_analysis` forbids positional bool parameters. Crashlytics' calls are async, so its implementation will fit as is. |
| P2.C4 | **`TalkerLogInterceptor` instead of `TalkerDioLogger`.** It writes talker_dio_logger's own `DioRequestLog` / `DioResponseLog` / `DioErrorLog` entries, but with redacted text. | `TalkerDioLogger` builds its message from `options.uri` internally, with no hook to redact. Reusing its log classes keeps the viewer's formatting and the package (tech-stack unchanged). |
| P2.C5 | **`redactApiKey`** (`core/network/redaction.dart`) hides every `appid=` value. It's applied to logged URLs, to Dio error messages and to the retry warnings. | Platform errors such as `HttpException` quote the full URL, so redacting only the URL wasn't enough. Tested end to end: no log entry contains the key. |
| P2.C6 | **The final error of a retried request is logged once**, and every attempt's request is logged. A flag on the shared `RequestOptions` does this, and each new request clears it. | dio_smart_retry sends a retry through the whole chain again. Without the flag, the last error was logged once per attempt (3 times). |
| P2.C7 | **`createDio`** (`core/network/dio_factory.dart`) builds the chain, and `RegisterModule.dio` only calls it. Timeouts and retry rules live in **`NetworkPolicy`**. `createDio` takes `retryDelays`, which only tests change (to zero). | The chain is tested exactly as the app builds it, without 4 s of real delays per retry test. One place holds the numbers. |
| P2.C8 | **`DioExceptionType.transformTimeout`** (new in dio 5.11, not in the mapping above) → `ServerException`, not retried. Dio's catch-all `unknown` → `ServerException` too. | Both mean the body arrived but couldn't be read, which `ServerException` already covers ("a payload that couldn't be parsed"). The switches are exhaustive, so the next new type will be a compile error. |
| P2.C9 | `ApiKeyInterceptor` also **removes `lang`** and **overwrites `units`** if a caller passes them. | It enforces D2 and D3 at the one place every request goes through. |
| P2.C10 | The shared data-source helper is **`guardRequest`** (`core/network/guard_request.dart`). It rethrows the mapped `AppException` and **keeps the original stack trace**. It doesn't catch anything except `DioException`. | It's the counterpart of `guardResult` one layer down. |
| P2.C11 | The log level is set with `TalkerLoggerSettings(level:)`, which filters both the console and the in-app history. `AppLogger` has its own console sink, the same as talker_flutter's (`developer.log` on Apple platforms, `debugPrint` elsewhere). That sink is the only place that writes to the console. | `TalkerFlutter.init` can't take a log level. Its default `print` output shows ANSI codes in Xcode. |
| P2.C12 | `AppLogger.talker` is public, for the integrations that need the raw Talker (Dio logger, Bloc observer, the Phase 4 log viewer). `RegisterModule` also registers `Talker` itself, as the spec says. | One Talker, shared and tested (`getIt<AppLogger>().talker` is `getIt<Talker>()`). |
| P2.C13 | `@InjectableInit(ignoreUnregisteredTypes: [AppConfig])`. | `AppConfig` is registered by hand, so the generator's "unregistered type" warning was noise. |
| P2.C14 | Both global handlers report **fatal**. `PlatformDispatcher.onError` returns `true` (handled). `FlutterError.presentError` isn't called. | This follows Crashlytics' recommended setup. The error is already in the Talker log, so presenting it again would print it twice. |

### Deferred to the phase that adds the first DTOs (Phase 5)
- **A payload with the wrong shape isn't a `DioException`.** Retrofit's generated code calls `fromJson` after Dio returns, so a missing or mistyped field throws a `TypeError` or `CheckedFromJsonException` outside the interceptors. `guardRequest` lets it through, and `guardResult` rethrows a `TypeError` (an `Error`) to the global handler instead of returning `ServerFailure`. Decide in Phase 5, with real DTOs, whether `guardRequest` should turn these into `ServerException`.

### Deliverables
- [x] `lib/core/monitoring/app_logger.dart`: `AppLogger` (`debug`/`info`/`warning`/`error`), `levelFor(Flavor)`, `createTalker(Flavor)`
- [x] `lib/core/monitoring/crash_reporter.dart` + `log_only_crash_reporter.dart` (registered as `CrashReporter`, both flavors)
- [x] `lib/core/monitoring/app_bloc_observer.dart`: extends `TalkerBlocObserver`, reports `onError`
- [x] `lib/core/monitoring/global_error_handlers.dart`: `installGlobalErrorHandlers`
- [x] `lib/core/network/interceptors/`: `api_key_interceptor.dart`, `talker_log_interceptor.dart`, `error_mapper_interceptor.dart`
- [x] `lib/core/network/`: `network_policy.dart`, `dio_factory.dart`, `redaction.dart`, `guard_request.dart`
- [x] `lib/core/di/register_module.dart`: `Talker`, `Dio` (+ regenerated `injection.config.dart`)
- [x] `lib/bootstrap.dart`: handlers and `Bloc.observer` installed right after DI registration, before anything else resolves and before `runApp`

### Tests
`http_mock_adapter` against the real Dio + interceptor chain.
- [x] `test/core/network/dio_factory_test.dart`: base URL and timeouts; interceptor order; default retry policy; `appid` / `units` added and `lang` absent; 401/404/429/400 → their exception with **no retry**; 5xx, connection error and timeout → **2 retries** then the right exception; success on a retry; every attempt logged and the final error once; **no log entry contains the key**, even when the error quotes the URL
- [x] `test/core/network/interceptors/`: one file per interceptor (mapping table for every `DioExceptionType` and status, pass-through of mapped and cancelled errors, redacted request/response/error entries, an unmodifiable query map)
- [x] `test/core/network/network_policy_test.dart`, `redaction_test.dart`, `guard_request_test.dart`
- [x] `test/core/monitoring/app_logger_test.dart`: levels per method, error and stack kept, level per flavor (prod drops everything below error), console sink per platform
- [x] `test/core/monitoring/log_only_crash_reporter_test.dart`, `app_bloc_observer_test.dart`, `global_error_handlers_test.dart` (both handlers log, report fatal, and `PlatformDispatcher.onError` returns true)
- [x] `test/core/di/injection_test.dart`: one shared Talker, `LogOnlyCrashReporter` as `CrashReporter`, one Dio on the configured base URL, the Bloc observer, the prod log level

### Done when
- [x] `dart run build_runner build --delete-conflicting-outputs` produces no diff
- [x] `dart format --set-exit-if-changed lib test integration_test` passes
- [x] `flutter analyze` reports zero issues
- [x] `very_good test --coverage --min-coverage 80` passes (226 tests; every new file 100 %)
- [x] `flutter build apk --debug --flavor dev -t lib/main_dev.dart` succeeds

---

## Slice D — l10n scaffold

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

### Decisions taken (while building)

| # | Decision | Why |
|---|---|---|
| P2.D1 | `l10n.yaml` also sets **`required-resource-attributes: true`**: every English key has an `@key` with a `description` (placeholders get a `type` and an `example`). The Hindi file has messages only. | The generator then refuses a key without context, so whoever translates next knows what each string is for. Metadata lives once, in the template; a test checks the Hindi file carries none. |
| P2.D2 | **`use-named-parameters: true`**: `l10n.highLow(high: '31°', low: '21°')`. | Two `String` placeholders in a row are easy to swap silently with positional arguments. |
| P2.D3 | **`header: "// coverage:ignore-file"`** and `format: true`. `lib/core/l10n/gen/**` is excluded from analysis. | The same treatment as the other committed generated code (freezed, injectable and flutter_gen already carry `coverage:ignore-file`). Without it, the ~130 generated getters nobody calls yet would count against coverage. The ARB tests cover the content instead. |
| P2.D4 | `pubspec.yaml` gets **`flutter: generate: true`**. | Flutter 3.47's `gen-l10n` refuses to run without it. It also regenerates the strings on `flutter run` / `build`, so an edited ARB can't ship with stale Dart. |
| P2.D5 | **`favoritesCount` is `{count} of {max}`**, not `{count} of 10`. DESIGN.md §8.2 is updated (v1.3). | The limit is D6, enforced in a use case. A literal 10 in two ARB files would be a second copy that could drift. |
| P2.D6 | **Failure copy keys are named after the failure**: `errorNetworkTitle` / `…Body`, `errorUnauthorized…` (+ `errorUnauthorizedDevHint`), `errorNotFound…`, `errorRateLimit…`, `errorLocationServiceDisabled…`, `errorLocationPermanentlyDenied…`, and `errorGeneric…` for `ServerFailure` and `UnknownFailure`. Actions reuse `retry`, `searchAgain`, `turnOnLocation`, `openSettings` and `searchCity` instead of one key per failure. | `AppErrorView`'s exhaustive switch (slice E) reads straight across. The §8.3 actions repeat, so separate keys per failure would only duplicate copy. Q2-E1's two extra rows (`CacheFailure`, `LocationPermissionDeniedFailure`) arrive with slice E. |
| P2.D7 | `l10n.dart` **re-exports** `AppLocalizations`, so widgets import one file. | One import for both `context.l10n` and the type. |
| P2.D8 | The copy rules are tested on **every locale**, not just English: no `!`, and a title (`…Title` key) is one sentence with no closing full stop (`.`, `?`, `!` and the danda `।` end a sentence). | Hindi uses `!` and full stops too, and checking both costs nothing. |

### Deliverables
- [x] `l10n.yaml`, and `flutter: generate: true` in `pubspec.yaml`
- [x] `lib/core/l10n/arb/app_en.arb` (67 keys, each with a description) and `app_hi.arb`
- [x] `lib/core/l10n/gen/` (generated, committed): `app_localizations.dart`, `_en.dart`, `_hi.dart`
- [x] `lib/core/l10n/l10n.dart`: `context.l10n`, re-exporting `AppLocalizations`
- [x] `lib/app/app.dart`: generated delegates and `supportedLocales` (en, hi); `locale` null
- [x] `analysis_options.yaml`: excludes `lib/core/l10n/gen/**`
- [x] DESIGN.md §8.2 synced (v1.3)

### Tests
- [x] `test/core/l10n/arb_test.dart`: every `app_*.arb` in the folder is found and declares its own `@@locale`; translations have exactly the template keys; template messages use exactly the placeholders they declare; translations use the same placeholders as the template (top-level ICU arguments, so plurals work later); translations carry no metadata; copy rules (no `!`, one-sentence titles). Checked by breaking the Hindi file four ways: each test failed as expected.
- [x] `test/core/l10n/l10n_test.dart`: a widget reads `context.l10n` in en and hi, including named-placeholder messages
- [x] `test/app/app_test.dart`: the generated delegates, `[en, hi]` and a null `locale`; the device locale `hi_IN` resolves to hi, `en_IN` to en, and `fr_FR` falls back to en

### Done when
- [x] `flutter gen-l10n` and `dart run build_runner build --delete-conflicting-outputs` produce no diff
- [x] `dart format --set-exit-if-changed lib test integration_test` passes
- [x] `flutter analyze` reports zero issues
- [x] `very_good test --coverage --min-coverage 80` passes (240 tests; every new file 100 %)
- [x] `flutter build apk --debug --flavor dev -t lib/main_dev.dart` succeeds

### For your review
- **Hindi copy** in `app_hi.arb`. The §8.2 rows are as DESIGN.md gives them. The ones I wrote: the 13 condition labels, the §8.3 error copy and the common actions. Two worth a look: `condThunderstorm` ("गरज के साथ तूफ़ान") and `condMist` / `condHaze` / `condFog` ("हल्का कोहरा" / "धुंध" / "कोहरा").

---

## Slice E — shared widgets

> Source: DESIGN.md §5.1, §7, §8.3, §9. Depends on slice D.

### Scope (all in `lib/core/widgets/`, one widget per file)
`AppButton` (primary / secondary / text, `isLoading`, `expanded`), `AppIconButton` (required `tooltip`, `tonal`), `AppLoader` (a generic `Skeletonizer` wrapper themed with Atmos; the caller passes the placeholder data, because `WeatherBundle.placeholder()` only arrives in Phase 5), `AppErrorView` (takes a `Failure` and maps it to §8.3 copy with an exhaustive switch; shows the dev hint only in the dev flavor), `EmptyStateView`, `OfflineBanner` (slides in with `motion-base`, announced once), `FlavorBanner`, `SectionHeader`, `showAppSnackBar`, `OptionSheet<T>`, `ConfirmDialog`. `AdaptiveScaffold` stays in Phase 4 (it lives in `app/view` and needs the router).

### Open questions
- **Q2-E1: built as the default.** DESIGN.md §8.3 had no copy for `CacheFailure` or `LocationPermissionDeniedFailure`. `CacheFailure` uses the generic "Something went wrong" row. `LocationPermissionDeniedFailure` → "Location access needed" / "Allow location to see weather where you are, or search for a city." / "Allow location · Search a city" (new key `allowLocation`). DESIGN.md §8.3 has both rows (v1.4).
- **Q2-E2: built as the default.** `App` puts `RepositoryProvider<AppConfig>.value` above `MaterialApp`, and `AppErrorView` calls `context.read<AppConfig>()` (provider allows `read` in `build`; checked). `FlavorBanner` takes the `Flavor` as a parameter, because `App` already holds the config.
- **Q2-E3: resolved 2026-12-02, built as is.** DESIGN.md §5.1 said "96 illustration (cloud-off icon in `surface-2` circle 120)", which doesn't say what the 96 is. The Atmos design system's State views card says a **56 icon in a 120 circle, max width 320**, and that's what's built; DESIGN.md §5.1 now says so. The title keeps DESIGN.md's `title` style (17/24), not the design system's `title-lg`; you confirmed this.

### Decisions taken (while building)

| # | Decision | Why |
|---|---|---|
| P2.E1 | **`AppErrorView(failure:, onAction:)` reports an `ErrorAction`** (`retry`, `search`, `requestLocationPermission`, `enableLocationService`, `openAppSettings`). The view picks the icon, copy and button labels with one exhaustive `switch`. The screen decides what each action does. | Failure → copy stays in one place (CLAUDE.md), and the view needs no router or location service. "Search again" and "Search a city" are two labels for one action (`search`). |
| P2.E2 | **Icons per failure:** `search_off` for `NotFoundFailure`, `location_off` for the three location failures, `cloud_off` for the rest. | DESIGN.md names only cloud-off. A cloud-off icon over "Location services are off" would contradict the title. |
| P2.E3 | **Component measurements are named constants on the widget** (`AppButton.height` 52 / `iconSize` 20, `EmptyStateView.iconWellSize` 120 / `iconSize` 56 / `maxContentWidth` 320, `OfflineBanner.minHeight` 36 / `iconSize` 18). No new token file. | They belong to one component each, the same pattern as `AppTheme.navigationBarHeight`. Spacing, radius, colour and type still come from the tokens. |
| P2.E4 | **`AppDurations.snackBar` (4 s) and `snackBarWithAction` (6 s)** are added, and DESIGN.md §3.9 lists them. `showAppSnackBar` sets **`persist: false`** and **replaces** a showing snackbar instead of queueing. | CLAUDE.md: no `Duration` in widgets. Since Flutter 3.32 a snackbar with an action stays until dismissed; Atmos wants 6 s. Flutter still never times one out while a screen reader is on. Queueing would stack repeated feedback such as the favourites limit. |
| P2.E5 | **`AppIconButton` says its label once.** The tooltip is shown on long press but excluded from semantics, and the label comes from `Icon.semanticLabel`. | A plain `IconButton(tooltip:)` exposes a semantics *tooltip* with no label. DESIGN.md §3.8 asks for a label, and setting both would read it twice. |
| P2.E6 | **`AppButton.isLoading`** keeps the enabled colours and ignores taps. The label stays laid out (invisible, so the width holds) and in semantics, followed by "Loading". | A null `onPressed` would flip the button to disabled colours mid-action. "Never disable silently" (design system). |
| P2.E7 | **`AppLoader`** reads "Loading" (new key `loading`) and hides the placeholder values from screen readers. Under reduce motion the bones are still `surface-2` (`SolidColorEffect`). The tree keeps its shape when `enabled` flips. | Placeholder data read aloud as real weather would mislead. Shimmer is motion. |
| P2.E8 | **`OfflineBanner(visible:)` stays in the tree.** It reveals from the top edge (`AnimatedAlign`, `motion-base`), is excluded from semantics while hidden, and announces with `SemanticsService.sendAnnouncement` when first built visible and on each hidden → visible change. | One announcement per time the device goes offline, not per rebuild. `SemanticsService.announce` is deprecated in Flutter 3.47. |
| P2.E9 | **`FlavorBanner`** sits in `MaterialApp.builder`, above the navigator, with its text from ARB `devRibbon` ("DEV" in both languages) and the `overline` style. | It stays on every route. CLAUDE.md: no string literals in widgets. |
| P2.E10 | **`SectionHeader` uppercases English only**, and screen readers get the sentence-case title. | DESIGN.md §3.4. Some screen readers spell all-caps words letter by letter. |
| P2.E11 | **`showOptionSheet<T>` and `showConfirmDialog`** are top-level functions (the design system's naming, like `showAppSnackBar`). `OptionSheetItem<T>` has its own file. The sheet uses Flutter 3.35+'s `RadioGroup` and closes with `Navigator.pop` after `motion-fast` (zero under reduce motion). `showConfirmDialog` returns `true` only on confirm. | CLAUDE.md bans `Navigator.push`; popping a modal you opened is the standard way to return its value. `RadioListTile.groupValue` is deprecated. |
| P2.E12 | **Golden setup:** `test/flutter_test_config.dart` runs alchemist with platform goldens off when `CI` is set. Both `goldens/ci/` (text as blocks) and `goldens/macos/` (real fonts, for review) are committed. Each scenario is a `GoldenFrame`: a device-sized `MaterialApp` with its own navigator, so the option sheet opens inside its frame. `dart_test.yaml` declares the `golden` tag. | alchemist 0.15 builds on the `material_ui` package, so its `ThemeData` isn't Flutter's: the Atmos theme goes on our own `MaterialApp`, not the alchemist config. `goldenTest` calls are `unawaited` because the `very_good test` bundle calls `main()` inside a synchronous `group`. That bundle finds goldens by file name, so **golden file names must be unique across the suite**. |
| P2.E13 | **Test helpers** live in `test/helpers/`: `pumpApp` (theme, locale, flavor, text scale, reduce motion) and `GoldenFrame` / `GoldenDevice`. | Every widget test from Phase 4 on needs the same host. |

### Deliverables
- [x] `lib/core/widgets/`: `app_button.dart`, `app_icon_button.dart`, `app_loader.dart`, `app_error_view.dart`, `error_action.dart`, `empty_state_view.dart`, `offline_banner.dart`, `flavor_banner.dart`, `section_header.dart`, `app_snack_bar.dart`, `option_sheet.dart`, `option_sheet_item.dart`, `confirm_dialog.dart`
- [x] `lib/app/app.dart`: `RepositoryProvider<AppConfig>` and `FlavorBanner` in `MaterialApp.builder`
- [x] `lib/app/theme/tokens/app_durations.dart`: `snackBar`, `snackBarWithAction`
- [x] ARB (en + hi): `errorLocationPermissionDeniedTitle` / `…Body`, `allowLocation`, `loading`, `devRibbon` (+ regenerated `lib/core/l10n/gen/`)
- [x] `test/flutter_test_config.dart`, `dart_test.yaml`, `test/helpers/`
- [x] DESIGN.md §3.9, §5.1, §8.2 note, §8.3 synced (v1.4)

### Tests
- [x] A widget test file per widget in `test/core/widgets/` (variants, callbacks, semantics, 48 dp targets via `meetsGuideline`, tooltips, reduce motion, 2.0× text scale), 93 tests. Highlights: every `Failure` → copy, icon and action through a table; the dev hint only in dev and only for 401; the banner's announcement once per offline transition and not on a theme change; the sheet still open 1 ms after a tap with animations on and closed with them off.
- [x] `test/app/app_test.dart`: the config is readable below `MaterialApp`; the ribbon sits above the navigator in dev and is absent in prod
- [x] `test/app/theme/tokens/app_durations_test.dart`: snackbar times
- [x] Goldens (`test/goldens/core/widgets/`): `AppErrorView` (offline, 401 with dev hint, two actions) and `EmptyStateView` (no actions, two actions) on phone and tablet; `OfflineBanner` at phone and tablet widths; `OptionSheet` open on phone and tablet. Each in light and dark. All 12 checked by eye in the `macos/` set.

### Done when
- [x] `flutter gen-l10n` and `dart run build_runner build --delete-conflicting-outputs` produce no diff
- [x] `dart format --set-exit-if-changed lib test integration_test` passes
- [x] `flutter analyze` reports zero issues
- [x] `very_good test --coverage --min-coverage 80` passes (361 tests, goldens included; 100 % line coverage overall)
- [x] `flutter build apk --debug --flavor dev -t lib/main_dev.dart` succeeds

### Review (2026-12-02)
- **Hindi copy** for the five new keys approved: `errorLocationPermissionDeniedTitle`, `errorLocationPermissionDeniedBody`, `allowLocation`, `loading`, and `devRibbon` (kept as "DEV").
- **Q2-E3** resolved: the title stays `title`.

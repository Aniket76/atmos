# Spec F1-splash: Splash and bootstrap

> Source: project-overview.md §4 F1, §5, §6 (flows 1–2), §8, §9, §10, §11, §12, §13, §15 · DESIGN.md §3.1, §3.8, §4.4, §6.1, §6.11, §7 · CLAUDE.md "Identity & environment", "DI", "Routing" · Status: draft · Written: 2026-12-02

## 1. Goal

From a cold start the user sees one calm native splash (the app mark on `bg`, no text, no spinner) until the first real screen is ready. Their saved theme and language are on that first frame, so nothing flickers. The router then picks the start screen: Onboarding on first launch, the main shell (Home tab) after that. In the template, this feature shows how a production Flutter app starts up: flavor entry points, validated env config, DI with pre-resolved async dependencies, global error handlers, the native splash held over an async start, and a guarded first route (§1 rows "Flavors, environment config, crash reporting", "Route guards and typed route arguments" and "App-wide state").

## 2. Scope

**In:**
- Native splash with `flutter_native_splash`, the same for both flavors: light and dark backgrounds, the centred 120 dp mark, and the Android 12+ variant (DESIGN.md §6.1).
- `FlutterNativeSplash.preserve` at the start of `bootstrap()`, and one `remove()` after the start route's first frame has been drawn. Both go through a thin `NativeSplash` abstraction so they can be tested.
- Finishing `bootstrap.dart`'s fixed startup order (§4 below), including loading saved settings before `runApp`.
- The start-up read path for settings: the `AppSettings` entity, `SettingsRepository.getSettings()`, the `GetSettings` use case, the settings local data source reading `PreferencesStore`, and `AppSettingsCubit` built with the loaded settings as its initial state.
- `App` moves to `MaterialApp.router`, with `themeMode` and `locale` taken from `AppSettingsCubit`. `FlavorBanner` stays in `builder`.
- The start-up read path for onboarding: the `OnboardingRepository.isCompleted()` contract, the `GetOnboardingStatus` use case and its local data source.
- `AppRouter`: the root routes `OnboardingRoute` (`/onboarding`) and `MainShellRoute` (`/`), plus `OnboardingGuard` using `resolver.redirectUntil(OnboardingRoute())` on the shell.
- Tests for all of the above (§14).

**Out (deferred):**
- Onboarding screen content, permission flow, `CompleteOnboarding`, `OnboardingCubit`: F2 / Phase 4.
- Settings page, pickers, `UpdateUnits` / `UpdateThemeMode` / `UpdateLocale`, home city use cases: F8 / Phase 4.
- Main shell UI (`AdaptiveScaffold`, tabs, rail) and tab content: Phase 4 (shell), Phase 5–7 (tabs).
- `Firebase.initializeApp` and a Crashlytics `CrashReporter`: wait until the Firebase projects exist (Phase 1 P1.1, Phase 2 decision of 2026-12-02). §4 keeps a marked place for that step.
- Launcher icons and the DEV icon badge (`flutter_launcher_icons`): Phase 8.
- Lottie: Phase 8. The integration test (`app_flow_test.dart`) and CI: Phase 9.
- Deep links into a route other than the start route: not in v1.

## 3. Dependencies

Already built and assumed:
- **Phase 1:** `main_dev.dart` / `main_prod.dart` → `bootstrap(Flavor)`, native flavors, Firebase slots (`android/app/src/{dev,prod}/`, `ios/config/{dev,prod}/`, both empty today).
- **Phase 2:** `AppConfig.fromEnvironment` (fails fast on missing env), `configureDependencies(config)`, `AppLogger`, `CrashReporter` and `LogOnlyCrashReporter`, `installGlobalErrorHandlers`, `AppBlocObserver`, `AppTheme.light()` / `dark()`, `AppDurations.base` / `baseCurve`, l10n (`AppLocalizations`, en + hi), `FlavorBanner`, `registerFontLicenses()`, `AppPalette.bgLight` / `bgDark` / `primaryLight`.
- **Phase 3:** `SharedPreferencesWithCache` registered `@preResolve` (loaded before `runApp`), `PreferencesStore` (synchronous reads, `CacheException` on a failed write), `PreferenceKey` (`units`, `themeMode`, `locale`, `onboardingCompleted`, `homeCity`), `AppDatabase.open()` (lazy, opened on a background isolate by the first query).

Missing in the codebase. F1 needs these, and they are Phase 4 items (see Open question 1):
- `lib/app/router/` holds only `guards/.gitkeep`. There is no `AppRouter`, no `app_router.gr.dart` and no `OnboardingGuard`.
- `lib/features/settings/` and `lib/features/onboarding/` hold only `.gitkeep`. There is no `AppSettings`, `GetSettings`, `AppSettingsCubit` or `GetOnboardingStatus`.
- `lib/app/view/` holds only `.gitkeep`. There is no `MainShellPage`. There is no `OnboardingPage` either.
- There is no `flutter_native_splash` config and no splash image. `assets/images/` is empty, and the default Flutter `launch_background` / `LaunchScreen.storyboard` are still in place.
- The design artboard PNGs (`.claude/docs/design/screens/*.png`, including `Splash`, `SplashDark` and `AppIcons`) are not in the repo. Only the canvas link in DESIGN.md §0 exists.

## 4. User stories and acceptance criteria

**US-1: Native splash covers start-up.**
- AC-1.1 Given a cold start in light system mode, when the app process starts, then the native splash shows background `#F4F6F8` (`bg` light) with the mark centred at 120 dp: the sun-and-cloud glyph from `partly_cloudy_day.svg` on a `primary` (`#1F5F8B`) rounded square. There is no text and no spinner.
- AC-1.2 Given dark system mode, then the background is `#0B131B` (`bg` dark) and the mark is the same.
- AC-1.3 Given Android 12 or later, then the system splash shows the same mark on the same `bg` colours, and the circular mask does not clip the rounded square (§13).
- AC-1.4 Given either flavor, then the splash is the same. Only the launcher icon differs by flavor, and that is Phase 8.
- AC-1.5 The splash colours in the `flutter_native_splash` config equal `AppPalette.bgLight` and `AppPalette.bgDark` (checked by a test, §14).

**US-2: Bootstrap runs in a fixed order before the first frame.**
- AC-2.1 `bootstrap(flavor)` runs these steps in this order, and `runApp` is the last of them:
  1. `WidgetsFlutterBinding.ensureInitialized()`, then `NativeSplash.preserve(binding)`.
  2. `registerFontLicenses()`.
  3. `AppConfig.fromEnvironment(flavor)`. Missing env throws `StateError` (existing behaviour).
  4. *(Reserved, not built now)* `Firebase.initializeApp()` for the flavor.
  5. `await configureDependencies(config)`. This includes `@preResolve` SharedPreferences.
  6. `installGlobalErrorHandlers(logger, crashReporter)` and `Bloc.observer = AppBlocObserver`.
  7. `await getIt<GetSettings>()()` → `AppSettings`.
  8. `runApp(App(config: config, initialSettings: settings))`.
- AC-2.2 Given an uncaught error after step 6, then it is logged through `AppLogger` and reported through `CrashReporter` as fatal (existing handlers).
- AC-2.3 `AppDatabase` is **not** opened eagerly. Registration stays lazy and the first query opens it off the main isolate (Phase 3 code, see Open question 3).
- AC-2.4 No step reads `kDebugMode`. Flavor-only behaviour is gated on `AppConfig.flavor`.

**US-3: Saved settings apply on the first frame (no flicker).**
- AC-3.1 Given `themeMode = dark` is saved and the system is light, when the first Flutter frame is drawn, then `MaterialApp.router.themeMode` is `ThemeMode.dark`. No frame is drawn with the light theme.
- AC-3.2 Given `locale = hi` is saved and the device is in English, then the first frame uses `Locale('hi')`.
- AC-3.3 Given no saved settings, then `AppSettings` is: units `metric`, theme `system`, locale `null` (follow the device: en or hi, else en).
- AC-3.4 Given a saved value that doesn't parse (for example `themeMode = "purple"`), then that field falls back to its default, a warning is logged, and the other fields keep their saved values.
- AC-3.5 Given `GetSettings` returns `Err(CacheFailure)`, then bootstrap uses `AppSettings.defaults`, logs the failure, and still calls `runApp`.
- AC-3.6 `AppSettingsCubit`'s initial state equals the `AppSettings` passed in, and creating the cubit emits nothing.

**US-4: The router picks the start screen.**
- AC-4.1 Given `onboardingCompleted` is unset or `false`, when the app starts, then `OnboardingGuard` calls `resolver.redirectUntil(const OnboardingRoute())` and the first screen is Onboarding (`/onboarding`).
- AC-4.2 Given `onboardingCompleted = true`, then the guard calls `resolver.next(true)` and the first screen is the main shell (`/`) on its default Home tab.
- AC-4.3 Given the guard redirected, when Onboarding later completes (F2), then `redirectUntil` resumes navigation to the main shell. F1 only wires the guard; F2 drives the completion.
- AC-4.4 Navigation uses `context.router` / the auto_route resolver only, never `Navigator.push`.

**US-5: The splash is removed once, at the right time.**
- AC-5.1 Given bootstrap finished, when the start route (Onboarding or main shell) has drawn its first frame, then `NativeSplash.remove()` is called exactly once.
- AC-5.2 `remove()` is never called before the guard has resolved, so no blank or default-coloured frame is shown between the splash and the first screen.
- AC-5.3 Later navigation (pushes, tab changes, theme or locale changes) never calls `remove()` again.

**US-6: Flavor chrome is present from the first frame.**
- AC-6.1 Given the dev flavor, then the first frame of the start route shows the DEV ribbon (`FlavorBanner` in `MaterialApp.router.builder`, above the navigator). The prod flavor shows none.

## 5. Screens and states

**Splash (native, no route).** Artboards: `Splash` (light), `SplashDark`, and the `AppIcons` reference board (DESIGN.md §6.11).

| Platform | Look |
|---|---|
| iOS (all) and Android < 12 | Full-screen `bg` colour, mark image centred, 120 dp |
| Android 12+ | System splash API: `bg` colour, mark as the splash icon (288 dp canvas, mark centred inside the 192 dp safe circle) |
| Light / dark | Follows the **system** appearance (the native splash can't read saved preferences, §13) |

- There is no layout by breakpoint. Phones and tablets get the same centred mark.
- States: only "showing" and then "removed". There is no loading, error, empty, stale or offline state, because the native layer has no text and no spinner (§6.1).

**First Flutter frame.** This is the start route, not a new screen:
- `/onboarding`: the Onboarding page (built in F2). Until F2 exists, see Open question 1.
- `/`: the main shell with its default Home tab (built in Phase 4).

No new widgets are added in `core/widgets`.

## 6. Domain

All pure Dart: no Flutter `ThemeMode` / `Locale` in the domain.

New, in the settings feature (`lib/features/settings/domain/`):
- `entities/app_settings.dart`: `@freezed AppSettings { required Units units, required AppThemeMode themeMode, AppLanguage? language }`, with `static const defaults = AppSettings(units: Units.metric, themeMode: AppThemeMode.system, language: null)`. A `null` language means follow the device.
- Enums, in the same folder, one per file: `Units { metric, imperial }`, `AppThemeMode { system, light, dark }`, `AppLanguage { en, hi }` (Open question 4).
- `repositories/settings_repository.dart`: `abstract interface class SettingsRepository { Future<Result<AppSettings>> getSettings(); }`. Phase 4 adds the update methods.
- `usecases/get_settings_use_case.dart`: `@injectable class GetSettings { Future<Result<AppSettings>> call(); }`.

New, in the onboarding feature (`lib/features/onboarding/domain/`):
- `repositories/onboarding_repository.dart`: `Future<Result<bool>> isCompleted();`. F2 adds `complete()`.
- `usecases/get_onboarding_status_use_case.dart`: `@injectable class GetOnboardingStatus { Future<Result<bool>> call(); }`.

Existing and unchanged: `Result<T>` / `Success` / `Err`, sealed `Failure` (only `CacheFailure` is reachable here).

There is no pure logic beyond parsing (§7). Domain coverage is 100%.

## 7. Data

There are no endpoints. Nothing touches the network during start-up.

SharedPreferences (through `PreferencesStore` only):

| `PreferenceKey` | Stored | Parsed to | Missing or unparseable |
|---|---|---|---|
| `units` | `"metric"` / `"imperial"` | `Units` | `Units.metric` |
| `themeMode` | `"system"` / `"light"` / `"dark"` | `AppThemeMode` | `AppThemeMode.system` |
| `locale` | `"en"` / `"hi"` | `AppLanguage` | `null` (follow the device) |
| `onboardingCompleted` | bool | bool | `false` |

New files:
- `features/settings/data/datasources/settings_local_data_source.dart`: `@lazySingleton SettingsLocalDataSource(PreferencesStore)`, with `AppSettings read()` (synchronous, since the cache is pre-loaded). It parses each field on its own and falls back per field. An unparseable value logs a warning through `AppLogger` and is not thrown.
- `features/settings/data/repositories/settings_repository_impl.dart`: `@LazySingleton(as: SettingsRepository)`. It wraps the data source, and an unexpected exception (`CacheException`) becomes `Err(CacheFailure)`.
- `features/onboarding/data/datasources/onboarding_local_data_source.dart` and `.../repositories/onboarding_repository_impl.dart`: the same pattern, `getBool(PreferenceKey.onboardingCompleted) ?? false`.

There are no Drift tables, no migrations and no cache rules. D1 and D7 don't apply (§12). `AppDatabase` stays lazy.

No DTOs and no mappers: the values are primitive strings, and the enum parsing lives in the data source. If Phase 4 introduces a settings mapper, this moves there.

## 8. State management

**`AppSettingsCubit`** (app-wide Cubit, `features/settings/presentation/cubit/`):
- State: the `AppSettings` entity itself, or a freezed `AppSettingsState(settings)` if Phase 4 needs more fields. F1 assumes the plain entity (Open question 5).
- Constructor: `AppSettingsCubit(@factoryParam AppSettings initial, …)` → `super(initial)`. It is registered `@injectable`. Phase 4 adds the update use cases as constructor arguments.
- Provided in `App`: `BlocProvider(create: (_) => getIt<AppSettingsCubit>(param1: initialSettings))`, above `MaterialApp.router`.
- F1 flow: nothing is emitted. The initial state is the loaded settings (AC-3.6).
- Presentation maps the state with exhaustive `switch`: `AppThemeMode` → `ThemeMode`, `AppLanguage?` → `Locale?`.

No other Bloc. `OnboardingGuard` calls `GetOnboardingStatus` directly. It is a router guard, not a widget, and is registered `@lazySingleton` and passed to `AppRouter` through DI.

## 9. Navigation

- `lib/app/router/app_router.dart`: `@AutoRouterConfig() class AppRouter extends RootStackRouter`, `@lazySingleton`, taking `OnboardingGuard` in its constructor. Generated file: `app_router.gr.dart` (committed).
- Routes in F1:
  - `OnboardingRoute`, path `/onboarding`, no arguments.
  - `MainShellRoute`, path `/`, `initial: true`, `guards: [onboardingGuard]`. Its child tab routes (`/home`, `/favorites`, `/settings`) are added in Phase 4.
- `lib/app/router/guards/onboarding_guard.dart`: `class OnboardingGuard extends AutoRouteGuard`. In `onNavigation`, an exhaustive `switch` on `await getOnboardingStatus()`:
  - `Success(value: true)` → `resolver.next(true)`.
  - `Success(value: false)` → `resolver.redirectUntil(const OnboardingRoute())`.
  - `Err()` → redirect to onboarding (safe default) and log.
- Entry: `App` builds `MaterialApp.router(routerConfig: getIt<AppRouter>().config(...))`. The router is resolved once, outside `build` (Open question 6).
- Exit: none. Leaving Onboarding is F2.
- No typed non-serializable arguments in F1.

## 10. Copy and localization

No user-facing strings. The splash has no text (DESIGN.md §6.1), and the guard and bootstrap show no UI. **No new ARB keys.**

The app display names "Weather" and "Weather Dev" are native (Phase 1) and are not ARB strings.

## 11. Accessibility

- Native splash: decorative and not focusable. Screen readers get the OS launch announcement only. No semantics work.
- First frame: the start route's own semantics (F2 / Phase 4). F1 must not add a semantics node or focus trap between the splash and the first route.
- Text scale (1.3 / 1.6 / 2.0): not applicable to the native splash, and the mark is a fixed-size image. The first Flutter frame inherits the system text scale through `MediaQuery`, unchanged.
- Reduce motion: the splash has no custom animation. Android 12's system exit animation is left at the OS default. `themeAnimationDuration` stays `AppDurations.base`. A theme change from settings respects `disableAnimations` through `AppDurations.resolve`, but on the first frame nothing animates, because the theme is already correct.
- Contrast: the mark's white glyph on `primary` passes ≥ 3:1 as non-text UI (DESIGN.md §3.8 / §6.1). The splash has no text.

## 12. Decisions that apply

- **D1–D7:** none apply directly. Start-up makes no weather fetch, and Home's cache-first load is F3. D2 and D3 are respected because units and language are read only as local preferences, with no fetch.
- **CLAUDE.md, "Identity & environment":** env values are read only in `core/config/env.dart`, the API key is never logged, and flavor gating uses `AppConfig.flavor`, never `kDebugMode`.
- **"DI":** third-party instances go in `RegisterModule`. The only `getIt` calls are in `bootstrap.dart`, `BlocProvider(create:)` and the one router instance in `App`.
- **"Routing":** auto_route, typed routes, `OnboardingGuard` with `redirectUntil`, `context.router` only.
- **"Error handling":** no `try/catch` in the cubit, guard or widgets. Every `Result` is read with an exhaustive `switch`.
- **"Domain is pure Dart":** `AppSettings` uses domain enums, not `ThemeMode` / `Locale`.
- **"Device/platform access only through abstractions":** `NativeSplash` wraps `flutter_native_splash`, like `NetworkInfo` and `LocationService`.
- **"Don't edit native flavor config outside Phase 1":** the splash generator writes native launch resources (drawables, `styles.xml`, `LaunchScreen.storyboard`, `Info.plist` keys), not flavor config such as Gradle, xcconfigs, schemes or the Firebase phase. Assumed allowed (Open question 7).
- **"No raw values in widgets":** the splash hex values live in the generator config, not in a widget, and a test ties them to `AppPalette`.

## 13. Edge cases and errors

| Case | Behaviour |
|---|---|
| Missing `OPENWEATHER_*` define | `AppConfig` throws `StateError` at step 3, before the handlers exist. This is a setup mistake: it fails fast with the existing message, the app stays on the native splash, and the error prints to the console. No in-app error view (Open question 8). |
| SharedPreferences fails to load in `@preResolve` (step 5) | Throws before the handlers are installed. Same outcome as the row above (Open question 8). |
| `GetSettings` → `Err(CacheFailure)` | Uses `AppSettings.defaults`, logs, continues (AC-3.5). |
| One preference unparseable | Per-field default plus a warning (AC-3.4). |
| `GetOnboardingStatus` → `Err` | Redirect to Onboarding (safe default) and log. |
| Saved theme differs from the system theme | The native splash follows the system (it can't read preferences), so there is one colour change at the splash → Flutter hand-off. Accepted. "No flicker" refers to Flutter frames (AC-3.1). |
| Device language is neither en nor hi, nothing saved | `locale = null` → Flutter resolves to `en` (the first supported locale). |
| Android 12+ icon mask | The splash icon is a 288 dp canvas whose content must fit a 192 dp circle. The 120 dp rounded square's diagonal is about 170 dp, so it fits uncropped. |
| Warm start or resume | The OS shows no Flutter splash, and `remove()` isn't called again (AC-5.3). |
| Hot restart (dev) | `bootstrap` runs again. `preserve` and `remove` pair up again, and `getIt` must not double-register (existing `configureDependencies` behaviour; reset before re-init if needed). |
| Tablet sizes | Same centred mark. No breakpoint logic. |

DESIGN.md §8.3 failure copy is not shown anywhere in F1.

## 14. Testing requirements

**Unit (domain 100%, data ≥ 90%):**
- `GetSettings`: forwards `Success` and `Err` from the repository (mocktail).
- `GetOnboardingStatus`: forwards `Success(true/false)` and `Err`.
- `SettingsLocalDataSource` (fake `SharedPreferencesWithCache` through `InMemorySharedPreferencesAsync`): all defaults; each field saved; each field unparseable → default plus a warning logged; mixed valid and invalid.
- `SettingsRepositoryImpl` / `OnboardingRepositoryImpl`: `Success` path; data source throws `CacheException` → `Err(CacheFailure)`.
- `OnboardingLocalDataSource`: unset → `false`; `true` / `false` saved.
- `OnboardingGuard` (mock `NavigationResolver`): completed → `next(true)`; not completed → `redirectUntil(OnboardingRoute())`; `Err` → `redirectUntil(OnboardingRoute())`.
- `NativeSplash` adapter: delegates `preserve` / `remove` (or excluded with a coverage comment if it is a pure plugin pass-through, §16).
- Splash config consistency: parse the `flutter_native_splash` config. `color` / `android_12.color` equal `AppPalette.bgLight`, `color_dark` / `android_12.color_dark` equal `AppPalette.bgDark`, and the image paths exist on disk.

**Bloc (≥ 90%):**
- `AppSettingsCubit`: `'starts with the settings it was given and emits nothing'` (`bloc_test` with `expect: []`).

**Widget:**
- `App` with saved dark theme: the first pump has `MaterialApp.router.themeMode == ThemeMode.dark`.
- `App` with saved `hi`: `locale == Locale('hi')`. With `null`: `locale == null`.
- `App` keeps the Atmos `theme` / `darkTheme`, `themeAnimationDuration`, l10n delegates and `debugShowCheckedModeBanner: false` (update the existing `test/app/app_test.dart`).
- `App` with a fake `NativeSplash`: `remove()` is not called before the first route frame, is called once after it, and is not called again after a second navigation.
- The first route is Onboarding when the status is `false` and the main shell when it is `true` (fake `GetOnboardingStatus` registered in `getIt`).
- The DEV ribbon is present in dev and absent in prod with the router in place.
- `injection_test.dart`: `GetSettings`, `GetOnboardingStatus`, `AppSettingsCubit` (with param), `OnboardingGuard`, `AppRouter` and `NativeSplash` resolve.

**Golden:** none. DESIGN.md §9 has no splash or bootstrap item.

**Integration:** first launch → Onboarding is part of Phase 9's `app_flow_test.dart`. F1 adds no integration test.

**Coverage:** domain 100%, data and cubit ≥ 90%, overall ≥ 80% (`very_good test --coverage --min-coverage 80`). `bootstrap.dart` and `main_*.dart` are covered by the integration test, not unit tests (§16).

## 15. Definition of done

- [x] AC-1.1–1.5: native splash generated (light, dark, Android 12+), same for both flavors, colours tied to `AppPalette` by a test
- [x] AC-2.1–2.4: `bootstrap.dart` follows the step order, Firebase step marked as reserved, database stays lazy, no `kDebugMode`
- [x] AC-3.1–3.6: `AppSettings`, `GetSettings`, data source and repository, `AppSettingsCubit` hydrated before `runApp`; `MaterialApp.router` uses saved theme and locale on the first frame
- [x] AC-4.1–4.4: `AppRouter`, `OnboardingRoute`, `MainShellRoute`, `OnboardingGuard` with `redirectUntil`, `GetOnboardingStatus`
- [x] AC-5.1–5.3: `NativeSplash` preserve / remove, removed exactly once after the start route's first frame
- [x] AC-6.1: DEV ribbon on the first frame in dev only
- [x] `pubspec.yaml` splash config added in the right place, and the splash images committed (added to the branch; not committed until asked)
- [x] `dart run build_runner build --delete-conflicting-outputs` produces no diff (injectable config, freezed, `app_router.gr.dart`)
- [x] `dart format --set-exit-if-changed lib test integration_test` passes
- [x] `flutter analyze`: 0 issues
- [x] `very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random` passes; domain 100%, data and cubit ≥ 90%
- [x] `flutter build apk --flavor dev …` and `flutter build ipa --flavor prod …` still build (the splash generator changed native resources). iOS checked with `flutter build ios --flavor prod … --no-codesign`, not a signed IPA
- [x] `project-overview.md` §4 F1 / §11 updated if the bootstrap order or settings parsing differs from what is written there

## 16. Open questions

1. **[blocking] Which phase builds F1, and does it build the Phase 4 pieces it needs?** F1 spans Phase 1–3 (done), Phase 4 (router, `OnboardingGuard`, `AppSettingsCubit`, main shell) and Phase 8 (native splash). None of the Phase 4 pieces exist yet, and CLAUDE.md says to build one phase at a time with no "while I'm here" work. *Default assumed:* F1 is built together with Phase 4. It owns the start-up **read paths** only (`GetSettings`, `GetOnboardingStatus`, the cubit's initial state, the router and guard), pulls the native splash forward from Phase 8, and uses the real `OnboardingPage` and `MainShellPage` from F2 and Phase 4. If F1 must ship before them, the two pages would be minimal placeholders, which needs explicit approval.
   - **Answer (user, 2026-12-02):** Build F1 together with Phase 4, as the default describes: router, `OnboardingGuard`, `AppSettingsCubit` and the start-up read paths only. Bring the native splash forward from Phase 8.
2. **[blocking] Firebase in bootstrap.** F1 says bootstrap "sets up Firebase for the flavor", but the Firebase projects and config files don't exist (`ios/config/{dev,prod}/` and the Android `google-services.json` slots are empty), and Phase 2 deferred Crashlytics. *Default assumed:* step 4 stays reserved with a comment, `LogOnlyCrashReporter` stays, and F1 is "done" without Firebase. Confirm that F1 can close with Firebase still deferred.
   - **Answer (user, 2026-12-02):** Reserve the slot. Keep `LogOnlyCrashReporter`, leave a marked Firebase step in bootstrap, and close F1 without Firebase.
3. **[non-blocking] Overview vs code: "opens the Drift database" in bootstrap.** project-overview F1 lists opening the database as a bootstrap step. Phase 3 code (`AppDatabase.open()`) opens it lazily on the first query, off the main isolate, so it never delays the first frame. *Default:* trust the code (lazy), and update the F1 bullet in the overview to say "registers the database (opened lazily)".
4. **[non-blocking] Overview vs code: bootstrap order.** The overview lists env → Firebase → DI → Drift → Talker → error handlers, and the Phase 2 spec says the handlers are installed "before DI resolves anything else". The code installs them *after* `configureDependencies`, which already pre-resolves SharedPreferences, so a failure there isn't caught by the handlers. *Default:* keep the code's order (the handlers need `AppLogger` and `CrashReporter` from DI) and record it as AC-2.1. The domain enum names `Units`, `AppThemeMode` and `AppLanguage` are also assumed, since §8 names only "units, themeMode, locale" and the domain can't use Flutter's `ThemeMode` / `Locale`.
5. **[non-blocking] `AppSettingsCubit` state shape.** §10 gives only "Theme, units, locale". *Default:* the state is the `AppSettings` entity. Phase 4 can wrap it in a freezed `AppSettingsState` if it needs more fields.
6. **[non-blocking] How the initial settings reach the cubit, and where the router is created.** CLAUDE.md allows `getIt` only in bootstrap and `BlocProvider(create:)`. *Default:* bootstrap awaits `GetSettings` and passes `initialSettings` to `App`. `App` creates the cubit with `getIt<AppSettingsCubit>(param1: initialSettings)`. `AppRouter` is a `@lazySingleton` resolved once in bootstrap and passed to `App` as a constructor argument (like `config`), so `App.build` has no `getIt` call.
7. **[non-blocking] Native files touched by the splash generator.** `dart run flutter_native_splash:create` rewrites `android/app/src/main/res/` (drawables, `values*/styles.xml`, `values-v31`), `ios/Runner/Base.lproj/LaunchScreen.storyboard`, `LaunchImage.imageset` and `Info.plist`. CLAUDE.md forbids editing native **flavor** config outside Phase 1, but these are launch resources, not flavor config. *Default:* allowed. List every generated native file in the summary.
8. **[non-blocking] Behaviour when bootstrap itself fails** (missing env, preferences load failure). No docs describe a fallback screen, and DESIGN.md has no copy for it. *Default:* no fallback UI. The exception is thrown and the app stays on the native splash. For missing env this is the intended fail-fast. Revisit if preferences failures show up in crash reports.
9. **[non-blocking] Splash image source.** The mark exists only on the design canvas (`AppIcons` board). There is no PNG in the repo, and `.claude/docs/design/screens/` (the artboard PNGs the spec skill expects) is missing. *Default:* export from the design system's `AppIcons` board to `assets/images/splash/splash_mark.png` (120 dp mark, 480 px at 4×) and `assets/images/splash/splash_mark_android12.png` (288 dp canvas, 1152 px, mark centred). Generator-only, so not listed under `flutter: assets:` (no flutter_gen entry and no bundle size cost).
10. **[non-blocking] `NativeSplash` abstraction location.** The locked folder tree has no start-up folder. *Default:* `lib/app/native_splash.dart` (abstract `NativeSplash` plus `FlutterNativeSplashAdapter`, `@LazySingleton(as: NativeSplash)`). Remove is triggered by a one-shot post-frame callback once the router reports its first resolved route (an `AutoRouterObserver.didPush` on the root router). If the adapter is a pure pass-through, it gets `// coverage:ignore-file` with a reason.
11. **[non-blocking] Coverage of `bootstrap.dart` / `main_*.dart`.** Neither is unit-testable without real plugins. *Default:* keep `bootstrap()` a thin, ordered list of calls to tested units, and rely on Phase 9's integration test. Add `// coverage:ignore-file` with a reason only if the 80% gate requires it.
12. **[non-blocking] Spec location.** CLAUDE.md's table points to `specs/<phase>.md` (where Phase 1–2 specs live), while the feature-spec skill writes to `.claude/specs/`. The overview also cites `specs/phase-3-storage-services.md`, which isn't in the repo. *Default:* follow the skill (`.claude/specs/F1-splash.md`), and flag that the Phase 3 spec file is missing.

# Plan F1-splash: Splash and bootstrap

> Spec: .claude/specs/F1-splash.md · Written: 2026-12-02 · Status: done

## Summary
F1 is built alongside Phase 4 (spec §16 Q1 answer). It owns only the start-up **read paths**: the settings and onboarding domain and data, `AppSettingsCubit` (hydrated before `runApp`), `AppRouter` + `OnboardingGuard`, and the native splash, which is pulled forward from Phase 8. Firebase stays a marked, empty step in `bootstrap()` (Q2 answer). The work is built bottom-up: domain → data → cubit → splash plumbing → native splash assets → **gate** → guard and router → `App` → `bootstrap` → DI, docs and gates. It reuses Phase 2–3 pieces: `Result`/`Failure`, `guardResult`, `PreferencesStore`/`PreferenceKey`, `AppLogger`, `installGlobalErrorHandlers`, `FlavorBanner`, `AppPalette` and the `test/helpers` fakes.

**Main risk:** the router needs two `@RoutePage()` classes, `OnboardingPage` (F2) and `MainShellPage` (Phase 4). Neither exists, and neither has a spec yet. **T10 is a hard stop** that asks the user to choose between waiting for the real pages and approving minimal placeholder pages. T1–T9 don't depend on that choice. Other risks are in "Notes for the coder" (the splash PNGs need a manual export, the spec contradicts itself on registering `NativeSplash` in DI, and frames are deferred while the splash is held).

## Open points to confirm before or during the build (flagged, not silently decided)
1. **Route targets (blocks T10–T13).** See T10.
2. **`NativeSplash` is not registered in DI.** Spec §14 lists `NativeSplash` in `injection_test`, and §16 Q10 suggests `@LazySingleton(as: NativeSplash)`. AC-2.1 step 1, however, calls `preserve` *before* `configureDependencies` (step 5), so DI can't supply it. **Plan default:** `bootstrap` builds `const FlutterNativeSplashAdapter()` itself and passes it to `App`, the same way it passes `config`. Nothing is annotated and nothing is added to `injection_test`. The alternative is to register the same instance by hand after DI as well. That works, but it adds a second path to the same object for no benefit.
3. **File split.** Spec Q10 puts the abstraction and the adapter in one file, `lib/app/native_splash.dart`. CLAUDE.md says one public class per file, and the codebase already splits them (`network_info.dart` + `connectivity_network_info.dart`). **Plan default:** follow CLAUDE.md and use two files in `lib/app/`. No new folder is created, so the locked tree stays as it is.
4. **Splash config test without a YAML package.** `package:yaml` is only a transitive dependency, so importing it would trip `depend_on_referenced_packages`, and adding it means asking first. **Plan default:** the test reads the `flutter_native_splash:` block from `pubspec.yaml` with a small line-based scan.

## File map
| Path | Create / Edit | Purpose |
|---|---|---|
| `lib/features/settings/domain/entities/units.dart` | Create | `enum Units { metric, imperial }` |
| `lib/features/settings/domain/entities/app_theme_mode.dart` | Create | `enum AppThemeMode { system, light, dark }` |
| `lib/features/settings/domain/entities/app_language.dart` | Create | `enum AppLanguage { en, hi }` |
| `lib/features/settings/domain/entities/app_settings.dart` (+ `.freezed.dart`) | Create | `AppSettings` entity with `defaults` |
| `lib/features/settings/domain/repositories/settings_repository.dart` | Create | Contract: `getSettings()` |
| `lib/features/settings/domain/usecases/get_settings_use_case.dart` | Create | `GetSettings` |
| `lib/features/onboarding/domain/repositories/onboarding_repository.dart` | Create | Contract: `isCompleted()` |
| `lib/features/onboarding/domain/usecases/get_onboarding_status_use_case.dart` | Create | `GetOnboardingStatus` |
| `lib/features/settings/data/datasources/settings_local_data_source.dart` | Create | Parses the preferences per field |
| `lib/features/settings/data/repositories/settings_repository_impl.dart` | Create | `@LazySingleton(as: SettingsRepository)` |
| `lib/features/onboarding/data/datasources/onboarding_local_data_source.dart` | Create | Reads `onboardingCompleted` |
| `lib/features/onboarding/data/repositories/onboarding_repository_impl.dart` | Create | `@LazySingleton(as: OnboardingRepository)` |
| `lib/features/settings/presentation/cubit/app_settings_cubit.dart` | Create | App-wide cubit, state = `AppSettings` |
| `lib/app/initial_settings.dart` | Create | `loadInitialSettings()`: `Result` → `AppSettings` with the defaults fallback (AC-3.5) |
| `lib/app/native_splash.dart` | Create | `abstract interface class NativeSplash` |
| `lib/app/flutter_native_splash_adapter.dart` | Create | Wraps `FlutterNativeSplash` |
| `lib/app/splash_remover.dart` | Create | One-shot removal after the first route frame, plus a private `AutoRouterObserver` |
| `assets/images/splash/splash_mark.png` | Create | 480 × 480 px mark (120 dp at 4×) |
| `assets/images/splash/splash_mark_android12.png` | Create | 1152 × 1152 px canvas, mark centred |
| `pubspec.yaml` | Edit | Add a top-level `flutter_native_splash:` config block after `flutter_gen:` |
| `android/app/src/main/res/**`, `ios/Runner/Base.lproj/LaunchScreen.storyboard`, `ios/Runner/Assets.xcassets/LaunchImage.imageset/**`, `LaunchBackground.imageset/**`, `ios/Runner/Info.plist` | Generated | Output of `dart run flutter_native_splash:create`. List every file in the summary |
| `lib/features/onboarding/presentation/pages/onboarding_page.dart` | **Gate (T10)** | Real F2 page, or a placeholder only if the user approves |
| `lib/app/view/main_shell_page.dart` | **Gate (T10)** | Real Phase 4 shell, or a placeholder only if the user approves |
| `lib/app/router/guards/onboarding_guard.dart` | Create | `OnboardingGuard` (`redirectUntil`) |
| `lib/app/router/app_router.dart` (+ `app_router.gr.dart`) | Create | `AppRouter` with two root routes |
| `lib/app/router/guards/.gitkeep`, `lib/app/view/.gitkeep`, the `.gitkeep` files in `features/{settings,onboarding}/{domain,data,presentation}` | Delete | Once the folder has real files |
| `lib/app/app.dart` | Edit | `MaterialApp.router`, cubit-driven theme and locale, splash removal |
| `lib/bootstrap.dart` | Edit | Fixed 8-step order (AC-2.1) |
| `lib/core/di/injection.config.dart` | Regenerated | New registrations |
| `test/features/settings/domain/entities/app_settings_test.dart` | Create | |
| `test/features/settings/domain/usecases/get_settings_use_case_test.dart` | Create | |
| `test/features/onboarding/domain/usecases/get_onboarding_status_use_case_test.dart` | Create | |
| `test/features/settings/data/datasources/settings_local_data_source_test.dart` | Create | |
| `test/features/settings/data/repositories/settings_repository_impl_test.dart` | Create | |
| `test/features/onboarding/data/datasources/onboarding_local_data_source_test.dart` | Create | |
| `test/features/onboarding/data/repositories/onboarding_repository_impl_test.dart` | Create | |
| `test/features/settings/presentation/cubit/app_settings_cubit_test.dart` | Create | |
| `test/app/initial_settings_test.dart` | Create | |
| `test/app/flutter_native_splash_adapter_test.dart` | Create | |
| `test/app/splash_remover_test.dart` | Create | |
| `test/app/native_splash_config_test.dart` | Create | Ties the pubspec splash colours to `AppPalette`, checks the images exist |
| `test/app/router/guards/onboarding_guard_test.dart` | Create | |
| `test/app/router/app_router_test.dart` | Create | |
| `test/helpers/fake_native_splash.dart` | Create | Counts `preserve` / `remove` calls |
| `test/app/app_test.dart` | Edit | Router, cubit, first-frame theme and locale, splash removal |
| `test/core/di/injection_test.dart` | Edit | New registrations resolve |
| `.claude/docs/project-overview.md` | Edit | F1 bullets (lazy DB, reserved Firebase, real order), §15 (splash moved from Phase 8) |

## Packages and codegen
- **No new packages.** Everything is already installed and listed in tech-stack.md: `flutter_native_splash` (dependencies, "UI & assets"), `auto_route` + `auto_route_generator`, `freezed`, `injectable_generator`, `bloc_test`, `mocktail`, `shared_preferences_platform_interface`.
- Codegen: run `dart run build_runner build --delete-conflicting-outputs` after T1 (freezed), T4–T6 (injectable), T11 (`app_router.gr.dart` + injectable) and at the end. Commit all generated output.
- Splash generator: run `dart run flutter_native_splash:create` once in T9, and again whenever the config or the images change.
- `very_good` lives at `~/.pub-cache/bin/very_good` and isn't on PATH.

## Tasks

### T1. Add the settings domain enums and the `AppSettings` entity  · layer: domain
- **Files:** `lib/features/settings/domain/entities/{units,app_theme_mode,app_language,app_settings}.dart`, `app_settings.freezed.dart` (generated), `test/features/settings/domain/entities/app_settings_test.dart`. Delete `lib/features/settings/domain/.gitkeep`.
- **Do:**
  - Write one enum per file with `///` docs on each value. `Units { metric, imperial }` (D2: always fetch metric, convert in presentation). `AppThemeMode { system, light, dark }`. `AppLanguage { en, hi }`. The enum `name` is the stored value, so add a doc line saying "never rename a value", as `PreferenceKey` does.
  - `AppSettings`: `@freezed abstract class AppSettings with _$AppSettings`, written in the same style as `lib/core/location/coordinates.dart` (`const factory({required Units units, required AppThemeMode themeMode, AppLanguage? language}) = _AppSettings;`). Add `static const defaults = AppSettings(units: Units.metric, themeMode: AppThemeMode.system);` with a doc saying "a null `language` follows the device". Pure Dart: no Flutter import, no JSON.
  - Run build_runner.
- **Tests:** `'defaults are metric, system theme and the device language'`, `'two settings with the same values are equal'` (value equality), `'copyWith changes one field and keeps the others'`.
- **Covers:** AC-3.3 (defaults)
- **Done when:** `flutter test test/features/settings/domain` passes and `flutter analyze` is clean.
- [x] done

### T2. Add the `SettingsRepository` contract and the `GetSettings` use case  · layer: domain
- **Files:** `lib/features/settings/domain/repositories/settings_repository.dart`, `lib/features/settings/domain/usecases/get_settings_use_case.dart`, `test/features/settings/domain/usecases/get_settings_use_case_test.dart`.
- **Do:**
  - `abstract interface class SettingsRepository { Future<Result<AppSettings>> getSettings(); }`, with a doc noting that Phase 4 adds the update methods.
  - `@injectable class GetSettings { const new(this._repository); final SettingsRepository _repository; Future<Result<AppSettings>> call() => _repository.getSettings(); }`, with `///` docs.
- **Tests (mocktail `_MockSettingsRepository`):** `'returns the settings when the repository succeeds'`, `'returns the failure when the repository fails'` (`Err(Failure.cache())`). Use explicit `Result<AppSettings>.success(...)` / `.err(...)` (see the `result_guard.dart` comment on `Result<Never>`).
- **Covers:** AC-3.5 (the forwarding part)
- **Done when:** `flutter test test/features/settings/domain` passes with 100 % of the domain lines covered.
- [x] done

### T3. Add the `OnboardingRepository` contract and the `GetOnboardingStatus` use case  · layer: domain
- **Files:** `lib/features/onboarding/domain/repositories/onboarding_repository.dart`, `lib/features/onboarding/domain/usecases/get_onboarding_status_use_case.dart`, `test/features/onboarding/domain/usecases/get_onboarding_status_use_case_test.dart`. Delete `lib/features/onboarding/domain/.gitkeep`.
- **Do:** `abstract interface class OnboardingRepository { Future<Result<bool>> isCompleted(); }`, with a doc noting that F2 adds `complete()`. `@injectable class GetOnboardingStatus { const new(this._repository); Future<Result<bool>> call() => _repository.isCompleted(); }`.
- **Tests:** `'returns true when onboarding is completed'`, `'returns false when onboarding is not completed'`, `'returns the failure when the repository fails'`.
- **Covers:** AC-4.1, AC-4.2 (the data the guard reads)
- **Done when:** `flutter test test/features/onboarding/domain` passes.
- [x] done

### T4. Add `SettingsLocalDataSource` and `SettingsRepositoryImpl`  · layer: data
- **Files:** `lib/features/settings/data/datasources/settings_local_data_source.dart`, `lib/features/settings/data/repositories/settings_repository_impl.dart`, and their two tests. Delete `lib/features/settings/data/.gitkeep`.
- **Do:**
  - `@lazySingleton class SettingsLocalDataSource { new(this._store, this._logger); final PreferencesStore _store; final AppLogger _logger; AppSettings read() {...} }`. `read()` is synchronous because the cache is pre-loaded (see the `PreferencesStore` doc).
  - Parse each field on its own with a private generic helper: `T? _parse<T extends Enum>(PreferenceKey key, List<T> values)`. It returns `values.asNameMap()[raw]`. When `raw != null` but there is no match, it calls `_logger.warning('Ignoring saved ${key.name} "$raw"; using the default')` and returns null. The fallbacks are `?? Units.metric`, `?? AppThemeMode.system`, and `language` stays nullable (null means follow the device).
  - `@LazySingleton(as: SettingsRepository) class SettingsRepositoryImpl implements SettingsRepository { new(this._local); Future<Result<AppSettings>> getSettings() => guardResult(() async => _local.read()); }`. `guardResult` already maps `CacheException` → `CacheFailure`. Don't add a new try/catch.
  - Run build_runner.
- **Tests:**
  - Data source: use a real `PreferencesStore` on `SharedPreferencesWithCache.create(...)`, built the way `preferences_store_test.dart` builds it, with `SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({...})`, plus a mocktail `_MockAppLogger`.
    - `'returns the defaults when nothing is saved'`
    - `'reads saved units, theme mode and language'` (`imperial`, `dark`, `hi`)
    - one test per field: `'falls back to metric and logs a warning when units is "<bad>"'`, `'falls back to system theme and logs a warning when themeMode is "purple"'`, `'falls back to the device language and logs a warning when locale is "fr"'`
    - `'keeps the valid fields when another field is unparseable'` (themeMode `purple`, units `imperial`, locale `hi` → imperial / system / hi, exactly one warning)
    - `'logs nothing when every saved value is valid'`
  - Repository: `'returns Success with the data source settings'`, `'returns Err(CacheFailure) when the data source throws a CacheException'`.
- **Covers:** AC-3.1/3.2 (the data they need), AC-3.3, AC-3.4, AC-3.5 (Err path)
- **Done when:** `flutter test test/features/settings/data` passes with ≥ 90 % coverage of `lib/features/settings/data` (aim for 100 %).
- [x] done

### T5. Add `OnboardingLocalDataSource` and `OnboardingRepositoryImpl`  · layer: data
- **Files:** `lib/features/onboarding/data/datasources/onboarding_local_data_source.dart`, `lib/features/onboarding/data/repositories/onboarding_repository_impl.dart`, and their two tests. Delete `lib/features/onboarding/data/.gitkeep`.
- **Do:** `@lazySingleton class OnboardingLocalDataSource { new(this._store); bool isCompleted() => _store.getBool(PreferenceKey.onboardingCompleted) ?? false; }`. The repository impl is `@LazySingleton(as: OnboardingRepository)` and uses `guardResult(() async => _local.isCompleted())`. Run build_runner.
- **Tests:** data source: `'is false when nothing is saved'`, `'is true when saved as true'`, `'is false when saved as false'`. Repository: `'returns Success with the saved status'`, `'returns Err(CacheFailure) when the data source throws a CacheException'`.
- **Covers:** AC-4.1, AC-4.2 (data)
- **Done when:** `flutter test test/features/onboarding/data` passes.
- [x] done

### T6. Add `AppSettingsCubit`  · layer: presentation (state)
- **Files:** `lib/features/settings/presentation/cubit/app_settings_cubit.dart`, `test/features/settings/presentation/cubit/app_settings_cubit_test.dart`. Delete `lib/features/settings/presentation/.gitkeep`.
- **Do:** `@injectable class AppSettingsCubit extends Cubit<AppSettings> { new(@factoryParam AppSettings initial) : super(initial); }`. The doc says the state is the `AppSettings` entity, which is hydrated in bootstrap so the first frame is right, and that Phase 4 adds the update use cases as constructor arguments. It has no other methods. Run build_runner and check that `injection.config.dart` contains `gh.factoryParam<AppSettingsCubit, AppSettings, dynamic>`.
- **Tests (`bloc_test`):** `blocTest('starts with the settings it was given and emits nothing', build: () => AppSettingsCubit(saved), expect: () => <AppSettings>[])`, plus `test('initial state equals the settings passed in', ...)` with a non-default value (`dark`, `hi`, `imperial`).
- **Covers:** AC-3.6
- **Done when:** `flutter test test/features/settings/presentation` passes.
- [x] done

### T7. Add `loadInitialSettings` (fall back to the defaults on failure)  · layer: app
- **Files:** `lib/app/initial_settings.dart`, `test/app/initial_settings_test.dart`.
- **Do:** `Future<AppSettings> loadInitialSettings({required GetSettings getSettings, required AppLogger logger}) async => switch (await getSettings()) { Success(:final value) => value, Err(:final failure) => _fallback(failure, logger) };`. `_fallback` logs `logger.warning('Could not load saved settings ($failure); using defaults')` and returns `AppSettings.defaults`. Use an exhaustive switch, no try/catch. This lives outside `bootstrap.dart` so AC-3.5 is unit-tested and `bootstrap.dart` stays a thin list of calls (spec Q11).
- **Tests:** `'returns the saved settings when GetSettings succeeds'` (no log), `'returns AppSettings.defaults and logs a warning when GetSettings fails with CacheFailure'`.
- **Covers:** AC-3.5
- **Done when:** `flutter test test/app/initial_settings_test.dart` passes.
- [x] done

### T8. Add the `NativeSplash` abstraction, the adapter and `SplashRemover`  · layer: app
- **Files:** `lib/app/native_splash.dart`, `lib/app/flutter_native_splash_adapter.dart`, `lib/app/splash_remover.dart`, `test/helpers/fake_native_splash.dart`, `test/app/flutter_native_splash_adapter_test.dart`, `test/app/splash_remover_test.dart`.
- **Do:**
  - `abstract interface class NativeSplash { void preserve(WidgetsBinding binding); void remove(); }`. The doc says this is the only way to reach `flutter_native_splash`, like `NetworkInfo` and `LocationService`.
  - `final class FlutterNativeSplashAdapter implements NativeSplash { const new(); preserve → FlutterNativeSplash.preserve(widgetsBinding: binding); remove → FlutterNativeSplash.remove(); }`. It has **no injectable annotation** (Open point 2). Its doc says that `preserve` defers the first frame, so frames are built but not shown until `remove`.
  - `class SplashRemover { new(this._splash); final NativeSplash _splash; bool _scheduled = false; NavigatorObserver newObserver() => _RemoveOnFirstPush(this); void _onRoutePushed() {...} }`. `_onRoutePushed` returns at once if `_scheduled` is set. Otherwise it sets `_scheduled = true` and calls `WidgetsBinding.instance.addPostFrameCallback((_) => _splash.remove())`. `_RemoveOnFirstPush extends AutoRouterObserver` and overrides `didPush` to call `_remover._onRoutePushed()`. Why there's a factory: auto_route calls the `navigatorObservers` builder again for every nested navigator (`inheritableObserversBuilder`, which the Phase 4 tab router will create), and one observer can't be attached to two navigators. So each navigator gets a fresh observer, while the one-shot flag lives in the shared `SplashRemover` (AC-5.3).
  - `FakeNativeSplash implements NativeSplash` with `int preserveCalls`, `int removeCalls`.
- **Tests:**
  - Adapter (mocktail `_MockWidgetsBinding implements WidgetsBinding`): `'preserve defers the first frame'` verifies `deferFirstFrame()`. `'remove allows the first frame'` verifies `allowFirstFrame()` after a `preserve`.
  - `SplashRemover` (`testWidgets`, pump a bare `MaterialApp`/`Navigator` with `navigatorObservers: [remover.newObserver()]`, or call `observer.didPush` directly):
    - `'removes the splash once, after the frame that follows the first push'`: no call before `tester.pump()`, then 1 call after it.
    - `'does not remove again on later pushes'`
    - `'does not remove again when a second navigator reports a push'`: two observers from `newObserver()`.
    - `'returns a new observer each time'`
- **Covers:** AC-5.1, AC-5.2, AC-5.3 (mechanism)
- **Done when:** `flutter test test/app` passes, and `flutter analyze` is clean (no `// ignore:`).
- [x] done

### T9. Generate the native splash and tie its colours to `AppPalette`  · layer: platform
- **Files:** `assets/images/splash/splash_mark.png`, `assets/images/splash/splash_mark_android12.png`, `pubspec.yaml`, the generated native files (see the File map), `test/app/native_splash_config_test.dart`.
- **Do:**
  1. **Images (manual, see Notes):** export the mark from the design system's `AppIcons` board (DESIGN.md §0 / §6.1): the `partly_cloudy_day` glyph in white cloud + amber sun on a `primary` `#1F5F8B` rounded square. Make `splash_mark.png` 480 × 480 px, transparent outside the square. Make `splash_mark_android12.png` a 1152 × 1152 px transparent canvas with the same 480 px mark centred. The square's diagonal is ≈ 679 px, inside the 768 px safe circle (spec §13). Do **not** add `assets/images/` under `flutter: assets:`, because the files are only used by the generator (spec Q9).
  2. Add this block to `pubspec.yaml` after the `flutter_gen:` block, with a one-line comment above it in the existing style (`# flutter_native_splash: the native launch screen (DESIGN.md §6.1), the same for both flavors. Regenerate with dart run flutter_native_splash:create.`):
     ```yaml
     flutter_native_splash:
       color: "#F4F6F8"
       color_dark: "#0B131B"
       image: assets/images/splash/splash_mark.png
       android_12:
         color: "#F4F6F8"
         color_dark: "#0B131B"
         image: assets/images/splash/splash_mark_android12.png
       web: false
     ```
     `web: false` keeps the generator away from `web/`, which is kept but unused. Don't add a `flavors:` key, because the splash is the same for both flavors (AC-1.4).
  3. Run `dart run flutter_native_splash:create`. Record every file it created or changed (`git status --porcelain android ios`). Check that nothing under `android/app/src/{dev,prod}`, `ios/Flutter/*.xcconfig`, `*.xcscheme`, `build.gradle*` or the Firebase build phase changed (CLAUDE.md: no flavor config edits). If anything there changed, revert it and flag it.
  4. Write the test. Read `pubspec.yaml` with `File('pubspec.yaml').readAsLinesSync()` and take the lines from `flutter_native_splash:` up to the next line with no indentation. Collect the `key: value` pairs by indentation path (`color`, `color_dark`, `image`, `android_12.color`, `android_12.color_dark`, `android_12.image`). Turn `AppPalette` colours into hex with `'#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}'`.
- **Answer (user, 2026-12-02):** render both PNGs with a one-off, uncommitted Flutter script that draws `assets/icons/weather/partly_cloudy_day.svg` on a `primary` rounded square; the user checks them visually.
- **Tests:** `'splash light colours equal AppPalette.bgLight'` (top level and android_12), `'splash dark colours equal AppPalette.bgDark'` (both), `'splash images exist on disk'` (both paths, `File(path).existsSync()`), `'the splash config is the same for every flavor'` (no `flavors` key).
- **Manual check (not automated):** run dev on an Android 12+ emulator and on an older one or the iOS simulator, in light and dark system mode. The mark is centred, there's no text and no spinner, it isn't clipped on Android 12+, and the prod flavor looks the same.
- **Covers:** AC-1.1, AC-1.2, AC-1.3, AC-1.4, AC-1.5
- **Done when:** `flutter test test/app/native_splash_config_test.dart` passes and `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json` builds.
- [x] done

### T10. GATE: confirm the route target pages (stop and ask)  · layer: presentation
- **Why:** `AppRouter` needs `OnboardingRoute` and `MainShellRoute`, which are generated from `@RoutePage()` classes. Today `OnboardingPage` (F2) and `MainShellPage` (Phase 4, `lib/app/view/main_shell_page.dart`) **don't exist**, and neither F2 nor the Phase 4 shell has a spec. The Q1 answer approved building F1 with Phase 4's router, guard and cubit read paths, but not these pages. The spec says placeholders "need explicit approval". **Don't create either page without an answer.**
- **Do:** check whether both files exist with `@RoutePage()`:
  - **Both exist (option A, the spec default):** use them unchanged and go to T11.
  - **Either is missing:** stop and ask the user to choose:
    - **A. Wait.** Build F2's `OnboardingPage` and the Phase 4 `MainShellPage` from their own specs and plans first, then resume at T11.
    - **B. Placeholders (recommended so F1 can close on its own; needs a yes).** Create the two files at their final paths so later work replaces the body in place without route churn:
      - `lib/features/onboarding/presentation/pages/onboarding_page.dart`: `@RoutePage() class OnboardingPage extends StatelessWidget { const new({super.key}); build → const Scaffold(); }`, with a doc saying "Placeholder until F2 builds the screen (DESIGN.md §6.2)".
      - `lib/app/view/main_shell_page.dart`: `@RoutePage() class MainShellPage extends StatelessWidget`, the same body, with a doc saying "Placeholder until Phase 4 builds `AdaptiveScaffold` and the tab routes (DESIGN.md §6.3)".
      - They have no strings, no tokens and no logic, so no ARB keys are needed. Delete `lib/app/view/.gitkeep` and `lib/features/onboarding/presentation/.gitkeep`. The App tests in T12 cover them.
- **Covers:** prerequisite for AC-4.1, AC-4.2, AC-5.1
- **Answer (user, 2026-12-02):** option B, blank placeholders at the final paths.
- **Done when:** the user has answered, and both `@RoutePage()` classes exist.
- [x] done

### T11. Add `OnboardingGuard` and `AppRouter`  · layer: presentation (routing)
- **Files:** `lib/app/router/guards/onboarding_guard.dart`, `lib/app/router/app_router.dart`, `lib/app/router/app_router.gr.dart` (generated), `test/app/router/guards/onboarding_guard_test.dart`, `test/app/router/app_router_test.dart`. Delete `lib/app/router/guards/.gitkeep`.
- **Do:**
  - `@lazySingleton class OnboardingGuard extends AutoRouteGuard { new(this._getOnboardingStatus, this._logger); @override Future<void> onNavigation(NavigationResolver resolver, StackRouter router) async { switch (await _getOnboardingStatus()) { case Success(value: true): resolver.next(); case Success(value: false): resolver.redirectUntil(const OnboardingRoute()); case Err(:final failure): _logger.warning('Onboarding status unavailable ($failure); showing onboarding'); resolver.redirectUntil(const OnboardingRoute()); } } }`. The switch on bool literals is exhaustive. `redirectUntil` is declared `void` (async inside), so don't await it. The doc explains that `redirectUntil` keeps the shell navigation pending until F2 resolves it (AC-4.3).
  - `@AutoRouterConfig() @lazySingleton class AppRouter extends RootStackRouter { new(this._onboardingGuard); final OnboardingGuard _onboardingGuard; @override List<AutoRoute> get routes => [AutoRoute(page: OnboardingRoute.page, path: '/onboarding'), AutoRoute(page: MainShellRoute.page, path: '/', initial: true, guards: [_onboardingGuard])]; }`. Import the generated `app_router.gr.dart` as a library (auto_route 11 style), not as a `part`. The default `replaceInRouteName` (`Page|Screen,Route`) gives `OnboardingRoute` / `MainShellRoute`. Add a doc noting that Phase 4 adds the `/home`, `/favorites` and `/settings` children under `MainShellRoute`.
  - Run build_runner and commit `app_router.gr.dart` and the updated `injection.config.dart`.
- **Tests:**
  - Guard: mocktail `_MockNavigationResolver implements NavigationResolver`, `_MockStackRouter implements StackRouter`, `_MockGetOnboardingStatus`, `_MockAppLogger`. Use `registerFallbackValue(const OnboardingRoute())`.
    - `'continues to the main shell when onboarding is completed'`: `verify(() => resolver.next()).called(1)`, and `redirectUntil` is never called.
    - `'redirects until onboarding when it is not completed'`: `verify(() => resolver.redirectUntil(any(that: isA<OnboardingRoute>()))).called(1)`, and `next` is never called.
    - `'redirects to onboarding and logs when the status cannot be read'` (`Err(Failure.cache())`)
  - Router: `'has the onboarding route at /onboarding'`, `'has the main shell as the initial route at /, guarded by OnboardingGuard'` (find by `name == MainShellRoute.name`; check `path`, `initial`, `guards` contains the same guard instance), `'has exactly the two F1 root routes'`.
- **Covers:** AC-4.1, AC-4.2, AC-4.3, AC-4.4
- **Done when:** `flutter test test/app/router` passes and build_runner produces no further diff.
- [x] done

### T12. Move `App` to `MaterialApp.router`, driven by `AppSettingsCubit`  · layer: presentation
- **Files:** `lib/app/app.dart`, `test/app/app_test.dart`.
- **Do:**
  - `App` becomes a `StatefulWidget`: `const new({required this.config, required this.initialSettings, required this.router, required this.nativeSplash, super.key})`, with fields `AppConfig config`, `AppSettings initialSettings`, `AppRouter router`, `NativeSplash nativeSplash`, each with a `///` doc saying why it is passed in and not resolved from `getIt`.
  - In `_AppState`: `late final SplashRemover _splashRemover = SplashRemover(widget.nativeSplash);` and `late final RouterConfig<UrlState> _routerConfig = widget.router.config(navigatorObservers: () => [_splashRemover.newObserver()]);`. Build these once. auto_route caches the root delegate on the first `config()` call, so passing the observers on every build would do nothing.
  - `build`: `RepositoryProvider<AppConfig>.value(value: widget.config, child: BlocProvider(create: (_) => getIt<AppSettingsCubit>(param1: widget.initialSettings), child: BlocBuilder<AppSettingsCubit, AppSettings>(builder: (context, settings) => MaterialApp.router(routerConfig: _routerConfig, debugShowCheckedModeBanner: false, theme: AppTheme.light(), darkTheme: AppTheme.dark(), themeMode: _themeModeFor(settings.themeMode), locale: _localeFor(settings.language), themeAnimationDuration: AppDurations.base, themeAnimationCurve: AppDurations.baseCurve, localizationsDelegates: …, supportedLocales: …, builder: (context, child) => FlavorBanner(flavor: widget.config.flavor, child: child!)))))`. The `builder` child is never null under the router.
  - Write private top-level mappers with exhaustive switches. `ThemeMode _themeModeFor(AppThemeMode m)`: system → system, light → light, dark → dark. `Locale? _localeFor(AppLanguage? l)`: null → null, en → `Locale('en')`, hi → `Locale('hi')`. Keep the comment explaining that null lets the device pick en or hi, with en as the fallback.
  - Update the class doc: the Phase 4 "until AppSettingsCubit owns them" note no longer applies.
  - The only `getIt` call is inside `BlocProvider(create:)` (CLAUDE.md DI rule).
- **Tests (rewrite `app_test.dart`):** add a local helper `pumpApp({AppSettings settings = AppSettings.defaults, bool onboarded = true, Flavor flavor = Flavor.dev, FakeNativeSplash? splash, Completer<Result<bool>>? status})`. It registers `getIt.registerFactoryParam<AppSettingsCubit, AppSettings, dynamic>((s, _) => AppSettingsCubit(s))`, builds `AppRouter(OnboardingGuard(mockGetOnboardingStatus, mockLogger))` and pumps `App`. Add `tearDown(getIt.reset)`, because very_good runs every test file in one isolate.
  - Keep (adapted): `'renders without the debug banner'`, `'uses the Atmos light and dark themes and the base theme animation'`, `'supports en and hi'`, `'exposes the config to widgets below MaterialApp'` (read it from the start page's element), `'draws the DEV ribbon above the router's navigator in dev'`, `'draws no ribbon in prod'`, and the three device-locale cases when `language` is null (check `Localizations.localeOf` in the start page context).
  - New:
    - `'uses the saved dark theme on the first frame'`: right after the first `pumpWidget` with no extra pumps, `MaterialApp.themeMode == ThemeMode.dark`, with the platform brightness set to light.
    - `'uses the saved light theme'`, `'follows the system theme when nothing is saved'`
    - `'uses the saved Hindi locale on the first frame'` (device `en`) → `locale == Locale('hi')` and `Localizations.localeOf(pageContext) == Locale('hi')`
    - `'leaves the locale to the device when no language is saved'` → `locale == null`
    - `'opens onboarding first when onboarding is not completed'` → `find.byType(OnboardingPage)` and `find.byType(MainShellPage)` finds nothing
    - `'opens the main shell first when onboarding is completed'`
    - `'opens onboarding when the onboarding status cannot be read'`
    - `'removes the native splash once, only after the start route is drawn'`: hold the guard with a `Completer`; after `pumpWidget` + `pump()`, `removeCalls == 0`; complete the `Completer`, `pumpAndSettle`, `removeCalls == 1`.
    - `'does not remove the splash again after later navigation'`: start on the shell, `router.push(const OnboardingRoute())`, `pumpAndSettle`, `removeCalls` is still 1.
    - `'does not remove the splash again when the theme changes'`: emit a new state on the cubit (`cubit.emit` is `@protected`, so do it through a `@visibleForTesting` path, or pump `App` again with different settings and a new key; pick the one that needs no production API change and say which in the summary). `removeCalls` stays 1.
- **Covers:** AC-3.1, AC-3.2, AC-3.6 (wiring), AC-4.1, AC-4.2, AC-5.1, AC-5.2, AC-5.3, AC-6.1
- **Done when:** `flutter test test/app` passes.
- [x] done

### T13. Put `bootstrap()` in the fixed start-up order  · layer: app
- **Files:** `lib/bootstrap.dart` (`main_dev.dart` / `main_prod.dart` don't change).
- **Do:** rewrite the body as eight numbered, commented steps (AC-2.1):
  1. `final binding = WidgetsFlutterBinding.ensureInitialized(); const NativeSplash nativeSplash = FlutterNativeSplashAdapter(); nativeSplash.preserve(binding);`
  2. `registerFontLicenses();`
  3. `final config = AppConfig.fromEnvironment(flavor);` (throws `StateError` on missing env, as today)
  4. Comment only: `// 4. Reserved: Firebase.initializeApp(...) for the flavor, once the Firebase projects exist (F1 spec, open question 2). Until then crash reports go to LogOnlyCrashReporter.` No code and no import.
  5. `await configureDependencies(config);` (pre-resolves SharedPreferences; `AppDatabase` stays lazy, so don't touch it, AC-2.3)
  6. `installGlobalErrorHandlers(logger: getIt<AppLogger>(), crashReporter: getIt<CrashReporter>()); Bloc.observer = getIt<AppBlocObserver>();`
  7. `final settings = await loadInitialSettings(getSettings: getIt<GetSettings>(), logger: getIt<AppLogger>());`
  8. `runApp(App(config: config, initialSettings: settings, router: getIt<AppRouter>(), nativeSplash: nativeSplash));`
  - Update the function doc to match. The handlers come after DI because they need `AppLogger` and `CrashReporter` from it (spec Q4). A failure before step 6 leaves the app on the splash on purpose (spec Q8). Don't read `kDebugMode` anywhere (AC-2.4).
  - There is no unit test. `bootstrap.dart` isn't imported by any test, so it doesn't count toward coverage, and Phase 9's integration test covers it (spec Q11). Don't add `coverage:ignore-file` unless the gate fails.
- **Tests:** none new. Run the manual cold-start check: `flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json` with (a) a fresh install, which shows Onboarding, and (b) after setting `onboardingCompleted`, which shows the shell. Check there's no white or default frame between the splash and the first screen, and that a saved dark theme shows dark on the first frame.
- **Covers:** AC-2.1, AC-2.2 (existing handlers, installed at step 6), AC-2.3, AC-2.4
- **Done when:** `flutter analyze` is clean, `grep -rn kDebugMode lib/` finds nothing, and the dev app starts on a device or emulator.
- [x] done

### T14. Update DI tests and docs  · layer: cross-cutting
- **Files:** `test/core/di/injection_test.dart`, `.claude/docs/project-overview.md`.
- **Do:**
  - Add an `injection_test` group, `'F1 start-up dependencies'`: `GetSettings`, `GetOnboardingStatus`, `SettingsRepository` (`isA<SettingsRepositoryImpl>()`), `OnboardingRepository` (`isA<OnboardingRepositoryImpl>()`), `getIt<AppSettingsCubit>(param1: AppSettings.defaults).state == AppSettings.defaults` (close the cubit afterwards), `OnboardingGuard` (same instance twice), `AppRouter` (same instance twice). Add a test that saved preferences reach `GetSettings`: seed `{'themeMode': 'dark'}` through the existing `setUp` data, then `await getIt<GetSettings>()()` gives `Success` with dark. Don't add `NativeSplash` (Open point 2).
  - In `project-overview.md` §4 F1, replace the first bullet with the real order: preserve the native splash, then env, then (reserved) Firebase, then DI with pre-resolved preferences, which registers the Drift database (opened lazily on the first query), then Talker and the global error handlers, then load the saved settings, then `runApp`. In §15 item 8, note that the splash moved to F1 (Phase 4), and that only app icons and Lottie are left for Phase 8. Change nothing else.
- **Tests:** as above.
- **Covers:** spec §14 (injection), spec DoD (docs), spec Q3 and Q4
- **Done when:** `flutter test test/core/di` passes.
- [x] done

### T15. Run the quality gates and write the summary  · layer: final
See the next section. Then tick the spec §15 checklist in this plan's summary, not in the spec. List every native file the splash generator touched (spec Q7) and how T10 was resolved.
- [x] done

## Quality gates (final task)
Run them in CI order. Every one must pass.
1. `dart run build_runner build --delete-conflicting-outputs`, then `git status --porcelain lib test`. No unexpected diff: the generated files (`*.freezed.dart`, `injection.config.dart`, `app_router.gr.dart`) are committed.
2. `dart format --set-exit-if-changed lib test integration_test`
3. `flutter analyze` → 0 issues
4. `~/.pub-cache/bin/very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`. Targets: domain 100 % (`lib/features/*/domain`), data and cubit ≥ 90 %, overall ≥ 80 %. The project is at 100 % today, so investigate any uncovered line instead of accepting it.
5. Goldens: **none** (DESIGN.md §9 has no splash or bootstrap item). Don't run `--update-goldens`. The existing goldens must still pass untouched.
6. Builds: `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json`, and `flutter build ipa --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json`. If signing blocks the IPA, run `flutter build ios --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json --no-codesign` and say so. No iOS build has been run since Phase 3.
7. Integration test: **none in F1** (Phase 9 `app_flow_test.dart`).
8. Manual: the splash checks from T9 and the cold-start checks from T13.

## Spec coverage check
| Acceptance criterion | Task(s) |
|---|---|
| AC-1.1 Light splash: `bg` light, 120 dp mark, no text or spinner | T9 (config, images, manual check) |
| AC-1.2 Dark splash: `bg` dark | T9 |
| AC-1.3 Android 12+ variant, not clipped | T9 (1152 px canvas, 768 px safe circle, manual check) |
| AC-1.4 Same for both flavors | T9 (no `flavors:` key, test, manual prod run) |
| AC-1.5 Colours equal `AppPalette` (tested) | T9 (`native_splash_config_test.dart`) |
| AC-2.1 Bootstrap order, `runApp` last | T13 (T7 and T8 supply the pieces) |
| AC-2.2 Uncaught errors after step 6 logged and reported | T13 (handlers at step 6; existing `global_error_handlers_test`) |
| AC-2.3 `AppDatabase` not opened eagerly | T13 (not touched), existing `injection_test` "not opened at startup" |
| AC-2.4 No `kDebugMode` | T13 (grep), T15 |
| AC-3.1 Saved dark theme on the first frame | T4, T12 |
| AC-3.2 Saved `hi` locale on the first frame | T4, T12 |
| AC-3.3 Defaults when nothing is saved | T1, T4, T12 |
| AC-3.4 Unparseable field → default plus warning, others kept | T4 |
| AC-3.5 `Err(CacheFailure)` → defaults, log, still `runApp` | T2, T4, T7, T13 |
| AC-3.6 Cubit initial state = given settings, no emission | T6, T12 |
| AC-4.1 Not completed → `redirectUntil(OnboardingRoute())` → `/onboarding` | T3, T5, T10, T11, T12 |
| AC-4.2 Completed → `next(true)` → `/` | T3, T5, T10, T11, T12 |
| AC-4.3 `redirectUntil` resumes once F2 completes (F1 wires only) | T11 (guard uses `redirectUntil`; F2 drives completion) |
| AC-4.4 `context.router` / resolver only | T11, T12 (grep `Navigator.push` in T15) |
| AC-5.1 `remove()` once after the start route's first frame | T8, T12 |
| AC-5.2 Never before the guard resolves | T8, T12 (Completer test) |
| AC-5.3 Never again on later navigation or theme changes | T8, T12 |
| AC-6.1 DEV ribbon on the first frame in dev only | T12 |

## Notes for the coder
- **Constructor syntax:** this codebase uses the newer Dart constructor syntax: `new(this._x);`, `const new(...)`, and freezed `const factory({...}) = _X;`. Copy it from `preferences_store.dart`, `connectivity_network_info.dart` and `coordinates.dart`.
- **Frames are deferred, not skipped.** `FlutterNativeSplash.preserve` calls `deferFirstFrame()`. Flutter still builds, lays out and paints frames, and post-frame callbacks still run, but nothing reaches the screen until `remove()` calls `allowFirstFrame()`. So the post-frame removal in `SplashRemover` can't deadlock, and the start route is fully laid out before it is first shown (AC-5.2). If `bootstrap` throws before `runApp`, the app stays on the splash. That's intended (spec Q8).
- **The splash PNGs are the one manual step.** The mark exists only on the design canvas (`AppIcons` board), and `.claude/docs/design/screens/` isn't in the repo. If the export isn't possible, stop and ask the user to export it, rather than drawing an approximation. The only raster tools on this machine are `sips` and `qlmanage`, and neither renders SVG reliably.
- **auto_route specifics (v11.2.0):** `NavigationResolver.redirectUntil` is `void` (fire and forget). `AutoRouteGuard.onNavigation` returns `void`, so overriding it with `Future<void> … async` is fine and avoids `avoid_void_async`. `RootStackRouter.config()` caches the root delegate on its first call, so build `RouterConfig` once in `_AppState`. Nested navigators call the observers builder again, which is why `SplashRemover.newObserver()` exists.
- **F2 hand-off (don't build it now):** F2 must resolve the pending `redirectUntil` when onboarding completes (for example with `reevaluateListenable` on `router.config`, or a result callback on `OnboardingRoute`). A callback argument would change a route's arguments, which is a public contract, so F2's spec must flag it. F1 ships `OnboardingRoute` with no arguments.
- **Hot restart** restarts the isolate, so `getIt` starts empty. `configureDependencies` throwing on a double call (existing test) is expected and needs no change.
- **Shared `getIt` in tests:** `very_good test` bundles every test file into one isolate. Every test that registers in `getIt` (`app_test`, `injection_test`) must `tearDown(getIt.reset)`.
- **Domain purity:** no `package:flutter/...` in `features/*/domain`. `ThemeMode` and `Locale` appear only in `app.dart`'s private mappers. `injectable` and `freezed_annotation` imports are allowed (pure Dart).
- **No try/catch** in the cubit, guard, `loadInitialSettings` or widgets. Read every `Result` with an exhaustive `switch`. Repositories use `guardResult`.
- **Decisions D1–D7:** none apply directly, but don't break D2 or D3. Settings are read locally only, and start-up makes no network call. Don't touch `Dio` or the weather code.
- **Not in F1:** `UpdateUnits` / `UpdateThemeMode` / `UpdateLocale`, the settings page, `CompleteOnboarding` / `OnboardingCubit`, onboarding UI, `AdaptiveScaffold` and the tab routes, `ConnectivityCubit`, Firebase / Crashlytics, launcher icons (`flutter_launcher_icons`), Lottie, the integration test, and new ARB keys (F1 has no user-facing strings).
- **Native files:** the splash generator may edit only launch resources: `res/drawable*`, `res/values*/styles.xml`, `values-v31`, `values-night-v31`, `LaunchScreen.storyboard`, `LaunchImage.imageset`, `LaunchBackground.imageset` and `Info.plist`. It must not touch Gradle, xcconfigs, schemes, the `src/dev` / `src/prod` source sets or the Firebase build phase (CLAUDE.md, spec Q7).
- **Git:** make small Conventional Commits per task (for example `feat(settings): add AppSettings and GetSettings`, `feat(router): add AppRouter and OnboardingGuard`, `chore(splash): generate native splash`). Run the gates before each commit. Don't commit or push unless the user asks.

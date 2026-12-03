# Plan F8-settings: Settings (tab)

> Spec: .claude/specs/F8-settings.md · Written: 2026-12-04 · Status: done

## Summary
F8 replaces the placeholder `SettingsPage` at the existing `/settings` tab. The `SettingsRoute` contract stays the same. The build runs bottom-up. First the settings domain (`setUnits` / `setThemeMode` / `setLanguage`, `UpdateUnits` / `UpdateThemeMode` / `UpdateLocale`) and data. Then weather's `ClearWeatherCache` → `WeatherRepository.clearCache` → `WeatherLocalDataSource.clear`. Then the core pieces (`package_info_plus` + `AppInfo`, `ForcedTestCrash`, `AppDurations.resolveFor`, the ARB keys). Then `AppSettingsCubit`'s update methods, the new page-scoped `SettingsCubit` (approved, Q1), the `App` / `bootstrap` wiring (`AppInfo` and `AppLogger` providers, theme fade off under reduce motion), `LogsRoute` + `LogsPage`, the two widgets + golden, the page, the docs and the gates. The plan reuses `showOptionSheet` / `OptionSheetItem`, `showConfirmDialog`, `SectionHeader`, `showAppSnackBar`, `FailureCopy`, `guardResult`, F4/F7's `_guard` → `CacheException`, F7's one-shot `notice` + `_emitNotice` pattern and its centred-column padding formula, F6's pick-mode `SearchRoute(purpose: SearchPurpose.pickHomeCity)`, and the test helpers `pumpApp`, `GoldenFrame`, `failing_preferences.dart`, `weather_fixtures.dart` (`pune`), `favorites_fixtures.dart` (`mumbai`) and the `_MockStackRouter` + `StackRouterScope` pattern from `search_page_test.dart`.

**Main risks.** (1) `AppSettingsCubit`'s constructor gains three use cases. Seven existing test files build it with one argument and **will** stop compiling: `app_test.dart`, `home_page_test.dart`, `day_detail_page_test.dart` (both subclass it with a `set` method), `city_weather_page_test.dart`, `favorites_page_test.dart` and `weather_state_view_test.dart`. T7 adds one shared test helper and moves them all to it. (2) `App` gains `appInfo` and `logger`. `app_test.dart` must pass them, and it must register a `SettingsCubit` mock, because the Settings tab now resolves one (T9). (3) Force crash throws an uncaught error. Inside `testWidgets`, an uncaught error ends the test as failed (checked in `flutter_test/lib/src/binding.dart`). The page test must run the taps inside `runZonedGuarded` (T14, Open point 6). (4) `showLicensePage` shows a spinner while it loads licences, so `pumpAndSettle` never settles. Tests pump a fixed number of frames instead (T14). (5) `package_info_plus` is a native plugin. Expect diffs in `pubspec.lock` and `macos/Flutter/GeneratedPluginRegistrant.swift` (it is committed). iOS runs `pod install` on the next build. No other native file changes. (6) Tab reactivation uses auto_route's exported `RouteDataScope` and `TabsRouter` (a `ChangeNotifier`), not `AutoRouteAwareStateMixin`. The mixin needs an `AutoRouteObserver` that this app doesn't register (T14, Open point 5). (7) Expected generated diffs: `injection.config.dart`, `app_router.gr.dart` (new `LogsRoute` only; `SettingsRoute` unchanged), `lib/core/l10n/gen/*`, the new freezed files, and the new golden PNGs.

## Open points to confirm before or during the build (flagged, not silently decided)
1. **One ARB key beyond spec §10.** The tile's merged label "Units, Metric (°C)" and the header's "Developer, DEV" need a separator. CLAUDE.md bans string literals in widgets, including semantics labels. F7 solved the same problem with a key. **Plan default:** a 35th key `settingsValueSemanticLabel` = EN "{label}, {value}" / HI "{label}, {value}" (both `String`). *Alternative:* `Semantics(label: label, value: value)`, which needs no key but reads as a label plus a value instead of the spec's single label.
2. **`SettingsSection`'s header API.** The spec gives `SettingsSection` a `Widget? trailing` and a private `_DevChip` in the page. The header must read "Developer, DEV" as one header node, and `SettingsSection` can't build that label from an opaque widget. **Plan default:** `SettingsSection` takes `String? badge` instead of `Widget? trailing` and draws the chip itself (private `_Badge` in `settings_section.dart`, with the spec's `_DevChip` styling). `SectionHeader` stays unchanged, so its API and tests stay green. The page passes `badge: l10n.devRibbon`.
3. **Where the value sits in `SettingsTile`.** `ListTile.trailing` is laid out with the tile's full width as its limit, so a long home city name would squeeze the label to nothing. **Plan default:** the value goes in the `title` row (`Flexible` label + `Expanded` end-aligned value, one line, ellipsis). `trailing` holds only the chevron. From text scale 1.6 the title is the label alone and the value is the `subtitle` (spec Q12). It looks the same as the canvas.
4. **A failed units, theme or language save isn't logged anywhere.** Spec Q5 relies on "the store's `CacheException` message being logged by the repository path". Spec §7 says "the repository logs nothing new". Today nothing logs a `CacheException` that `guardResult` turns into a `Failure`, so the failure would be invisible. **Plan default:** `SettingsRepositoryImpl` takes `AppLogger`. Its three new setters go through one private `_save(PreferenceKey, …)` that logs `warning('Could not save <key> (<failure>); kept for this session only')` on `Err`. `setHomeCity` is unchanged (`SettingsCubit` shows a snackbar for it). *Alternative:* no logging, as spec §7 says.
5. **Tab reactivation mechanism.** The spec lets the plan pick. **Plan default:** `_SettingsView` is a `StatefulWidget`. In `didChangeDependencies` it looks up `context.findAncestorWidgetOfExactType<RouteDataScope>()?.routeData` (nullable, so widget tests without a router skip it). If `routeData.router` is a `TabsRouter`, it adds a listener. The listener calls `homeCityReloaded()` when `tabs.current.name == routeData.name` turns true. The test for this goes in `app_test.dart`, which runs the real shell (T14).
6. **How Force crash is tested.** **Plan default:** `throwForcedTestCrash()` uses `Timer.run`. The page test wraps the tile tap, the dialog and the "Crash now" tap in one `runZonedGuarded`, so the timer is created in that zone and its error goes to the test's handler. *Fallback if that proves flaky:* keep the unit test of `throwForcedTestCrash` (T5) and, in the page test, check only that "Crash now" closes the dialog. Note that in the summary.
7. **Reduce motion for the theme fade (spec Q11).** `App`'s context sits above `MaterialApp`'s `MediaQuery`. **Plan default:** `_AppState` mixes in `WidgetsBindingObserver`, reads `WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations` in `initState`, updates it in `didChangeAccessibilityFeatures`, and passes `AppDurations.resolveFor(AppDurations.base, disableAnimations: …)`. That is a new pure helper next to `resolve`, which delegates to it.
8. **Logs monospace and HTTP error colour.** TalkerScreen has no font option, and its cards use `TextStyle(color: …)`, which inherits the font from `DefaultTextStyle`. **Plan default:** wrap `TalkerScreen` in `Theme(data: theme.copyWith(textTheme: theme.textTheme.apply(fontFamily: _logFontFamily)))`. The app bar keeps Anek because `appBarTheme.titleTextStyle` is set separately. `fontFamilyFallback` keeps Devanagari working. `TalkerKey.httpError` is coloured `danger`, not `primary` (it is an error). Request and response use `primary`.
9. **CLAUDE.md's Dependencies table.** It lists `# Device services:` as `geolocator` only. Adding `package_info_plus` there makes CLAUDE.md stale. **Plan default:** update `pubspec.yaml` and `tech-stack.md` (approved). Ask the user before editing CLAUDE.md, and list it in the summary.
10. **Spec defaults Q3–Q15 are assumed accepted** (all non-blocking): Force crash throws `ForcedTestCrash` through the global handlers (Q3). `ClearWeatherCache` clears `cached_weather` only (Q4). A failed preference save keeps the new state (Q5, plus point 4). There is no "follow device language" row (Q6). Pick mode is reused unchanged (Q7). Settings re-reads on tab activation, and Home picks up the change on its next load (Q8). The `AppLogger` provider serves `LogsPage` (Q9). There is no `/dev/logs` guard, and TalkerScreen stays in English (Q10). The fade is skipped under reduce motion (Q11, point 7). The value moves under the label from 1.6 (Q12). Canvas copy, DESIGN dividers (inset 56), the 24 section gap, `titleMedium` labels and no chevron on the info and dev-action rows (Q13). The new `appName` key (Q14). The Hindi drafts need native review (Q15). Before building T11–T14, open `ThemeSheetDark` on the canvas (Q13).

## File map
| Path | Create / Edit | Purpose |
|---|---|---|
| `lib/features/settings/domain/repositories/settings_repository.dart` | Edit | + `setUnits`, `setThemeMode`, `setLanguage`; drop the "Phase 4 adds" line |
| `lib/features/settings/domain/usecases/update_units_use_case.dart` | Create | `UpdateUnits` |
| `lib/features/settings/domain/usecases/update_theme_mode_use_case.dart` | Create | `UpdateThemeMode` |
| `lib/features/settings/domain/usecases/update_locale_use_case.dart` | Create | `UpdateLocale` |
| `test/features/settings/domain/usecases/update_{units,theme_mode,locale}_use_case_test.dart` | Create | 100 % domain tests |
| `lib/features/settings/data/datasources/settings_local_data_source.dart` | Edit | + `writeUnits`, `writeThemeMode`, `writeLanguage` |
| `lib/features/settings/data/repositories/settings_repository_impl.dart` | Edit | Three setters, `AppLogger` (Open point 4) |
| `test/features/settings/data/datasources/settings_local_data_source_test.dart` | Edit | Write + round-trip + failure cases |
| `test/features/settings/data/repositories/settings_repository_impl_test.dart` | Edit | Setter cases; constructor gains a logger |
| `lib/features/weather/domain/repositories/weather_repository.dart` | Edit | + `clearCache()` |
| `lib/features/weather/domain/usecases/clear_weather_cache_use_case.dart` | Create | `ClearWeatherCache` |
| `lib/features/weather/data/datasources/weather_local_data_source.dart` | Edit | + `clear()` |
| `lib/features/weather/data/repositories/weather_repository_impl.dart` | Edit | + `clearCache()` |
| `test/features/weather/domain/usecases/clear_weather_cache_use_case_test.dart` | Create | Domain test |
| `test/features/weather/data/datasources/weather_local_data_source_test.dart`, `…/repositories/weather_repository_impl_test.dart` | Edit | `clear` / `clearCache` cases |
| `pubspec.yaml`, `pubspec.lock`, `macos/Flutter/GeneratedPluginRegistrant.swift` | Edit / Regenerated | `package_info_plus` in `# Device services:` |
| `.claude/docs/tech-stack.md` | Edit | `package_info_plus` in the Device row |
| `lib/core/config/app_info.dart` | Create | `AppInfo` |
| `test/core/config/app_info_test.dart` | Create | `fromPackageInfo` |
| `lib/core/monitoring/forced_test_crash.dart` | Create | `ForcedTestCrash`, `throwForcedTestCrash()` |
| `test/core/monitoring/forced_test_crash_test.dart` | Create | Throws later, uncaught |
| `test/core/monitoring/global_error_handlers_test.dart` | Edit | + a `ForcedTestCrash` case |
| `lib/app/theme/tokens/app_durations.dart` | Edit | + `resolveFor` (Open point 7) |
| `test/app/theme/tokens/app_durations_test.dart` | Edit | `resolveFor` cases |
| `lib/core/l10n/arb/app_en.arb`, `app_hi.arb`, `lib/core/l10n/gen/*` | Edit / Regenerated | 34 keys from spec §10 + `settingsValueSemanticLabel` |
| `test/core/l10n/l10n_test.dart` | Edit | Placeholder keys |
| `lib/features/settings/presentation/cubit/app_settings_cubit.dart` | Edit | Three use cases, three methods |
| `test/features/settings/presentation/cubit/app_settings_cubit_test.dart` | Edit | Every row of spec §8's first table |
| `test/helpers/app_settings_cubit_helper.dart` | Create | `testAppSettingsCubit(...)` with saving fakes |
| `test/features/weather/presentation/pages/home_page_test.dart`, `day_detail_page_test.dart`, `city_weather_page_test.dart`, `…/widgets/weather_state_view_test.dart`, `test/features/favorites/presentation/pages/favorites_page_test.dart` | Edit | Use the helper; `set(...)` → `unitsChanged(...)` |
| `lib/features/settings/presentation/cubit/settings_state.dart` (+ `.freezed.dart`) | Create | `SettingsState`, `SettingsNotice` |
| `lib/features/settings/presentation/cubit/settings_cubit.dart` | Create | `SettingsCubit` |
| `test/features/settings/presentation/cubit/settings_cubit_test.dart` | Create | Every row of spec §8's second table |
| `lib/core/di/injection.config.dart` | Regenerated | New use cases, cubit, changed constructors |
| `test/core/di/injection_test.dart` | Edit | `F8 settings dependencies` group |
| `lib/app/app.dart` | Edit | `appInfo`, `logger`, providers, reduce-motion fade |
| `lib/bootstrap.dart` | Edit | Read `PackageInfo`; pass `appInfo` and `logger` |
| `test/helpers/pump_app.dart` | Edit | Provide `testAppInfo` |
| `test/app/app_test.dart` | Edit | New arguments, helper cubit, `SettingsCubit` mock, theme/locale/fade cases, F8 end-to-end group |
| `lib/app/router/app_router.dart` (+ `app_router.gr.dart`) | Edit / Regenerated | `LogsRoute` at `/dev/logs` |
| `test/app/router/app_router_test.dart` | Edit | `/dev/logs`; root route list |
| `lib/features/dev_tools/presentation/pages/logs_page.dart` | Create | `LogsPage` |
| `lib/features/dev_tools/presentation/.gitkeep` | Delete | The folder now has files |
| `test/features/dev_tools/presentation/pages/logs_page_test.dart` | Create | Logs page tests |
| `lib/features/settings/presentation/widgets/settings_tile.dart` | Create | `SettingsTile` |
| `lib/features/settings/presentation/widgets/settings_section.dart` | Create | `SettingsSection` (+ private `_Badge`) |
| `test/features/settings/presentation/widgets/settings_tile_test.dart`, `settings_section_test.dart` | Create | Widget tests |
| `test/goldens/features/settings/widgets/settings_tile_golden_test.dart` + `goldens/ci/*.png`, `goldens/macos/*.png` | Create | New golden |
| `lib/features/settings/presentation/pages/settings_page.dart` | Edit (rewrite body) | The real page; constructor unchanged |
| `test/features/settings/presentation/pages/settings_page_test.dart` | Edit (rewrite) | Page tests |
| `.claude/docs/project-overview.md`, `.claude/docs/DESIGN.md` | Edit | Record the F8 decisions |
| `lib/core/widgets/section_header.dart`, `option_sheet.dart`, `confirm_dialog.dart`, `lib/features/search/**`, existing goldens, `drift_schemas/**` | **Unchanged** | Checked in the gates |

## Packages and codegen
- **One new package (approved, Q2):** `flutter pub add package_info_plus`. pub adds it alphabetically, so move it straight into the `# Device services:` group under `geolocator` (A–Z). Change the group comment to `# Device services: location, permissions and the installed app version.` Add `package_info_plus` to the Device row in `.claude/docs/tech-stack.md`. Ask before touching CLAUDE.md (Open point 9).
- Everything else is installed and in tech-stack.md: `bloc`, `flutter_bloc`, `freezed_annotation`, `injectable`, `auto_route`, `drift`, `shared_preferences`, `talker_flutter` (`TalkerScreen`, `TalkerScreenTheme`, `TalkerKey`). Tests use `bloc_test`, `mocktail`, `alchemist`, `drift/native.dart` and `shared_preferences_platform_interface`. Firebase stays reserved (no `Firebase.initializeApp`).
- `dart run build_runner build --delete-conflicting-outputs` after T1 and T3 (injectable use cases), T7 (cubit constructor), T8 (freezed state + injectable cubit), T10 (route) and T14 (final check: no diff).
- `flutter gen-l10n` after T6.
- Goldens: `flutter test --update-goldens test/goldens/features/settings` **only** for the new golden (T13). Never run it over the whole `test/goldens` folder.

## Tasks

### T1. Extend the settings contract and add `UpdateUnits`, `UpdateThemeMode`, `UpdateLocale`  · layer: domain
- **Files:** `settings/domain/repositories/settings_repository.dart`, `settings/domain/usecases/update_units_use_case.dart`, `update_theme_mode_use_case.dart`, `update_locale_use_case.dart`, three test files under `test/features/settings/domain/usecases/`.
- **Do:**
  - Contract: delete the class doc line "Phase 4 adds the rest of the update methods." Add the three methods with the doc comments from spec §6, word for word: `Future<Result<void>> setUnits(Units units)`, `setThemeMode(AppThemeMode mode)`, `setLanguage(AppLanguage language)`. Import `core/utils/units.dart` and the two settings enums (pure Dart).
  - Each use case copies `SetHomeCity` exactly (`@injectable`, `const new(this._repository)`, one `call`):
    - `UpdateUnits`: `/// Saves the units the app shows. D2: presentation converts, so nothing is refetched.` `Future<Result<void>> call(Units units) => _repository.setUnits(units);`
    - `UpdateThemeMode`: `/// Saves the theme the user picked.` `call(AppThemeMode mode) => _repository.setThemeMode(mode);`
    - `UpdateLocale`: `/// Saves the app language. D3: strings come from ARB, so nothing is refetched. Once saved, the app stops following the device language.` `call(AppLanguage language) => _repository.setLanguage(language);`
  - Run build_runner (the new `@injectable`s land in `injection.config.dart`).
- **Tests (each file, `_MockSettingsRepository`):** `'saves imperial through setUnits and returns Success'`, `'returns the repository failure'` (`Err(CacheFailure)`). The same pair for theme (`AppThemeMode.dark`) and locale (`AppLanguage.hi`). `verify(...).called(1)` with the exact argument.
- **Covers:** AC-1.5, AC-2.3, AC-3.4 (domain side); spec §6
- **Done when:** build_runner clean; `flutter test test/features/settings/domain` passes; 100 % on the three files.
- [x] done

### T2. Add the settings writes to the data source and repository  · layer: data
- **Files:** `settings/data/datasources/settings_local_data_source.dart`, `settings/data/repositories/settings_repository_impl.dart`, their two test files, `lib/core/di/injection.config.dart` (regenerated).
- **Do:**
  - Data source: three methods next to `writeHomeCity`, each with the same doc tail ("Throws a `CacheException` when the disk write fails; the value still reads back for the rest of this session."):
    `Future<void> writeUnits(Units units) => _store.setString(PreferenceKey.units, units.name);`, `writeThemeMode(AppThemeMode mode)` → `PreferenceKey.themeMode`, `writeLanguage(AppLanguage language)` → `PreferenceKey.locale`. No DTO or mapper (enum names, F1 rule).
  - Repository (Open point 4): constructor `new(this._local, this._logger)` with `final AppLogger _logger;`. Add
    ```dart
    @override
    Future<Result<void>> setUnits(Units units) =>
        _save(PreferenceKey.units, () => _local.writeUnits(units));
    // setThemeMode / setLanguage the same way.

    // The new value stays live for this session (PreferencesStore keeps it in
    // memory), so the cubit shows nothing; the log is the only trace (Q5).
    Future<Result<void>> _save(PreferenceKey key, Future<void> Function() write) async {
      final result = await guardResult(write);
      if (result case Err(:final failure)) {
        _logger.warning('Could not save ${key.name} ($failure); kept for this session only');
      }
      return result;
    }
    ```
    `setHomeCity` and `getHomeCity` are unchanged. Run build_runner (the constructor changed).
- **Tests:**
  - Data source (`dataSourceWith({})` / `dataSourceOn(FailingPreferences())`): `'writeUnits stores the name under units'` (`store.getString(PreferenceKey.units) == 'imperial'`); the same for `themeMode` (`'dark'`) and `locale` (`'hi'`); `'round-trips every value through read()'` (loop over `Units.values`, `AppThemeMode.values` and `AppLanguage.values`: write, then `read()` field equals); `'each write throws a CacheException when the disk write fails'`; `'keeps the new value readable after a failed write'` (FailingPreferences: write `imperial`, catch, then `read().units == Units.imperial`).
  - Repository: build it with a `_MockAppLogger`. For each setter: `'returns Success and passes the value to the data source'`, `'returns Err(CacheFailure) and warns with the key on a CacheException'` (`verify(() => logger.warning(any(that: contains('units'))))`). `'logs nothing when a save succeeds'`. The existing tests stay green (only `setUp` changes).
- **Covers:** AC-1.5, AC-2.3, AC-3.4, spec §7, §13 (preference failure row)
- **Done when:** build_runner clean; `flutter test test/features/settings/data` passes.
- [x] done

### T3. Add `ClearWeatherCache` and the cache clear  · layer: domain + data (weather)
- **Files:** `weather/domain/repositories/weather_repository.dart`, `weather/domain/usecases/clear_weather_cache_use_case.dart`, `weather/data/datasources/weather_local_data_source.dart`, `weather/data/repositories/weather_repository_impl.dart`, `test/features/weather/domain/usecases/clear_weather_cache_use_case_test.dart`, `test/features/weather/data/datasources/weather_local_data_source_test.dart`, `test/features/weather/data/repositories/weather_repository_impl_test.dart`, `injection.config.dart`.
- **Do:**
  - Contract: add `clearCache()` with the spec §6 doc comment, word for word.
  - `ClearWeatherCache` (`@injectable`, `const new(this._repository)`): `/// Deletes every cached weather snapshot (Settings → Developer, dev flavor). The next load of any place starts with its skeleton and fetches (D1).` `Future<Result<void>> call() => _repository.clearCache();`
  - `WeatherLocalDataSource.clear()`: `/// Deletes every cached row. Throws a [CacheException] when the database can't be written.` `Future<void> clear() => _guard('clear', () => _db.delete(_db.cachedWeather).go());`. The `int` that `go()` returns is dropped: give it `_guard<int>` and wrap it, `() async { await …go(); }`, so the signature stays `Future<void>`. Update the class doc ("reads, writes and clears").
  - `WeatherRepositoryImpl.clearCache()`: `guardResult<void>(() => _local.clear());`
  - Run build_runner.
- **Tests:**
  - Use case: `'clears through the repository and returns Success'`; `'returns the repository failure'`.
  - Data source (in-memory, the existing `db`): `'clear deletes every cached_weather row'` (write two keys, `clear()`, `select(cachedWeather).get()` is empty); `'clear leaves favorites and recent_searches rows'` (insert one row in each through `db.into(...)` companions, then expect each count to be 1); `'clear on an empty table succeeds'`; extend `'throws CacheException when the table is broken'` with `clear()`.
  - Repository: `'clearCache returns Success'` (`when(local.clear).thenAnswer((_) async {})`); `'clearCache returns CacheFailure on CacheException'`.
- **Covers:** AC-6.4 (data), spec §7 (Drift), §12 D1/D7, §13 (Clear cache rows)
- **Done when:** build_runner clean; `flutter test test/features/weather/domain test/features/weather/data` passes.
- [x] done

### T4. Add `package_info_plus` and `AppInfo`  · layer: core
- **Files:** `pubspec.yaml`, `pubspec.lock`, `macos/Flutter/GeneratedPluginRegistrant.swift`, `.claude/docs/tech-stack.md`, `lib/core/config/app_info.dart`, `test/core/config/app_info_test.dart`.
- **Do:**
  - `flutter pub add package_info_plus`, then move it into `# Device services:` and update the comment (see Packages). Add it to tech-stack.md's `| Device |` row as `geolocator, package_info_plus (app version and build number for Settings → About; added 2026-12-04, F8)`.
  - `app_info.dart`:
    ```dart
    /// The installed app's version and build number, read once before `runApp`
    /// (F8 About). Holds nothing secret, so it is safe to log.
    final class AppInfo {
      const new({required this.version, required this.buildNumber});

      /// Builds it from the platform's [PackageInfo].
      factory fromPackageInfo(PackageInfo info) =>
          AppInfo(version: info.version, buildNumber: info.buildNumber);

      /// `versionName`, for example `1.0.0` (pubspec `version` before `+`).
      final String version;

      /// The build number, for example `1` (pubspec `version` after `+`).
      final String buildNumber;

      @override
      String toString() => 'AppInfo($version+$buildNumber)';
    }
    ```
    Match the codebase's constructor syntax (`const new(...)`, `factory fromPackageInfo(...)`), the same as `AppConfig`.
- **Tests:** `'fromPackageInfo maps version and build number'` (`PackageInfo(appName: 'Weather', packageName: 'com.example', version: '1.0.0', buildNumber: '1')`); `'toString shows version+build'`.
- **Covers:** AC-5.1 (data source of the version), Q2
- **Done when:** `flutter pub get` clean; `flutter analyze` 0 issues; `flutter test test/core/config` passes; `git diff pubspec.yaml` shows the package inside `# Device services:`.
- [x] done

### T5. Add `ForcedTestCrash` and `AppDurations.resolveFor`  · layer: core
- **Files:** `lib/core/monitoring/forced_test_crash.dart`, `test/core/monitoring/forced_test_crash_test.dart`, `test/core/monitoring/global_error_handlers_test.dart`, `lib/app/theme/tokens/app_durations.dart`, `test/app/theme/tokens/app_durations_test.dart`.
- **Do:**
  - `forced_test_crash.dart`:
    ```dart
    /// The error Settings → Developer → Force crash throws (dev flavor), to
    /// check crash reporting end to end. An [Error], not an exception: nothing
    /// should catch it.
    final class ForcedTestCrash extends Error {
      @override
      String toString() => 'ForcedTestCrash: Forced test crash from Settings (dev)';
    }

    /// Throws [ForcedTestCrash] on the next event-loop turn. Outside the
    /// caller's stack nothing can catch it, so it reaches the global handlers
    /// (`PlatformDispatcher.onError`) as uncaught: logged through `AppLogger`
    /// and sent to `CrashReporter` as fatal.
    void throwForcedTestCrash() => Timer.run(() => throw ForcedTestCrash());
    ```
  - `AppDurations`: add
    ```dart
    /// Returns [duration], or [Duration.zero] when [disableAnimations]. For
    /// code above `MaterialApp`'s `MediaQuery`, such as `App`'s theme fade.
    static Duration resolveFor(Duration duration, {required bool disableAnimations}) =>
        disableAnimations ? Duration.zero : duration;
    ```
    `resolve` becomes `resolveFor(duration, disableAnimations: MediaQuery.disableAnimationsOf(context))`.
- **Tests:**
  - `forced_test_crash_test.dart`: `'does not throw synchronously'` (`runZonedGuarded` around the call collects nothing before the event loop runs); `'throws ForcedTestCrash on a later turn'` (`final caught = Completer<Object>(); runZonedGuarded(throwForcedTestCrash, (e, _) => caught.complete(e)); expect(await caught.future, isA<ForcedTestCrash>());`); `'reads "Forced test crash from Settings (dev)"'`.
  - `global_error_handlers_test.dart`: `'logs a ForcedTestCrash and reports it as fatal'` (the same shape as the existing PlatformDispatcher case).
  - `app_durations_test.dart`: `'resolveFor returns the duration'`, `'resolveFor returns zero when animations are disabled'`. The existing `resolve` tests stay green.
- **Covers:** AC-6.5 (mechanism), AC-2.3 (reduce motion), Q3, Q11
- **Done when:** `flutter test test/core/monitoring test/app/theme/tokens` passes.
- [x] done

### T6. Add the ARB keys  · layer: core (l10n)
- **Files:** `lib/core/l10n/arb/app_en.arb`, `app_hi.arb`, `lib/core/l10n/gen/*` (regenerated), `test/core/l10n/l10n_test.dart`.
- **Do:**
  - Add a `// F8 Settings` block (a blank line and the keys) after the existing `homeCity` key. Put the 34 keys from spec §10 there, EN and HI exactly as in its table, plus `settingsValueSemanticLabel` (Open point 1) = EN `"{label}, {value}"`, HI `"{label}, {value}"`. Each `@key` gets a `description`. These keys have placeholders:
    - `versionValue`: `version`, `build` (`String`, examples `1.0.0`, `1`).
    - `settingsValueSemanticLabel`: `label`, `value` (`String`, examples `Units`, `Metric (°C)`). Description: "Screen reader label for a settings row or header followed by its value or badge."
  - Use these descriptions exactly: `languageNameEnglish` / `languageNameHindi`: "The language's own name; same in every locale." `appName`: "The app's display name, as on the home screen; not translated." `version`: "Settings → About row label." `flavor`: "Settings → About row label; the value is the build flavor id (dev or prod), not translated." `forceCrashBody`: "Force crash dialog body (dev only). The app does not close; the error is logged and reported."
  - Hindi drafts: copy spec §10. The review flag lives in DESIGN.md §8.2 and the changelog (T15), as in earlier phases (there is no in-file marker).
  - Run `flutter gen-l10n`. Named parameters are on, so calls look like `l10n.versionValue(version: '1.0.0', build: '1')`.
- **Tests:** `l10n_test.dart`: `versionValue(version: '1.0.0', build: '1')` → `'1.0.0 (1)'` in en and hi; `settingsValueSemanticLabel(label: 'Units', value: 'Metric (°C)')` → `'Units, Metric (°C)'`; `languageNameHindi` is `'हिन्दी'` in both locales; `languageHindi` is `'Hindi'` in en and `'हिन्दी'` in hi; `languageEnglish` is `'अंग्रेज़ी'` in hi. `arb_test.dart` passes unchanged.
- **Covers:** spec §10; copy for AC-1.1–1.2, 2.1–2.2, 3.1–3.2, 4.1, 5.1–5.2, 6.1, 6.4–6.5
- **Done when:** `flutter gen-l10n` clean; `flutter test test/core/l10n` passes.
- [x] done

### T7. Add `AppSettingsCubit`'s update methods and move the tests to a helper  · layer: presentation (cubit)
- **Files:** `settings/presentation/cubit/app_settings_cubit.dart`, `test/features/settings/presentation/cubit/app_settings_cubit_test.dart`, `test/helpers/app_settings_cubit_helper.dart` (new), `test/app/app_test.dart`, `test/features/weather/presentation/pages/home_page_test.dart`, `day_detail_page_test.dart`, `city_weather_page_test.dart`, `test/features/weather/presentation/widgets/weather_state_view_test.dart`, `test/features/favorites/presentation/pages/favorites_page_test.dart`, `injection.config.dart`, `test/core/di/injection_test.dart`.
- **Do:**
  - Cubit: `new(@factoryParam super.initialState, this._updateUnits, this._updateThemeMode, this._updateLocale);`. Class doc: drop "Phase 4 adds the update use cases" and add "Each change is emitted at once, so every formatter and string re-renders on the next frame, and then saved. It never touches weather use cases: units and language are presentation-only (D2, D3)."
    ```dart
    /// Switches the app to [units] and saves it. Picking the current units
    /// does nothing.
    Future<void> unitsChanged(Units units) async {
      if (units == state.units) return;
      emit(state.copyWith(units: units));
      // An Err keeps the new value: it is live for this session, and the
      // repository has logged the failed write (Q5).
      await _updateUnits(units);
    }
    ```
    `themeModeChanged(AppThemeMode mode)` and `languageChanged(AppLanguage language)` work the same way. Document that a null saved language counts as different, so picking the device's language saves it explicitly (Q6). No `isClosed` check is needed: the cubit doesn't emit after the await.
  - `test/helpers/app_settings_cubit_helper.dart`:
    ```dart
    /// An [AppSettingsCubit] whose saves always succeed, for widget tests that
    /// need the real cubit (units and language re-render) without storage.
    AppSettingsCubit testAppSettingsCubit([AppSettings initial = AppSettings.defaults]) =>
        AppSettingsCubit(initial, _SavingUpdateUnits(), _SavingUpdateThemeMode(), _SavingUpdateLocale());
    ```
    The three private `extends Fake implements UpdateX` classes return `const Result<void>.success(null)`.
  - Move every one-argument `AppSettingsCubit(...)` construction to `testAppSettingsCubit(...)`. In `home_page_test.dart`, `day_detail_page_test.dart` and `app_test.dart`, delete the `_TestAppSettingsCubit` subclass. Replace `settings.set(AppSettings.defaults.copyWith(units: Units.imperial))` with `await settings.unitsChanged(Units.imperial)`, and in app_test `cubit.set(…themeMode: dark)` with `await cubit.themeModeChanged(AppThemeMode.dark)`. The app_test `registerFactoryParam` returns `cubit = testAppSettingsCubit(settings)`. Change no assertions.
  - Run build_runner (the factory now resolves the three use cases).
- **Tests (`bloc_test`, a mocktail mock per use case, `registerFallbackValue` for `Units.metric`, `AppThemeMode.system` and `AppLanguage.en`):**
  - `'emits imperial at once and saves it through UpdateUnits'` (verify `called(1)` with `Units.imperial`).
  - `'emits nothing and saves nothing when the same units are picked'` (`verifyNever`).
  - `'keeps the new units when saving fails'` (`Err(CacheFailure)` → still `[imperial]`).
  - `'emits dark at once and saves it through UpdateThemeMode'`; `'emits nothing when the same theme is picked'`; `'keeps the new theme when saving fails'`.
  - `'saves the device language explicitly when language was null'` (seed defaults, `languageChanged(hi)` → `[defaults.copyWith(language: hi)]`); `'emits nothing when the same language is picked'`; `'keeps the new language when saving fails'`.
  - `'emits and saves each of two quick changes in order'` (`unitsChanged(imperial)` then `unitsChanged(metric)` without awaiting the first, so the saves are called in order).
  - The existing `'starts with the settings it was given and emits nothing'` and `'initial state equals the settings passed in'`, now built with the mocks.
  - `injection_test.dart` (in the `F1 start-up dependencies` group, the test `'build AppSettingsCubit from the settings passed in'`): unchanged assertions, which now also prove the three use cases resolve.
- **Covers:** AC-1.3, AC-1.4 (by construction: only settings use cases), AC-1.6, AC-2.3, AC-3.3, AC-3.4; spec §8 first table
- **Done when:** build_runner clean; `flutter test test/features/settings test/features/weather/presentation test/features/favorites/presentation test/app test/core/di` passes.
- [x] done

### T8. Add `SettingsState`, `SettingsNotice` and `SettingsCubit`  · layer: presentation (cubit)
- **Files:** `settings/presentation/cubit/settings_state.dart` (+ `.freezed.dart`), `settings/presentation/cubit/settings_cubit.dart`, `test/features/settings/presentation/cubit/settings_cubit_test.dart`, `injection.config.dart`, `test/core/di/injection_test.dart`.
- **Do:**
  - `settings_state.dart`: `@freezed sealed class SettingsNotice` with `const factory cacheCleared() = SettingsCacheClearedNotice;` and `const factory failed(Failure failure) = SettingsFailedNotice;`. `@freezed abstract class SettingsState` with `const factory({City? homeCity, @Default(false) bool isHomeCityLoaded, @Default(false) bool isClearingCache, SettingsNotice? notice}) = _SettingsState;`, and a doc on each field as in spec §8 (`notice` is "one-shot: shown once by the page, cleared on the next emission").
  - `SettingsCubit` (`@injectable`, `new(this._getHomeCity, this._setHomeCity, this._clearWeatherCache) : super(const SettingsState());`). Class doc: "The Settings page's own state: the home city tile and the dev-only Clear cache (F8). App-wide preferences live in `AppSettingsCubit`." It imports weather's **domain** `ClearWeatherCache` (presentation → another feature's domain is allowed; add a one-line comment saying so).
    - `Future<void> start()` and `Future<void> homeCityReloaded()` both call `_load()`: `final city = switch (await _getHomeCity()) { Success(:final value) => value, Err() => null }; if (isClosed) return; emit(state.copyWith(homeCity: city, isHomeCityLoaded: true, notice: null));`. A `homeCityReloaded` with no change emits nothing: Bloc drops a state equal to the current one. The doc says the data source already logs a damaged value.
    - `Future<void> homeCityPicked(City city)`: `switch (await _setHomeCity(city))`: `Success()` → `if (isClosed) return; emit(state.copyWith(homeCity: city, notice: null));`. `Err(:final failure)` → re-read with `_getHomeCity()` (the same switch), `if (isClosed) return;`, then `_emitNotice(SettingsNotice.failed(failure), homeCity: <read>)`.
    - `Future<void> clearCacheRequested()`: `if (state.isClearingCache) return; emit(state.copyWith(isClearingCache: true, notice: null));`, then `switch (await _clearWeatherCache())` → `Success()` → `_emitNotice(const SettingsNotice.cacheCleared(), isClearingCache: false)`; `Err(:final failure)` → `_emitNotice(SettingsNotice.failed(failure), isClearingCache: false)`. Check `isClosed` after the await.
    - `_emitNotice(SettingsNotice notice, {City? homeCity, bool? isClearingCache})` (F7 pattern): if `state.notice == notice`, first emit `state.copyWith(notice: null)`, so a repeated identical notice still shows. Then emit `state.copyWith(notice: notice, …)`. Write the optional-field copy without `is` checks. The simplest way is to build `next` from `state.copyWith(...)` for the given fields before the duplicate check.
    - Use exhaustive `switch`es only. No `try/catch`, no repository and no `getIt`.
  - Run build_runner.
- **Tests (`bloc_test`, mocks for the three use cases, `registerFallbackValue(pune)`; `pune` from `weather_fixtures.dart`, `mumbai` from `favorites_fixtures.dart`):**
  - `start`: `'emits the saved home city on start'` → `[SettingsState(homeCity: pune, isHomeCityLoaded: true)]`; `'emits no city, loaded, when none is saved'`; `'emits no city, loaded, and no notice when the read fails'`.
  - `homeCityReloaded`: `'emits nothing when the home city is unchanged'` (`seed: SettingsState(homeCity: pune, isHomeCityLoaded: true)`); `'emits the city changed elsewhere'` (→ mumbai).
  - `homeCityPicked`: `'saves the picked city through SetHomeCity and shows it'`; `'shows a failure notice and the read-back city when SetHomeCity fails'` (`GetHomeCity` returns mumbai → `[state(mumbai, notice: failed(cache))]`); `'shows a repeated identical failure notice again'` (seed already has that notice → `[state(notice: null), state(notice: failed)]`); `'clears an earlier notice on a successful pick'`.
  - `clearCacheRequested`: `'emits [clearing, cleared with notice] when the cache clears'`; `'emits [clearing, failed notice] when ClearWeatherCache fails'`; `'ignores a second clear while one is running'` (a `Completer`; call twice; `verify(...).called(1)`); `'does not emit after close'` (complete after `close()`, no error).
  - `injection_test.dart`: new group `'F8 settings dependencies'` (the same setUp/tearDown as the F3 group): `'resolve the F8 use cases'` (`UpdateUnits`, `UpdateThemeMode`, `UpdateLocale`, `ClearWeatherCache`); `'build a new SettingsCubit each time, starting empty'` (not `same`, `state == const SettingsState()`, close both); `'save units to preferences through UpdateUnits'` (on the in-memory preferences: `await getIt<UpdateUnits>()(Units.imperial)` → `Success`, and `getIt<GetSettings>()` returns imperial).
- **Covers:** AC-4.1, AC-4.3, AC-4.5, AC-4.6 (cubit side), AC-6.4 (cubit side); spec §8 second table; Q1
- **Done when:** build_runner clean; `flutter test test/features/settings/presentation/cubit test/core/di` passes; `settings_cubit.dart` and `app_settings_cubit.dart` ≥ 90 % line coverage.
- [x] done

### T9. Wire `AppInfo`, `AppLogger` and the reduce-motion fade into `App` and `bootstrap`  · layer: app
- **Files:** `lib/app/app.dart`, `lib/bootstrap.dart`, `test/helpers/pump_app.dart`, `test/app/app_test.dart`.
- **Do:**
  - `App`: add `required this.appInfo` and `required this.logger` (`AppInfo appInfo; AppLogger logger;`), each with a doc comment like `config`'s ("passed in because widgets don't resolve from `getIt` outside `BlocProvider`"). Update the class doc to say it exposes `AppConfig`, `AppInfo` (Settings → About) and `AppLogger` (the dev log viewer). Replace the single `RepositoryProvider<AppConfig>.value` with `MultiRepositoryProvider(providers: [RepositoryProvider<AppConfig>.value(value: widget.config), RepositoryProvider<AppInfo>.value(value: widget.appInfo), RepositoryProvider<AppLogger>.value(value: widget.logger)], child: …)`.
  - Reduce motion (Open point 7): `class _AppState extends State<App> with WidgetsBindingObserver`. `late bool _disableAnimations;` In `initState`, `WidgetsBinding.instance.addObserver(this); _disableAnimations = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;`. `didChangeAccessibilityFeatures()` → `setState` with the new value. `dispose` removes the observer. `themeAnimationDuration: AppDurations.resolveFor(AppDurations.base, disableAnimations: _disableAnimations)`, with the comment "Above MaterialApp there is no MediaQuery, so the platform flag is read directly."
  - `bootstrap.dart`: after step 3, add `// 3b. The installed version for Settings → About; nothing secret.` `final appInfo = AppInfo.fromPackageInfo(await PackageInfo.fromPlatform());`. Pass `appInfo: appInfo` and `logger: getIt<AppLogger>()` to `App`. Update the class doc's step list.
  - `pump_app.dart`: `/// The version Settings → About shows in tests.` `const testAppInfo = AppInfo(version: '1.0.0', buildNumber: '1');`. Wrap with `MultiRepositoryProvider` providing `testConfig(flavor)` and `testAppInfo`. Do not provide `AppLogger` here (`LogsPage`'s test provides its own).
  - `app_test.dart`: pass `appInfo: testAppInfo` and `logger: AppLogger(Talker(settings: TalkerSettings(useConsoleLogs: false)))`. In `setUp`, register a `_MockSettingsCubit extends MockCubit<SettingsState> implements SettingsCubit` (`whenListen(..., const Stream.empty(), initialState: const SettingsState(isHomeCityLoaded: true))`; stub `start` and `homeCityReloaded` → `Future.value()`), so the Settings tab builds once T14 lands. It is harmless before then.
- **Tests (`app_test.dart`, new cases):** `'exposes AppInfo and AppLogger to widgets below MaterialApp'` (`same`); `'switches Theme.of to dark when AppSettingsCubit changes to dark'` (`await cubit.themeModeChanged(AppThemeMode.dark)`, `pumpAndSettle`, `Theme.of(context).brightness == Brightness.dark` under `MainShellPage`); `'switches the locale to Hindi when AppSettingsCubit changes language'` (`Localizations.localeOf` is `hi`, and `l10n.tabHome == 'होम'`); `'follows a device brightness change while the theme is system'` (AC-2.4: `platformBrightnessTestValue` light → dark, then `pumpAndSettle` → dark); `'skips the theme fade when the platform disables animations'` (`tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: true)` before pumping → `themeAnimationDuration == Duration.zero`; clear in `addTearDown`); `'turns the theme fade off when reduce motion is switched on while running'` (set the value after the first pump, `pump`, expect zero). The existing `'uses … the base theme animation'` stays green.
- **Covers:** AC-2.3 (fade + reduce motion), AC-2.4, AC-3.3 (locale), AC-5.1 (provider), AC-6.3 (logger provider); Q9, Q11
- **Done when:** `flutter test test/app` passes; `flutter analyze` 0 issues.
- [x] done

### T10. Add `LogsRoute` and `LogsPage`  · layer: presentation (dev tools)
- **Files:** `lib/app/router/app_router.dart` (+ `app_router.gr.dart`), `test/app/router/app_router_test.dart`, `lib/features/dev_tools/presentation/pages/logs_page.dart`, `lib/features/dev_tools/presentation/.gitkeep` (delete), `test/features/dev_tools/presentation/pages/logs_page_test.dart`.
- **Do:**
  - Router: add `AutoRoute(page: LogsRoute.page, path: '/dev/logs'),` after Day detail. Append to the router doc: "The dev log viewer (F8) is a root route at `/dev/logs`. It has no guard: it is reachable only from Settings' dev-only section, and v1 has no deep links." Run build_runner. Check that only `LogsRoute` is added to `app_router.gr.dart`.
  - `LogsPage` (`@RoutePage()`, `StatelessWidget`, `const new({super.key})`). Doc: "The Talker log history (dev flavor, DESIGN.md §5.6, §6.10), with TalkerScreen's own share, clear and filter actions. TalkerScreen's built-in strings stay English (dev tool)."
    ```dart
    @override
    Widget build(BuildContext context) {
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      final colors = context.colors;
      return Theme(
        // DESIGN.md §5.6: monospace log text; JetBrains Mono isn't bundled.
        data: theme.copyWith(textTheme: theme.textTheme.apply(fontFamily: _logFontFamily)),
        child: TalkerScreen(
          talker: context.read<AppLogger>().talker,
          appBarTitle: context.l10n.logs,
          theme: TalkerScreenTheme(
            backgroundColor: scheme.surface,            // bg
            cardColor: scheme.surfaceContainerLowest,   // surface
            textColor: scheme.onSurface,                // ink
            logColors: { … },
          ),
        ),
      );
    }
    static const _logFontFamily = 'monospace';
    ```
    `logColors` (Open point 8): `TalkerKey.error`, `.critical`, `.exception`, `.httpError` → `scheme.error`; `.warning` → `colors.warning`; `.info` → `scheme.onSurface`; `.debug`, `.verbose` → `scheme.onSurfaceVariant`; `.httpRequest`, `.httpResponse`, `.route` → `scheme.primary`; `.blocEvent`, `.blocTransition`, `.blocCreate`, `.blocClose` → `colors.success`. Build the map in a private top-level function `Map<String, Color> _logColors(ColorScheme scheme, AppColors colors)` (it returns a map, not a widget). No `getIt`.
- **Tests:**
  - `app_router_test.dart`: `'has logs at /dev/logs with no guard'`; add `LogsRoute.name` to the `'has exactly the … root routes'` list and rename that test.
  - `logs_page_test.dart` (a real `Talker(settings: TalkerSettings(useConsoleLogs: false))` provided through `RepositoryProvider<AppLogger>.value(value: AppLogger(talker))` above `pumpApp`): `'shows a message logged through the app Talker'` (`talker.info('hello logs')` → `find.textContaining('hello logs')`); `'titles the page "Logs"'`; `'colours the screen from Atmos tokens'` (`tester.widget<TalkerScreen>(...)`: `theme.backgroundColor == scheme.surface`, `cardColor == scheme.surfaceContainerLowest`, `logColors[TalkerKey.error] == scheme.error`, `[TalkerKey.warning] == colors.warning`, `[TalkerKey.httpRequest] == scheme.primary`, `[TalkerKey.blocEvent] == colors.success`), in light and dark; `'uses a monospace text theme'` (the `Theme` above `TalkerScreen` has `bodyMedium.fontFamily == 'monospace'`); `'shows "Logs" in Hindi too'` (title `लॉग`).
- **Covers:** AC-6.3, AC-6.6; spec §9 (route), Q9, Q10
- **Done when:** build_runner clean (only `LogsRoute` added); `flutter test test/app/router test/features/dev_tools` passes.
- [x] done

### T11. Build `SettingsTile`  · layer: presentation (widget)
- **Files:** `settings/presentation/widgets/settings_tile.dart`, `test/features/settings/presentation/widgets/settings_tile_test.dart`.
- **Do:** `class SettingsTile extends StatelessWidget`, with the constructor as in spec §5: `const new({required this.icon, required this.label, this.value, this.onTap, this.showChevron = true, this.isDestructive = false, super.key})`. Doc: "One row of a Settings section (DESIGN.md §5.5): an icon well, a label, the current value and a chevron. A null [onTap] makes it informational (no ink, no chevron, not a button)." Static consts with *why* comments citing DESIGN.md §5.5: `wellSize = 36`, `iconSize = 20`, `chevronSize = 20`, `stackedTextScale = 1.6` (the same threshold as the hero and the favourite tile, spec Q12).
  - Build:
    ```
    final stacked = MediaQuery.textScalerOf(context).scale(1) >= stackedTextScale;
    final value = this.value;
    final hasChevron = onTap != null && showChevron;
    Semantics(
      container: true,
      button: onTap != null,
      onTap: onTap,
      label: value == null || value.isEmpty
          ? label
          : l10n.settingsValueSemanticLabel(label: label, value: value),
      excludeSemantics: true,
      child: ListTile(
        onTap: onTap,
        horizontalTitleGap: AppSpacing.s4,
        leading: _Well(icon: icon, color: fg),
        title: stacked || value == null ? Text(label, style: labelStyle) : _LabelAndValue(label:, value:, labelStyle:),
        subtitle: stacked && value != null ? Text(value) : null,   // listTileTheme: body, ink-muted; wraps
        trailing: hasChevron ? Icon(Icons.chevron_right_rounded, size: chevronSize, color: scheme.onSurfaceVariant) : null,
      ),
    )
    ```
    `fg = isDestructive ? scheme.error : scheme.onSurface`. `labelStyle = isDestructive ? context.text.titleMedium?.copyWith(color: scheme.error) : null` (null keeps `listTileTheme`'s `titleMedium`).
  - `_Well`: `SizedBox.square(dimension: wellSize, child: DecoratedBox(decoration: BoxDecoration(color: scheme.surfaceContainer /* surface-2 */, shape: BoxShape.circle), child: Center(child: Icon(icon, size: iconSize, color: color))))`.
  - `_LabelAndValue` (Open point 3): `Row(children: [Flexible(child: Text(label, style: labelStyle)), const SizedBox(width: AppSpacing.s3), Expanded(child: Text(value, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)))])`.
  - No other raw values. `const` constructors. No business logic.
- **Tests (`pumpApp`):** `'shows the label, the value and a chevron'`; `'hides the chevron when showChevron is false'`; `'is informational with no onTap: no ink, no chevron, not a button'` (no `InkWell` with `onTap`; semantics without `isButton`); `'calls onTap when tapped'`; `'reads "Units, Metric (°C)" as one button node'` (`matchesSemantics(label: …, isButton: true, hasTapAction: true)`); `'reads only the label when there is no value'`; `'draws a destructive label and icon in colorScheme.error'`; `'fills the well with surface-2'` (`DecoratedBox` colour `scheme.surfaceContainer`); `'ellipsizes a long value on one line at 1.0'`; `'moves the value under the label from text scale 1.6'` (the value `Text` is a descendant of `ListTile.subtitle`'s slot; check via `tester.getTopLeft(value).dy > getBottomLeft(label).dy - 1`); `'does not overflow at text scale 2.0 on 320 wide'` (long label and value); `'renders in the dark theme'`.
- **Covers:** AC-1.1, AC-2.1, AC-3.1, AC-4.1, AC-5.1, AC-6.1 (row looks), AC-7.2, AC-7.3; spec §11 tiles
- **Done when:** `flutter test test/features/settings/presentation/widgets/settings_tile_test.dart` passes.
- [x] done

### T12. Build `SettingsSection`  · layer: presentation (widget)
- **Files:** `settings/presentation/widgets/settings_section.dart`, `test/features/settings/presentation/widgets/settings_section_test.dart`.
- **Do:** `const new({required this.title, required this.children, this.badge, super.key})` (Open point 2). Doc: "A Settings group (DESIGN.md §5.5): a `SectionHeader`, optionally with a badge such as the dev-only `DEV` chip, over a card of `SettingsTile`s with inset dividers."
  - `static const double dividerIndent = 56;` with the comment "DESIGN.md §5.5: dividers inset 56 (the canvas draws them full width; DESIGN wins, spec Q13)".
  - Build: `Column(crossAxisAlignment: stretch, mainAxisSize: min, children: [_Header(title:, badge:), Card(child: Column(children: [for (final (i, tile) in children.indexed) ...[if (i > 0) const Divider(indent: dividerIndent, height: 1), tile]]))])`. `Card` takes `cardTheme` (surface, `radius-lg`, 1 dp border, elevation 0, anti-alias clip, margin 0).
  - `_Header`: no `badge` → `SectionHeader(title: title)`. With `badge` → `Semantics(header: true, label: l10n.settingsValueSemanticLabel(label: title, value: badge), excludeSemantics: true, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Flexible(child: SectionHeader(title: title)), const SizedBox(width: AppSpacing.s2), _Badge(text: badge)]))`.
  - `_Badge` (the spec's `_DevChip` styling): `DecoratedBox(decoration: BoxDecoration(color: context.colors.devRibbon, borderRadius: AppRadius.borderFull), child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2, vertical: _badgeVerticalPadding), child: Text(text, style: context.text.labelSmall?.copyWith(color: context.colors.onDevRibbon))))` with `static const double _badgeVerticalPadding = 1; // canvas: a 1 px vertical inset keeps the chip on the overline's line height`. The overline is `labelSmall`. The badge text is never upper-cased in code; `DEV` is already upper case in every locale.
- **Tests:** `'shows the header and the tiles in a card'`; `'puts an inset-56 divider between tiles and none after the last'` (two `Divider`s for three tiles, each `indent == 56`); `'shows no divider for a single tile'`; `'draws the badge in dev-ribbon with on-dev-ribbon text'`; `'reads "Developer, DEV" as one header node'` (`matchesSemantics(label: 'Developer, DEV', isHeader: true)`); `'keeps the plain SectionHeader semantics without a badge'`; `'does not overflow at text scale 2.0 on 320 wide'`; `'renders in Hindi with no upper-casing'`.
- **Covers:** AC-6.1 (header + chip), AC-6.2 (section shape), AC-7.3; spec §11 headers
- **Done when:** `flutter test test/features/settings/presentation/widgets` passes; `test/core/widgets/section_header_test.dart` passes unchanged.
- [x] done

### T13. Add the `SettingsTile` golden  · layer: presentation (golden)
- **Files:** `test/goldens/features/settings/widgets/settings_tile_golden_test.dart`, `test/goldens/features/settings/widgets/goldens/ci/settings_tile_{light,dark}.png`, the same under `goldens/macos/`.
- **Do:** copy the shape of `detail_tile_golden_test.dart` (synchronous `main`, `unawaited(goldenTest(...))`, `GoldenFrame` with `GoldenDevice.phone.width`, `Padding(AppSpacing.s4)`). For `light` and `dark`: `goldenTest('SettingsTile ($name)', fileName: 'settings_tile_$name', builder: () => GoldenTestGroup(columns: 1, children: [...]))` with four scenarios. Each tile sits inside a `Card` so the surface matches the page:
  - `value + chevron`: `Icons.thermostat_rounded`, "Units", "Metric (°C)", `onTap: () {}`.
  - `informational`: `Icons.info_outline_rounded`, "Version", "1.0.0 (1)", `onTap: null`.
  - `destructive`: `Icons.bolt_rounded`, "Force crash", `onTap: () {}`, `showChevron: false`, `isDestructive: true`.
  - `no value + chevron`: `Icons.bug_report_outlined`, "Logs", `onTap: () {}`.
  Height about 110 per scenario (adjust so nothing clips). Text scale 1.0 only (`SettingsTile` isn't starred in DESIGN.md §9).
  - Generate **only** these: `flutter test --update-goldens test/goldens/features/settings`. Then run `flutter test test/goldens` without the flag. Every existing golden must pass unchanged.
- **Tests:** the golden test itself.
- **Covers:** spec §14 golden; AC-7.3 (light and dark)
- **Done when:** `flutter test test/goldens` passes; `git status test/goldens` shows only new files under `features/settings/`.
- [x] done

### T14. Build `SettingsPage`  · layer: presentation (page)
- **Files:** `settings/presentation/pages/settings_page.dart`, `test/features/settings/presentation/pages/settings_page_test.dart` (rewrite), `test/app/app_test.dart` (F8 group).
- **Do:**
  - `SettingsPage` (constructor and `@RoutePage()` unchanged). Doc: "App settings (F8, DESIGN.md §5.5, §6.9): units, theme and language (app-wide, through `AppSettingsCubit`), the home city, About, and a dev-only Developer section gated on `AppConfig.flavor`." `build` → `BlocProvider(create: (_) { final cubit = getIt<SettingsCubit>(); unawaited(cubit.start()); return cubit; }, child: const _SettingsView())`. No other `getIt`.
  - `_SettingsView` (`StatefulWidget`, Open point 5). State fields: `TabsRouter? _tabs; String? _routeName; bool _wasActive = true;`. In `didChangeDependencies`, if `_tabs == null`: `final data = context.findAncestorWidgetOfExactType<RouteDataScope>()?.routeData;` and `if (data?.router case final TabsRouter tabs) { _tabs = tabs..addListener(_onTabsChanged); _routeName = data!.name; }`. `_onTabsChanged`: `final active = _tabs!.current.name == _routeName; if (active && !_wasActive) unawaited(context.read<SettingsCubit>().homeCityReloaded()); _wasActive = active;`. `dispose` removes the listener. Comment: "AutoTabsRouter keeps this tab alive, so the home city is re-read whenever the tab comes back (it may have changed on Home or in onboarding, Q8)."
  - `build`: `BlocListener<SettingsCubit, SettingsState>(listenWhen: (p, c) => c.notice != null && c.notice != p.notice, listener: (context, state) => _showNotice(context, state.notice!), child: Scaffold(body: SafeArea(bottom: false, child: LayoutBuilder(builder: (context, constraints) { … ListView(padding: EdgeInsets.fromLTRB(h, 0, h, _listBottomPadding), children: [const _Title(), const _PreferencesSection(), _gap, const _LocationSection(), _gap, const _AboutSection(), if (context.read<AppConfig>().flavor.isDev) ...[_gap, const _DeveloperSection()]]) }))))`. Here `h` is the F7 formula: compact → `pagePadding(size)`; medium and expanded → `max(pagePadding(size), (constraints.maxWidth - AppBreakpoints.maxContentWidth) / 2)`. `_gap = SizedBox(height: AppSpacing.s6)`. `static const double _listBottomPadding = AppSpacing.s12 + AppSpacing.s10;` with the comment "keeps the last tile clear of the floating snackbar (48 + its margins)", as in F7. Under the prod flavor the Developer widgets are never built (AC-6.2).
  - `_showNotice`: an exhaustive switch. `SettingsCacheClearedNotice()` → `showAppSnackBar(context, l10n.cacheCleared)`; `SettingsFailedNotice(:final failure)` → `showAppSnackBar(context, FailureCopy.of(failure, l10n).title)`.
  - `_Title`: `Padding(padding: EdgeInsets.only(top: AppSpacing.s2, bottom: AppSpacing.s4), child: Semantics(header: true, child: Text(l10n.tabSettings, style: context.text.headlineSmall)))`.
  - `_PreferencesSection`: `final settings = context.select((AppSettingsCubit c) => c.state);`, `final language = settings.language ?? _languageOf(Localizations.localeOf(context));`. `SettingsSection(title: l10n.settingsPreferences, children: [SettingsTile(icon: Icons.thermostat_rounded, label: l10n.units, value: switch (settings.units) { Units.metric => l10n.unitsMetricValue, Units.imperial => l10n.unitsImperialValue }, onTap: () => unawaited(_pickUnits(context, settings.units))), …theme (`Icons.contrast_rounded`, `themeSystem` / `themeLight` / `themeDark`), …language (`Icons.translate_rounded`, `_endonym(language, l10n)`)])`. Top-level private helpers that return values, not widgets: `AppLanguage _languageOf(Locale l) => AppLanguage.values.asNameMap()[l.languageCode] ?? AppLanguage.en;` (`MaterialApp` resolves an unsupported device language to `en`), and `String _endonym(AppLanguage l, AppLocalizations l10n) => switch (l) { AppLanguage.en => l10n.languageNameEnglish, AppLanguage.hi => l10n.languageNameHindi };`.
  - Pickers (top-level `Future<void>` functions; read the cubit before the await):
    - `_pickUnits`: `final cubit = context.read<AppSettingsCubit>(); final picked = await showOptionSheet<Units>(context, title: l10n.units, options: [OptionSheetItem(value: Units.metric, label: l10n.unitsMetric, subtitle: l10n.unitsMetricDetail), OptionSheetItem(value: Units.imperial, label: l10n.unitsImperial, subtitle: l10n.unitsImperialDetail)], selected: current); if (picked == null || picked == current) return; await cubit.unitsChanged(picked);`
    - `_pickTheme`: options are system (`themeSystemDefault`, subtitle `themeSystemDetail`), light (`themeLight`) and dark (`themeDark`), then `cubit.themeModeChanged`.
    - `_pickLanguage(context, resolved)`: options `en` (label `languageNameEnglish`, subtitle `_differs(l10n.languageEnglish, l10n.languageNameEnglish)`) and `hi` (label `languageNameHindi`, subtitle `_differs(l10n.languageHindi, l10n.languageNameHindi)`), `selected: resolved`. Here `String? _differs(String a, String b) => a == b ? null : a;`. Then `if (picked == null || picked == settings.language) return; await cubit.languageChanged(picked);`. It compares against the **saved** language, not the resolved one, so with nothing saved, picking the resolved language still saves it (AC-3.4, spec §13 table).
  - `_LocationSection`: `context.select((SettingsCubit c) => (c.state.homeCity, c.state.isHomeCityLoaded))`. The value is `!loaded ? null : city?.name ?? l10n.homeCityNotSet`. Tile `Icons.location_on_rounded`, `l10n.homeCity`, `onTap: () => unawaited(_pickHomeCity(context))`. `_pickHomeCity`: `final cubit = context.read<SettingsCubit>(); final city = await context.router.push<City>(SearchRoute(purpose: SearchPurpose.pickHomeCity)); if (!context.mounted || city == null) return; await cubit.homeCityPicked(city);`.
  - `_AboutSection`: `final info = context.read<AppInfo>(); final version = l10n.versionValue(version: info.version, build: info.buildNumber);` Tiles: `Icons.info_outline_rounded` `l10n.version` → `version` (no `onTap`); `Icons.sell_outlined` `l10n.flavor` → `context.read<AppConfig>().flavor.name` (no `onTap`); `Icons.description_outlined` `l10n.openSourceLicences` → `onTap: () => showLicensePage(context: context, applicationName: l10n.appName, applicationVersion: version)`.
  - `_DeveloperSection`: `SettingsSection(title: l10n.settingsDeveloper, badge: l10n.devRibbon, children: [SettingsTile(icon: Icons.bug_report_outlined, label: l10n.logs, onTap: () => unawaited(context.router.push(const LogsRoute()))), SettingsTile(icon: Icons.bolt_rounded, label: l10n.forceCrash, isDestructive: true, showChevron: false, onTap: () => unawaited(_confirmForceCrash(context))), SettingsTile(icon: Icons.cleaning_services_outlined, label: l10n.clearCache, showChevron: false, onTap: () => unawaited(_confirmClearCache(context)))])`.
    - `_confirmClearCache`: `final cubit = context.read<SettingsCubit>(); if (await showConfirmDialog(context, title: l10n.clearCacheTitle, body: l10n.clearCacheBody, confirmLabel: l10n.clear)) await cubit.clearCacheRequested();`
    - `_confirmForceCrash`: `if (await showConfirmDialog(context, title: l10n.forceCrashTitle, body: l10n.forceCrashBody, confirmLabel: l10n.forceCrashConfirm)) throwForcedTestCrash();`
  - Imports: weather's domain `ClearWeatherCache` is reached only through the cubit. The page imports `app_router.gr.dart` (for `SearchRoute`, `LogsRoute`), `features/search/domain/entities/search_purpose.dart`, `features/location/domain/entities/city.dart` and core. It must not import any `data/` or other feature's `presentation/`.
- **Tests (`settings_page_test.dart`, rewrite):** `_MockSettingsCubit extends MockCubit<SettingsState> implements SettingsCubit`, `_MockStackRouter`, and a real `testAppSettingsCubit()` (T7), or one built with mocktail use-case mocks where saves are verified. Register `getIt.registerFactory<SettingsCubit>(() => cubit)` in `setUp` and `await getIt.reset()` in `tearDown`. Stub `start`, `homeCityReloaded`, `homeCityPicked(any())` and `clearCacheRequested()` → `Future.value()`. `pumpPage({flavor, locale, textScale, size, settings})` = `tester.view` size + `pumpApp(StackRouterScope(controller: router, stateHash: 0, child: BlocProvider<AppSettingsCubit>.value(value: settings, child: const SettingsPage())), flavor:, locale:, textScale:, disableAnimations: true)`. Cases:
  - `'calls start when it is created'`.
  - `'shows four sections with the DEV chip in dev'` (texts PREFERENCES, LOCATION, ABOUT, DEVELOPER, DEV); `'builds no Developer section in prod'` (no "Developer", "Logs", "Force crash", "Clear cache" in `find.text`, nor in `find.bySemanticsLabel(RegExp('Developer|Logs|Force crash|Clear cache'))`).
  - Values: `'shows "Metric (°C)", "System" and "English" for the defaults'`; `'shows "Imperial (°F)", "Dark" and "हिन्दी"'` (settings seeded); `'shows the device language when none is saved'` (locale `hi` and `language: null` → "हिन्दी"); `'shows the home city name, "Not set", or nothing before the first read'` (three states); `'shows "1.0.0 (1)" and "dev"'`, and `"prod"` under prod.
  - Units: `'opens the units sheet with both rows and subtitles'` (title "Units", "Metric", "°C · km/h · hPa · km", "Imperial", "°F · mph · inHg · mi"); `'picking Imperial calls unitsChanged and saves'` (mocked `UpdateUnits` verified with `Units.imperial`, state imperial); `'dismissing the sheet changes nothing'` (tap the barrier, `verifyNever`); `'picking the selected value changes nothing'`.
  - `'re-renders a temperature elsewhere on screen in °F after picking Imperial'`: a probe `Builder` next to the page shows `UnitFormatter(units: context.select((AppSettingsCubit c) => c.state.units), locale: 'en').temperature(20)` with `l10n.degreesValue`, and it changes "20°" → "68°". Register mocks for `FetchWeather` and `GetCachedWeather` in `getIt` and `verifyZeroInteractions` on both (D2).
  - Theme: `'opens the theme sheet with System default and its subtitle'`; `'picking Dark calls themeModeChanged'`.
  - Language: `'shows endonyms with the subtitle only when it differs, in English'` ("हिन्दी" has the subtitle "Hindi"; "English" has none); `'… in Hindi'` ("English" has the subtitle "अंग्रेज़ी"; "हिन्दी" has none); `'picking हिन्दी calls languageChanged(hi)'`; `'picking the resolved language when none is saved still saves it'`.
  - Home city: `'pushes Search in pick mode and saves the returned city'` (`when(() => router.push<City>(any())).thenAnswer((_) async => mumbai)` → `verify(() => router.push<City>(SearchRoute(purpose: SearchPurpose.pickHomeCity)))` and `verify(() => cubit.homeCityPicked(mumbai))`); `'saves nothing when Search returns no city'`.
  - `'opens the licence page'`: tap the tile, then `pump()` + `pump(const Duration(milliseconds: 500))`, **not** `pumpAndSettle` (risk 4), then `find.byType(LicensePage)`.
  - `'pushes LogsRoute from Logs'`.
  - Clear cache: `'asks before clearing, and Cancel does nothing'` (dialog title and body text; `verifyNever(clearCacheRequested)`); `'Clear calls clearCacheRequested'`; `'shows "Cache cleared" once for a cacheCleared notice'` (`whenListen` with two states carrying the same notice instance after an unrelated change → one `SnackBar`); `'shows "Something went wrong" for a failed notice'`.
  - Force crash (Open point 6): `'asks before crashing, and Cancel throws nothing'`; `'"Crash now" throws ForcedTestCrash outside the tap'`: `final errors = <Object>[]; await runZonedGuarded(() async { await tester.tap(find.text('Force crash')); await tester.pumpAndSettle(); await tester.tap(find.text('Crash now')); await tester.pumpAndSettle(); }, (e, _) => errors.add(e)); expect(errors.single, isA<ForcedTestCrash>());`.
  - Semantics: `'reads each tile as one labelled node'` ("Units, Metric (°C)" button; "Version, 1.0.0 (1)" not a button; "Force crash" button); `'reads the title and section headers as headers'`.
  - Layout: `'uses 16 padding at 390 wide'`; `'centres a column of at most 640 at 700 and 1194 wide'` (the `Card` width ≤ 640 and its left edge `(width - cardWidth) / 2` within 1). `'does not overflow at text scale 2.0'` on 390 × 844 and 320 × 568, in dev; `'renders in the dark theme'`; `'shows Hindi copy'` (title "सेटिंग्स", "प्राथमिकताएँ").
  - The old `'builds'` test is removed.
- **Tests (`app_test.dart`, new group `'Settings tab (F8)'`, real router and shell, the `_MockSettingsCubit` from T9, the real helper `AppSettingsCubit`):** `'re-reads the home city when the Settings tab becomes active again'` (Settings → Home → Settings: `verify(cubit.start).called(1)`, `verify(cubit.homeCityReloaded).called(1)`); `'switching units sends no event to WeatherBloc'` (open Settings, pick Imperial, `pumpAndSettle`, `verifyNever(() => weatherBloc.add(any()))`, D2 / AC-1.4); `'switching to हिन्दी re-renders the app in Hindi with no weather event'` (`Localizations.localeOf` is `hi`, the title is "सेटिंग्स", the nav label is "होम", and `verifyNever(weatherBloc.add)`, D3 / AC-3.3).
- **Covers:** AC-1.1–1.6, AC-2.1–2.3, AC-3.1–3.4, AC-4.1–4.6, AC-5.1–5.2, AC-6.1–6.6, AC-7.1–7.3
- **Done when:** `flutter test test/features/settings test/app` passes; build_runner produces no diff in `app_router.gr.dart` beyond T10's `LogsRoute`.
- [x] done

### T15. Record the F8 decisions in the docs  · layer: docs
- **Files:** `.claude/docs/project-overview.md`, `.claude/docs/DESIGN.md` (tech-stack.md was done in T4).
- **Do (only what the user approved; list anything unapproved in the summary instead):**
  - Overview §4 F8: "Force crash" → "(throws a test error through the global handlers to `CrashReporter`; Crashlytics records it once Firebase lands)". §9: weather row + `ClearWeatherCache` (Settings → Developer; clears `cached_weather` only). §10: add the row `| SettingsCubit | Settings tab | Cubit | Home city tile (re-read when the tab becomes active), save a picked home city, dev Clear cache; uses GetHomeCity, SetHomeCity, ClearWeatherCache |`, and change `AppSettingsCubit`'s note to "Theme, units, locale; update methods emit at once, then save (UpdateUnits / UpdateThemeMode / UpdateLocale)". §11 SharedPreferences: "units / themeMode / locale are written as enum names; a failed write keeps the value for the session and is logged."
  - DESIGN.md §5.5: the `SettingsTile` API (value in the title row, under the label from 1.6, no chevron for informational and dev-action rows, `danger` for Force crash), the `SettingsSection` badge, the units, theme and language sheet copy (subtitles, endonyms). §5.6: the log colour map, `httpError` as `danger`, monospace through the text theme. §6.9: no app bar (the title scrolls), one centred 640 column on medium and expanded, reduce motion skips the theme fade. §6.10: no guard, English-only TalkerScreen chrome. §8.2: the F8 keys are in `app_en.arb` / `app_hi.arb` (including `settingsValueSemanticLabel`); the Hindi drafts need native review. §11: a `v1.11 (2026-12-04)` changelog line for F8 that also says `ThemeSheetDark` was or wasn't compared.
- **Covers:** spec §15 last item
- **Done when:** the docs read consistently with the code (no tests).
- [x] done

## Quality gates (final task)

### T16. Run the gates  · layer: all
- **Do (CI order):**
  1. `dart run build_runner build --delete-conflicting-outputs`, then `git status`: no unexpected diff. `app_router.gr.dart` has only `LogsRoute` added. `drift_schemas/**` is unchanged. `flutter gen-l10n`: no diff.
  2. `dart format --set-exit-if-changed lib test integration_test`.
  3. `flutter analyze`: 0 issues.
  4. `very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`. Then check `coverage/lcov.info`: settings `domain/` and `ClearWeatherCache` 100 %; settings `data/`, `weather_local_data_source.dart`, `weather_repository_impl.dart`, `app_settings_cubit.dart` and `settings_cubit.dart` ≥ 90 %; `app_info.dart` and `forced_test_crash.dart` 100 %.
  5. `flutter test test/goldens`: the existing goldens are unchanged; only the new `settings_tile_*` images are added.
  6. `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json` and `flutter build apk --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json` (both must build with `package_info_plus`).
  7. Manual device check (spec §15): switch units, theme and language, and see Home, Favourites and Day detail update with no HTTP lines in Logs. Restart: the choices are kept. With location off, change the home city, then pull to refresh on Home (Q8). Clear cache, then reopen a city: the skeleton shows, then it fetches. Force crash: Logs shows "Uncaught error … ForcedTestCrash" and "Crash report not sent (fatal)". The prod build has no Developer section. About shows "1.0.0 (1)". TalkBack/VoiceOver: "Units, Metric (°C), button" and "Developer, DEV, heading". Reduce motion on: the theme switches with no fade.
- No integration test in F8 (Phase 9).
- [x] done

## Spec coverage check
| Acceptance criterion | Task(s) |
|---|---|
| AC-1.1 units tile value | T6, T11, T14 |
| AC-1.2 units sheet rows + subtitles, selected | T6, T14 |
| AC-1.3 close after `motion-fast`, emit at once, re-render | T7, T14 (probe) |
| AC-1.4 no weather request or Bloc event (D2) | T7 (constructor), T14 (page probe + app_test) |
| AC-1.5 saved as `metric` / `imperial`, restored | T1, T2, T8 (injection round trip) |
| AC-1.6 same value / dismiss → nothing | T7, T14 |
| AC-2.1 theme tile value | T6, T14 |
| AC-2.2 theme sheet | T6, T14 |
| AC-2.3 emit, cross-fade (none under reduce motion), saved | T1, T2, T5, T7, T9, T14 |
| AC-2.4 system follows device | T9 |
| AC-3.1 language tile, resolved when null | T14 |
| AC-3.2 endonym sheet, subtitle when different | T6, T14 |
| AC-3.3 locale switch, no fetch, no `lang` (D3) | T7, T9, T14 (app_test) |
| AC-3.4 saved `en` / `hi`, stops following the device | T1, T2, T7, T14 |
| AC-4.1 home city tile: name / "Not set" / empty | T8, T14 |
| AC-4.2 pushes Search pick mode | T14 |
| AC-4.3 picked → `SetHomeCity`, tile updates | T8, T14 |
| AC-4.4 back without a pick → nothing | T14 |
| AC-4.5 save fails → snackbar, read-back value | T8, T14 |
| AC-4.6 refresh on tab activation | T8, T14 (app_test) |
| AC-5.1 Version "1.0.0 (1)" + Flavor, informational | T4, T6, T9, T11, T14 |
| AC-5.2 licence page with app name and version | T6, T14 |
| AC-6.1 Developer section + DEV chip (dev) | T12, T14 |
| AC-6.2 prod: section not built | T14 |
| AC-6.3 Logs page, Atmos colours, actions | T9, T10, T14 |
| AC-6.4 Clear cache confirm → clear → snackbar | T3, T8, T14 |
| AC-6.5 Force crash confirm → uncaught `ForcedTestCrash` → handlers | T5, T14 |
| AC-6.6 `LogsRoute` reachable only from the section | T10, T14 |
| AC-7.1 compact / centred 640 with rail | T14 |
| AC-7.2 no overflow at 2.0; value under the label from 1.6 | T11, T12, T14 |
| AC-7.3 tokens and ARB only; light, dark, Hindi; bottom padding | T6, T11, T12, T13, T14 |

## Notes for the coder
- **Constructor syntax.** This codebase uses the new Dart primary-constructor forms (`const new(this._x);`, `const factory(…) = _X;`, `factory fromPackageInfo(…)`). Match them in every new class.
- **D2 / D3.** `AppSettingsCubit` takes only the three settings use cases. Never give it a weather use case, and never dispatch a Bloc event on a units or language change. Formatting happens in `UnitFormatter` and ARB only. Never send `lang`.
- **D1 / D7.** Clear cache deletes `cached_weather` wholesale, and nothing else. Favourites and recents are untouched (tested in T3). Tiles already on screen keep their in-memory weather.
- **Flavor gate.** The Developer section is built only when `context.read<AppConfig>().flavor.isDev`. Never use `kDebugMode`. In prod, the widgets must not exist at all (no `Visibility` / `Offstage`).
- **getIt.** The only widget-side call is `BlocProvider(create: (_) => getIt<SettingsCubit>())`. `LogsPage` reads `context.read<AppLogger>()`. `AppInfo` and `AppConfig` come from `context.read`.
- **Routing.** `context.router.push` for Search and Logs. `showOptionSheet`, `showConfirmDialog` and `showLicensePage` are Flutter dialog APIs, not routes we push with `Navigator.push`. Never call `Navigator.push`.
- **Async gestures.** Read every cubit with `context.read` **before** the first `await` in a gesture handler. After awaiting a route, check `context.mounted`. Cubits check `isClosed` after every `await` before emitting.
- **One-shot notices.** `listenWhen: c.notice != null && c.notice != p.notice`, and `_emitNotice` clears a repeated identical notice first (F7 pattern). The snackbar goes through `showAppSnackBar` (it replaces, never queues).
- **Tokens:** surface = `colorScheme.surfaceContainerLowest`, surface-2 = `surfaceContainer`, bg = `surface`, border = `outlineVariant`, ink = `onSurface`, ink-muted = `onSurfaceVariant`, danger = `error`, `dev-ribbon` / `on-dev-ribbon` / `warning` / `success` = `context.colors.*`. No `Color(…)`, `EdgeInsets.all(16)`, raw durations or font sizes in widgets. The named consts (`wellSize`, `iconSize`, `chevronSize`, `dividerIndent`, `_badgeVerticalPadding`, `_logFontFamily`) each carry a DESIGN.md comment.
- **Large text.** Use `MediaQuery.textScalerOf(context).scale(1) >= SettingsTile.stackedTextScale` (the same idiom as `FavoriteCityTile`).
- **Tests and getIt.** `very_good test` runs every file in one isolate. Every test that registers in `getIt` must `await getIt.reset()` in `tearDown`. Restore `accessibilityFeaturesTestValue`, `platformBrightnessTestValue` and `localesTestValue` in `addTearDown`.
- **`showLicensePage` in tests:** never `pumpAndSettle` after opening it (the spinner never settles).
- **Not in F8:** Firebase / Crashlytics wiring, `CrashReporter.forceCrash()`, a "System default" language row, `SearchPurpose.changeHomeCity`, a `WatchHomeCity` stream or Home reacting live to a home city change, a `DevOnlyGuard`, `ConnectivityCubit` / offline banner (Phase 8), the integration test (Phase 9), any change to `SectionHeader`, `OptionSheet`, `ConfirmDialog` or Search. Don't edit native flavor config. Ask before editing CLAUDE.md (Open point 9).
- **Commits** (only when asked): one per task, for example `feat(settings): add the settings update use cases`, `feat(settings): save units, theme and language`, `feat(weather): add ClearWeatherCache`, `chore: add package_info_plus for the app version`, `feat(core): add ForcedTestCrash and AppDurations.resolveFor`, `feat(l10n): add the F8 settings strings`, `feat(settings): add AppSettingsCubit update methods`, `feat(settings): add SettingsCubit`, `feat(app): provide AppInfo and AppLogger, skip the theme fade under reduce motion`, `feat(dev_tools): add the Logs page at /dev/logs`, `feat(settings): add SettingsTile and SettingsSection`, `test(settings): add the SettingsTile golden`, `feat(settings): build the Settings tab (F8)`, `docs: record F8 decisions`.

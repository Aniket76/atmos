# Spec F8-settings: Settings (tab)

> Source: project-overview.md §1, §4 F8 (+ F1, F2, F3, F9 where they touch it), §5, §6 (flow 5), §7 (D1, D2, D3), §8, §9, §10, §11, §12, §13, §14, §15 (Phase 4) · tech-stack.md · DESIGN.md §3.1, §3.4, §3.5, §3.6, §3.9, §3.10, §4.3, §4.4, §5.1 (`OptionSheet`, `ConfirmDialog`, `SectionHeader`, `AppSnackBar`, `AdaptiveScaffold`), §5.5, §5.6, §6.3, §6.9, §6.10, §6.11, §7, §8.1–§8.4, §9 · CLAUDE.md "Identity & environment", "Architecture rules", "State management", "DI", "Routing", "Product decisions", "UI rules", "Accessibility & localization", "Testing", "Dependencies", "Don'ts" · Specs F1-splash.md, F2-onboarding.md, F6-search.md, F7-favorites.md (and their plans) · Canvas artboards `Settings`, `SettingsProd`, `SettingsHindi`, `SettingsTablet`, `UnitsSheet`, `ThemeSheet`, `LanguageSheet`, `ClearCacheDialog`, `ForceCrashDialog`, `Logs`, `ChangeHomeCity` (read as HTML from the "Weather App — UI" canvas; `ThemeSheetDark` not opened) · Status: draft · Written: 2026-12-04

## 1. Goal

The Settings tab lets the user change **units** (metric or imperial), **theme** (system, light or dark) and **language** (English or Hindi). Each change applies to the whole app at once, with no network call (D2, D3), and is saved for the next launch. It shows and changes the **home city**, the place Home uses when location is off. Search opens in pick mode and the picked city is saved. An **About** section shows the version, build number and flavor, and opens the open-source licences. In the **dev flavor only**, a **Developer** section opens the Talker log viewer (`/dev/logs`), forces a test crash and clears the weather cache. In the template, F8 demonstrates the §1 pattern **"App-wide state"** (`AppSettingsCubit` drives `MaterialApp`'s theme and locale and every unit formatter) and the flavor side of **"Flavors, environment config, crash reporting"** (sections gated on `AppConfig.flavor`, never `kDebugMode`).

## 2. Scope

**In:**
- **Settings domain:** `SettingsRepository` gains `setUnits`, `setThemeMode`, `setLanguage`. New use cases `UpdateUnits`, `UpdateThemeMode`, `UpdateLocale` (§9). `GetHomeCity` and `SetHomeCity` already exist and are reused.
- **Settings data:** `SettingsLocalDataSource` gains `writeUnits`, `writeThemeMode`, `writeLanguage` (enum `name` under the existing `PreferenceKey`s). `SettingsRepositoryImpl` is extended to match.
- **Weather domain and data, for "Clear cache":** new use case `ClearWeatherCache`, `WeatherRepository.clearCache()`, `WeatherLocalDataSource.clear()` (Open question 4).
- **`AppSettingsCubit`:** the update methods `unitsChanged`, `themeModeChanged`, `languageChanged`, which emit at once and then save.
- **`SettingsCubit`** (page-scoped, **new compared with §10**, Open question 1): holds the home city, handles a picked home city, and runs Clear cache.
- **App info:** version and build number through a new `AppInfo` value read at start-up (**needs a new package**, Open question 2).
- **Presentation:** `SettingsPage` replaces the placeholder at the existing `/settings` tab. New widgets `SettingsSection` and `SettingsTile`, plus a private DEV chip. The units, theme and language sheets use the existing `OptionSheet`. Clear cache and Force crash use the existing `ConfirmDialog`. Licences use `showLicensePage`.
- **Dev tools:** `LogsPage` (`features/dev_tools/presentation/pages/logs_page.dart`) at a new root route `/dev/logs`: Talker's `TalkerScreen` with Atmos colours (DESIGN.md §5.6, §6.10).
- **Force crash:** a forced, uncaught test error that the global handlers log and send to `CrashReporter` as fatal (Open question 3).
- New ARB keys (en + hi) in §10, the `SettingsTile` golden (DESIGN.md §9), and every test in §14. The placeholder `settings_page_test.dart` is rewritten.

**Out (deferred / not built):**
- Firebase and Crashlytics wiring (`firebase_core`, `firebase_crashlytics`, the `CrashlyticsCrashReporter` implementation). This is reserved since F1 (F1 Open question 2). Force crash goes through `LogOnlyCrashReporter` until then.
- `ConnectivityCubit`, the offline banner, Lottie and tablet polish beyond the centred 640 column: **Phase 8**.
- Integration test (§14's flow "switch units") and CI: **Phase 9**.
- A "follow device language" option in the language sheet. DESIGN.md lists English and Hindi only (Open question 6).
- Notifying Home live when the home city changes here (Open question 8).
- A crash-reporting opt-out, account, notifications, about links (privacy policy, rate app). None of these is asked for.
- Changes to Search (F6). Pick mode is reused unchanged (Open question 7).

## 3. Dependencies

Already built and assumed (verified in `lib/` and `test/` on 2026-12-04):
- **Phase 2:** tokens (`AppSpacing`, `AppRadius`, `AppDurations` incl. `fast`/`base`/`resolve`/`snackBar`, `AppBreakpoints.windowSizeOf` / `pagePadding` / `maxContentWidth`), `context.colors` (`devRibbon`, `onDevRibbon`, `inkFaint`), `context.text`, `cardTheme`, `listTileTheme`, `bottomSheetTheme`, `dialogTheme`, `snackBarTheme`, `appBarTheme`. Core widgets: `showOptionSheet<T>(context, title:, options:, selected:)` + `OptionSheetItem(value:, label:, subtitle:)`, `showConfirmDialog(context, title:, body:, confirmLabel:, isDestructive:)`, `SectionHeader(title:)`, `showAppSnackBar`, `FailureCopy.of(failure, l10n)`. `Result` / `Failure` / `guardResult` / `CacheException`, `AppLogger` (wraps the one `Talker`), `CrashReporter` + `LogOnlyCrashReporter`, `installGlobalErrorHandlers`, `Flavor.isDev`, `AppConfig.flavor`. `registerFontLicenses()` (the bundled font OFLs are already in `LicenseRegistry`). Test helpers `pumpApp` (provides `AppConfig` through `testConfig(flavor)`), `GoldenFrame` / `GoldenDevice`, `failing_preferences.dart`.
- **Phase 3:** `PreferencesStore` (`getString`, `setString` → `CacheException` on a failed disk write, value still readable for the session), `PreferenceKey.units` / `themeMode` / `locale` / `homeCity`. `AppDatabase` with `cached_weather` (v2 schema; F8 changes no table).
- **F1 / Phase 4:** `AppSettings` (`units`, `themeMode`, `AppLanguage? language`; null follows the device), `AppThemeMode`, `AppLanguage`, `Units` (core), `GetSettings`, `SettingsLocalDataSource.read()` (per-field fallback), `SettingsRepositoryImpl`, `AppSettingsCubit(@factoryParam AppSettings)` with no methods, provided in `App` above `MaterialApp.router`, which maps `themeMode` and `language` (`_themeModeFor`, `_localeFor`) and sets `themeAnimationDuration: AppDurations.base`. `MainShellPage` (`AutoTabsRouter`: Home, Favourites, Settings) and `AdaptiveScaffold`. Route `settings` under `/`. `SettingsPage` is a placeholder `Scaffold`. `App` provides `AppConfig` through `RepositoryProvider<AppConfig>.value`.
- **F2 / F3:** `GetHomeCity`, `SetHomeCity`, `HomeCityDto` / `home_city_mapper.dart` (JSON under `homeCity`). Home resolves its place through `ResolveWeatherLocation` (GPS, then home city) on `WeatherRequested` and on `WeatherRefreshed`.
- **F6:** `SearchRoute(purpose: SearchPurpose.pickHomeCity)` pops with the picked `City` (`context.router.maybePop<City>(city)`), titled "Choose your city" with the helper "This city will be used when location is off". The caller saves the city.
- **Weather:** `WeatherLocalDataSource` (`read`, `write`, `_guard` → `CacheException`), `WeatherRepository` (`getCached`, `fetch`), `WeatherRepositoryImpl`.
- **Existing ARB keys:** `tabSettings`, `units`, `theme`, `language`, `homeCity`, `cancel`, `clear`, `devRibbon` ("DEV"), `errorGenericTitle` (through `FailureCopy`).

Missing from the codebase, and needed by F8:
- Everything under **In** in §2.
- `features/dev_tools/presentation/` holds only `.gitkeep`. There is no `LogsRoute` in `app_router.dart`.
- No package exposes the app version or build number. `package_info_plus` is not in tech-stack.md (Open question 2).
- Widgets can't reach the `Talker` for `LogsPage` without a `getIt` call (Open question 9).
- The artboard PNGs (`.claude/docs/design/screens/*.png`) are not in the repo. This spec was checked against the canvas HTML listed in the header. Differences from DESIGN.md are in §16.

## 4. User stories and acceptance criteria

**US-1: Change units (D2).**
- AC-1.1 Given the Settings tab, then the Units tile shows the current value, "Metric (°C)" or "Imperial (°F)".
- AC-1.2 Tapping Units opens `OptionSheet` titled "Units" with two rows: "Metric" with subtitle "°C · km/h · hPa · km", and "Imperial" with subtitle "°F · mph · inHg · mi". The current value is selected (artboard `UnitsSheet`).
- AC-1.3 Picking the other value closes the sheet after `motion-fast`. `AppSettingsCubit.unitsChanged(units)` emits the new `AppSettings` at once, and every formatted temperature, wind speed, pressure and visibility in the app re-renders on the next frame.
- AC-1.4 No weather request is made. `FetchWeather` and `GetCachedWeather` are not called, and no Bloc receives an event, because of a units change (D2).
- AC-1.5 The value is saved under `PreferenceKey.units` as `metric` / `imperial`. After a restart, `GetSettings` returns it and the first frame uses it (F1).
- AC-1.6 Picking the value already selected, or dismissing the sheet, writes nothing and emits nothing.

**US-2: Change theme.**
- AC-2.1 The Theme tile shows "System", "Light" or "Dark".
- AC-2.2 The sheet "Theme" has "System default" (subtitle "Follows your device setting"), "Light" and "Dark" (artboard `ThemeSheet`).
- AC-2.3 Picking a value emits at once through `themeModeChanged`. `MaterialApp` cross-fades to the new theme over `AppDurations.base` (`motion-base`), or with no animation when `disableAnimations` is on (Open question 11). It is saved under `PreferenceKey.themeMode` (`system` / `light` / `dark`).
- AC-2.4 "System default" follows the device's brightness, including a device change while the app is open.

**US-3: Change language (D3).**
- AC-3.1 The Language tile shows the language the app is showing now, as its own name: "English" or "हिन्दी". When no language is saved (`language == null`), it shows the language resolved from the device (`Localizations.localeOf(context)`).
- AC-3.2 The sheet "Language" has "English" and "हिन्दी". Each row is labelled with the language's own name. A subtitle gives the name in the current UI language when it differs: in English, "हिन्दी" has the subtitle "Hindi"; in Hindi, "English" has the subtitle "अंग्रेज़ी" (artboard `LanguageSheet`). The resolved language is selected.
- AC-3.3 Picking a language emits at once through `languageChanged`. `MaterialApp.locale` changes, and every string, date format and condition label in the app re-renders. No weather request is made, and OpenWeather's `lang` is never sent (D3).
- AC-3.4 It is saved under `PreferenceKey.locale` as `en` / `hi`. Once picked, the app no longer follows the device language (Open question 6).

**US-4: See and change the home city.**
- AC-4.1 The Home city tile (section "Location") shows the saved home city's `name` ("Pune"), or "Not set" when none is saved or it can't be read. It shows nothing (not "Not set") while the first read is running.
- AC-4.2 Tapping it pushes `SearchRoute(purpose: SearchPurpose.pickHomeCity)` and awaits a `City?` (artboard `ChangeHomeCity`; copy per Open question 7).
- AC-4.3 Given a city is picked, then `SettingsCubit.homeCityPicked(city)` runs `SetHomeCity(city)`, and the tile shows the new name.
- AC-4.4 Given Search is closed without a pick (back), then nothing is written and the tile is unchanged.
- AC-4.5 Given `SetHomeCity` returns `Err(CacheFailure)`, then a snackbar shows "Something went wrong" (`FailureCopy` title). The tile shows what `GetHomeCity` reads back afterwards, which is the picked city for the rest of this session (Phase 3's in-memory rule).
- AC-4.6 Given the home city was changed elsewhere (Home's "Search a city", onboarding), then the tile shows the current value the next time the Settings tab becomes active (Open question 8).

**US-5: About.**
- AC-5.1 The About section shows "Version" with "1.0.0 (1)" (`versionName (buildNumber)`, from the installed app, Open question 2) and "Flavor" with `dev` or `prod` (`AppConfig.flavor.name`). Both rows are informational, with no chevron and no tap action.
- AC-5.2 "Open-source licences" (chevron) opens Flutter's licence page with `showLicensePage(context: context, applicationName: l10n.appName, applicationVersion: <version text>)`. The bundled font licences (already registered at start-up) are listed with the package licences.

**US-6: Developer section (dev flavor only).**
- AC-6.1 Given `AppConfig.flavor == Flavor.dev`, then a fourth section "Developer" shows, with a `DEV` chip in its header (`dev-ribbon` fill, `on-dev-ribbon` text, `overline` style, `radius-full`). Its rows are "Logs" (chevron), "Force crash" (`danger` icon and label, no chevron) and "Clear cache" (no chevron) (artboard `Settings`).
- AC-6.2 Given `Flavor.prod`, the section is not built at all: no header, no rows, no semantics nodes (artboard `SettingsProd`). The gate is `AppConfig.flavor`, never `kDebugMode`.
- AC-6.3 "Logs" pushes `LogsRoute()` (`/dev/logs`): the Talker history with Atmos colours, app bar "Logs", and the share and clear actions TalkerScreen provides (artboard `Logs`).
- AC-6.4 "Clear cache" opens `ConfirmDialog` "Clear cached weather?" / "Saved forecasts are removed. Favourites, recent searches and settings stay." / Cancel · Clear (destructive) (artboard `ClearCacheDialog`). On Clear, `ClearWeatherCache` deletes every `cached_weather` row. On `Success`, a snackbar shows "Cache cleared". On `Err`, it shows the `FailureCopy` title. Cancel does nothing.
- AC-6.5 "Force crash" opens `ConfirmDialog` "Force a test crash?" / body (Open question 3) / Cancel · "Crash now" (destructive) (artboard `ForceCrashDialog`). On "Crash now", an uncaught `ForcedTestCrash` error is thrown outside any `try`. The global handlers log it through `AppLogger` (visible in Logs) and call `CrashReporter.recordError(…, fatal: true)`. Cancel does nothing.
- AC-6.6 `LogsRoute` is only reachable from this section. There are no deep links in v1 (Open question 10).

**US-7: Layout, text scale and themes.**
- AC-7.1 Compact (< 600): large title "Settings" (`headline`), then the sections full width, page padding 16 (artboard `Settings`). Medium and expanded (≥ 600): the navigation rail (existing `AdaptiveScaffold`), and the title and sections in one column, max 640, centred, with padding from `pagePadding` (artboard `SettingsTablet`).
- AC-7.2 Nothing overflows at text scale 2.0 on 390 × 844 or 320 × 568. Tiles grow taller. From text scale 1.6 the trailing value moves under the label (Open question 12).
- AC-7.3 Light, dark and Hindi (artboard `SettingsHindi`) use tokens and ARB strings only. The page scrolls. The bottom padding keeps the last tile clear of the floating snackbar and the navigation bar.

## 5. Screens and states

### Settings `/settings` (tab)
Artboards: `Settings` (dev), `SettingsProd`, `SettingsHindi`, `SettingsTablet`, `UnitsSheet`, `ThemeSheet`, `ThemeSheetDark` (not opened), `LanguageSheet`, `ClearCacheDialog`, `ForceCrashDialog`, `ChangeHomeCity` (DESIGN.md §6.11).

`SettingsPage({Key? key})` (`@RoutePage()`, `StatelessWidget`, constructor unchanged so `SettingsRoute` stays the same):
- `BlocProvider(create: (_) => getIt<SettingsCubit>()..start(), child: const _SettingsView())`. No other `getIt` call. `AutoTabsRouter` keeps the tab alive, so the cubit lives as long as the shell.
- `_SettingsView`: a `Scaffold` (no app bar, as the canvas shows: the large title scrolls with the content). A `BlocListener<SettingsCubit, SettingsState>` shows the one-shot `notice` (§8). It reads `AppSettingsCubit` (`context.select` per value), `AppConfig` and `AppInfo` (`context.read`).
- Tab activation (AC-4.6): the view calls `SettingsCubit.homeCityReloaded()` when the Settings tab becomes active again, through auto_route's tab awareness (`AutoRouteAwareStateMixin.didChangeTabRoute`, or a `TabsRouter` listener; the plan picks).
- Private widget classes (`_Title`, `_PreferencesSection`, `_LocationSection`, `_AboutSection`, `_DeveloperSection`, `_DevChip`), not helper methods that return widgets.

**Content (top to bottom):**

| Section (`SectionHeader`) | Tiles (icon, label → value, action) |
|---|---|
| Preferences | `thermostat_rounded` Units → "Metric (°C)" › units sheet · `contrast_rounded` Theme → "System" › theme sheet · `translate_rounded` Language → "English" › language sheet |
| Location | `location_on_rounded` Home city → "Pune" / "Not set" › Search (pick mode) |
| About | `info_outline_rounded` Version → "1.0.0 (1)" (no action) · `sell_outlined` Flavor → "dev" (no action) · `description_outlined` Open-source licences › licence page |
| Developer + `DEV` chip (dev only) | `bug_report_outlined` Logs › `/dev/logs` · `bolt_rounded` Force crash (`danger`) → confirm · `cleaning_services_outlined` Clear cache → confirm |

Icons are Material Symbols Rounded / outlined equivalents of the canvas glyphs (the plan may swap one for a closer match). › = chevron (`chevron_right_rounded`, 20, `ink-muted`).

**States:**

| State | UI |
|---|---|
| Content (dev) | Four sections (`Settings`) |
| Content (prod) | Three sections, no Developer (`SettingsProd`) |
| Home city loading (first read) | Home city tile with no trailing value. No skeleton: the read is a synchronous preferences read, so this lasts one frame. |
| Home city not set | Trailing "Not set" |
| Home city save failed | Snackbar `FailureCopy` title. The tile shows the value read back. |
| Clear cache done / failed | Snackbar "Cache cleared" / `FailureCopy` title |
| Loading, stale, offline, empty, error (page) | Not applicable: every value is local and always available (settings fall back to defaults per field, F1). DESIGN.md §6.9 lists none. |

**Layout per breakpoint** (`LayoutBuilder` + `AppBreakpoints.windowSizeOf(width)`, never `Platform`):

| Class | Column | Padding | Navigation |
|---|---|---|---|
| Compact < 600 | full width | 16 | bottom `NavigationBar` (shell) |
| Medium 600–839 | max 640, centred | 24 | rail (shell) |
| Expanded ≥ 840 | max 640, centred | 32 | rail (shell) |

Title block: padding `AppSpacing.s2` top and `AppSpacing.s4` bottom (canvas 8 / 16), `headlineSmall`, `Semantics(header: true)`, text `l10n.tabSettings`. Sections are `AppSpacing.s6` apart (DESIGN.md §3.5; the canvas uses 20, Open question 13).

### `SettingsSection` (`settings/presentation/widgets/settings_section.dart`)
- `const` constructor: `String title`, `List<Widget> children`, optional `Widget? trailing` (the DEV chip).
- `SectionHeader(title:)` (its existing padding 0 / 4 / 8). Then a `Card` (`cardTheme`: `surface`, `radius-lg`, 1 dp `border`, elevation 0, `clipBehavior: antiAlias`) holding the tiles, with `Divider`s between them inset 56 from the start (DESIGN.md §5.5; the canvas draws them full width, Open question 13).
- `SectionHeader` has no trailing slot except a text button. The DEV chip sits next to it through `trailing`, in a `Row` (or `SectionHeader` gains an optional `trailing` widget; the plan picks and keeps `SectionHeader`'s existing API and tests green).

### `SettingsTile` (`settings/presentation/widgets/settings_tile.dart`)
- `const` constructor: `IconData icon`, `String label`, `String? value`, `VoidCallback? onTap` (null = informational, no ink and no chevron), `bool showChevron = true` (only read when `onTap` is set; false for Force crash and Clear cache), `bool isDestructive = false`.
- `ListTile` (min height 56 from `listTileTheme`, `contentPadding` horizontal `AppSpacing.s4`, `horizontalTitleGap` `AppSpacing.s4`): leading 36 × 36 `surface-2` circle with a 20 icon (`ink`, or `danger` when destructive). Title `label` in `titleMedium` (`danger` when destructive). Trailing `value` in `bodyMedium` `ink-muted` (max 1 line, ellipsis), then the chevron.
- Text scale ≥ 1.6: the value moves under the label as the `subtitle` and wraps; the chevron stays trailing (AC-7.2).
- Semantics: one node. Label "Units, Metric (°C)" (label + value). `button: true` only when `onTap` is set. The icon and chevron are excluded.
- Constants for the 36 well and 20 icon (`static const double wellSize = 36`, `iconSize = 20`) with a DESIGN.md §5.5 comment.

### `_DevChip` (private, in the page)
- `Container` with `context.colors.devRibbon` fill, `AppRadius` full, padding `AppSpacing.s2` horizontal and 1 vertical (canvas), `labelSmall` (`overline`) text `l10n.devRibbon` in `context.colors.onDevRibbon`. Semantics: read as part of the header ("Developer, DEV").

### Sheets (`OptionSheet`, existing)
- Units: `showOptionSheet<Units>(title: l10n.units, options: [OptionSheetItem(value: Units.metric, label: l10n.unitsMetric, subtitle: l10n.unitsMetricDetail), …imperial], selected: settings.units)`.
- Theme: `showOptionSheet<AppThemeMode>(title: l10n.theme, options: [system (label `themeSystemDefault`, subtitle `themeSystemDetail`), light (`themeLight`), dark (`themeDark`)], selected: settings.themeMode)`.
- Language: `showOptionSheet<AppLanguage>(title: l10n.language, options: [en (label `languageNameEnglish`, subtitle `languageEnglish` if different), hi (label `languageNameHindi`, subtitle `languageHindi` if different)], selected: settings.language ?? <resolved>)`.
- A returned value that differs from the current one calls the cubit. Null or the same value does nothing.

### Dialogs (`ConfirmDialog`, existing)
- Clear cache: `showConfirmDialog(title: l10n.clearCacheTitle, body: l10n.clearCacheBody, confirmLabel: l10n.clear)`.
- Force crash: `showConfirmDialog(title: l10n.forceCrashTitle, body: l10n.forceCrashBody, confirmLabel: l10n.forceCrashConfirm)`.

### Logs `/dev/logs` (dev only)
`LogsPage({Key? key})` (`@RoutePage()`, `features/dev_tools/presentation/pages/logs_page.dart`):
- `TalkerScreen(talker: <the app's Talker>, appBarTitle: l10n.logs, theme: TalkerScreenTheme(backgroundColor: colorScheme.surface /* bg */, cardColor: colorScheme.surfaceContainerLowest /* surface */, textColor: colorScheme.onSurface, logColors: …))`. Log colours by level: error → `danger`, warning → `warning`, info → `ink`, debug/verbose → `ink-muted`, HTTP → `primary`, Bloc → `success` (from tokens, never hex). Log text uses `fontFamily: 'monospace'` (platform default; JetBrains Mono is not bundled, DESIGN.md §5.6).
- The app bar, share and clear actions, and filters are TalkerScreen's own. Its internal strings are English only (dev tool, Open question 10).
- How the page gets the `Talker`: Open question 9.

## 6. Domain

All pure Dart.

**Entities:** existing `AppSettings`, `AppThemeMode`, `AppLanguage`, `Units` (core), `City` (location). No new entity. `AppInfo` is a core config value, not a domain entity (§7).

**Repository contract (changed; F1 said Phase 4 adds the update methods)** `settings/domain/repositories/settings_repository.dart` keeps `getSettings`, `setHomeCity`, `getHomeCity` and adds:
```dart
/// Saves [units] (D2: presentation converts; nothing is refetched).
Future<Result<void>> setUnits(Units units);

/// Saves [mode].
Future<Result<void>> setThemeMode(AppThemeMode mode);

/// Saves [language]. Once saved, the app stops following the device language.
Future<Result<void>> setLanguage(AppLanguage language);
```
The "Phase 4 adds the rest of the update methods" doc line is removed.

**Weather repository contract (changed)** `weather/domain/repositories/weather_repository.dart` adds:
```dart
/// Deletes every cached snapshot. Favourites, recent searches and settings
/// are not touched.
Future<Result<void>> clearCache();
```

**Use cases** (one class per action, `@injectable`, one public `call()`, exhaustive `switch`es, no `try/catch`):

| Use case | Feature | Signature | Rules |
|---|---|---|---|
| `UpdateUnits` (new, §9) | settings | `Future<Result<void>> call(Units units)` | `repository.setUnits(units)` |
| `UpdateThemeMode` (new, §9) | settings | `Future<Result<void>> call(AppThemeMode mode)` | `repository.setThemeMode(mode)` |
| `UpdateLocale` (new, §9) | settings | `Future<Result<void>> call(AppLanguage language)` | `repository.setLanguage(language)` |
| `GetHomeCity`, `SetHomeCity`, `GetSettings` | settings | unchanged | — |
| `ClearWeatherCache` (**new vs §9**, Open question 4) | weather | `Future<Result<void>> call()` | `repository.clearCache()` |

- `SettingsCubit` (settings presentation) uses weather's **domain** `ClearWeatherCache`. That is presentation → another feature's domain, which the dependency rule allows.
- Failures: `CacheFailure` (and `UnknownFailure` through `guardResult`). No new `Failure` type.
- Pure logic to test: each use case forwards its argument and its `Result`.

## 7. Data

**Endpoints:** none. F8 makes no network call (D2, D3).

**SharedPreferences** (existing keys, `PreferenceKey`; never rename a value):

| Key | Written by | Value |
|---|---|---|
| `units` | `writeUnits(Units)` | `Units.name`: `metric` / `imperial` |
| `themeMode` | `writeThemeMode(AppThemeMode)` | `system` / `light` / `dark` |
| `locale` | `writeLanguage(AppLanguage)` | `en` / `hi` |
| `homeCity` | `writeHomeCity(City)` (exists) | `HomeCityDto` JSON |

- `SettingsLocalDataSource`: three new `Future<void>` methods, each `_store.setString(key, value.name)`. A failed disk write throws `CacheException` (`PreferencesStore`), and the value stays readable this session. `read()` already parses these names, so a round trip needs no new parsing. No DTO and no mapper: the values are enum names (F1 rule).
- `SettingsRepositoryImpl`: `setUnits` / `setThemeMode` / `setLanguage` → `guardResult(() => _local.writeX(value))`, so `CacheException` → `Err(CacheFailure)`. The repository logs nothing new (the data source's store already reports the key).

**Drift:** no schema change. `WeatherLocalDataSource.clear()` → `_guard('clear', () => _db.delete(_db.cachedWeather).go())`, so a failure throws `CacheException`. `WeatherRepositoryImpl.clearCache()` → `guardResult(() => _local.clear())`. `favorites` and `recent_searches` are untouched (canvas copy).

**Cache rules:** after Clear cache, the next Home, City weather or Favourites **load** finds no cache, shows its loading state and fetches (D1). Bundles already on screen stay until the next load. D7 is unchanged.

**App info (Open question 2):**
- `core/config/app_info.dart`: `final class AppInfo { const AppInfo({required String version, required String buildNumber}); }` (or freezed), plus `factory fromPackageInfo(PackageInfo)`. It holds no secrets and is safe to log.
- Read once before `runApp` (`await PackageInfo.fromPlatform()` in `bootstrap.dart`, or an `@preResolve` registration in `RegisterModule`). It reaches the page like `AppConfig`: `App` gets an `appInfo` argument and provides it with `RepositoryProvider<AppInfo>.value`. `pumpApp` gains a test `AppInfo` (`1.0.0` / `1`).
- `pubspec.yaml` `version: 1.0.0+1` → "1.0.0 (1)". The canvas's "(12)" is sample data.

## 8. State management

### `AppSettingsCubit` (app-wide, §10, existing; F8 adds the methods)
Constructor: `AppSettingsCubit(@factoryParam AppSettings initialState, UpdateUnits, UpdateThemeMode, UpdateLocale)`. The `factoryParam` registration in `injection.config.dart` regenerates. Still `@injectable`, still created once in `App`.

State: the `AppSettings` entity (F1 Open question 5 default; no wrapper needed).

Methods (each `Future<void>`):
- `unitsChanged(Units units)`: same as `state.units` → return. Else `emit(state.copyWith(units: units))`, then `await UpdateUnits(units)`. `Success` → nothing. `Err` → keep the new state: the value is live for this session (Phase 3), and the data layer already reported the write (Open question 5).
- `themeModeChanged(AppThemeMode mode)`: the same pattern with `UpdateThemeMode`.
- `languageChanged(AppLanguage language)`: the same with `UpdateLocale`. `state.language == language` → return. A null saved language counts as different, so picking the device's language saves it explicitly.
- Two quick changes in a row: each emits in order and each saves. The last write wins in `PreferencesStore`.
- Depends on the three use cases only. No weather use case, no repository, no `getIt` (AC-1.4).

| Call | Situation | Emits | Use case |
|---|---|---|---|
| `unitsChanged(imperial)` | was metric | `[settings(imperial)]` | `UpdateUnits(imperial)` once |
| | already imperial | `[]` | not called |
| | `Err(CacheFailure)` | `[settings(imperial)]` (kept) | called |
| `themeModeChanged(dark)` | was system | `[settings(dark)]` | `UpdateThemeMode(dark)` |
| `languageChanged(hi)` | was null | `[settings(language: hi)]` | `UpdateLocale(hi)` |
| | already hi | `[]` | not called |
| created | — | `[]` (F1 AC-3.6, unchanged) | — |

### `SettingsCubit` (page-scoped, **new vs §10**, Open question 1)
`settings/presentation/cubit/settings_cubit.dart`, `@injectable`. Constructor: `GetHomeCity`, `SetHomeCity`, `ClearWeatherCache`. No repository, data source or `getIt`.

State (`settings_state.dart`, freezed):
```dart
const factory SettingsState({
  City? homeCity,
  @Default(false) bool isHomeCityLoaded,  // false until the first read
  @Default(false) bool isClearingCache,   // a second Clear is ignored
  SettingsNotice? notice,                 // one-shot, cleared on the next emission
}) = _SettingsState;
```
`SettingsNotice` (freezed sealed): `cacheCleared()` · `failed(Failure failure)`.

Methods (exhaustive `switch` on `Result`):
- `start()` and `homeCityReloaded()`: `GetHomeCity()` → `Success(city)` → `emit(homeCity: city, isHomeCityLoaded: true, notice: null)`. `Err` → `emit(homeCity: null, isHomeCityLoaded: true)` and no notice (the data source already treats a damaged value as none). `homeCityReloaded` emits only when the value changed (freezed equality; a same state isn't emitted).
- `homeCityPicked(City city)`: `SetHomeCity(city)` → `Success` → `emit(homeCity: city)`. `Err(f)` → re-read with `GetHomeCity`, then `emit(homeCity: <read>, notice: failed(f))`.
- `clearCacheRequested()`: ignored while `isClearingCache`. Emit `isClearingCache: true`, then `ClearWeatherCache()` → `Success` → `emit(isClearingCache: false, notice: cacheCleared())`. `Err(f)` → `emit(isClearingCache: false, notice: failed(f))`.

| Call | Situation | Emits |
|---|---|---|
| `start` | home city saved | `[state(Pune, loaded)]` |
| | none | `[state(null, loaded)]` |
| | `Err` | `[state(null, loaded)]` |
| `homeCityReloaded` | unchanged | `[]` |
| | changed elsewhere | `[state(Mumbai)]` |
| `homeCityPicked(Mumbai)` | ok | `[state(Mumbai)]` |
| | `Err(CacheFailure)` | `[state(<read back>, notice: failed)]` |
| `clearCacheRequested` | ok | `[clearing, state(notice: cacheCleared)]` |
| | `Err` | `[clearing, state(notice: failed)]` |
| | while clearing | second call ignored; `ClearWeatherCache` called once |

**Page listener** (`listenWhen`: a new non-null `notice`): `cacheCleared()` → `showAppSnackBar(context, l10n.cacheCleared)`. `failed(f)` → `FailureCopy.of(f, l10n).title`.

**Force crash** is not state: after the dialog confirms, the page calls a core helper (for example `throwForcedTestCrash()` in `core/monitoring/forced_test_crash.dart`), which throws a `ForcedTestCrash` error (`Error` subtype, message "Forced test crash from Settings (dev)") outside the gesture's call stack (`Timer.run` / `scheduleMicrotask`), so it reaches `PlatformDispatcher.onError` as uncaught. The plan picks the exact mechanism. No `try/catch` anywhere.

No other Bloc is added. `WeatherBloc`, `FavoritesCubit` and `SearchBloc` are unchanged.

## 9. Navigation

- **Settings tab:** the existing `AutoRoute(page: SettingsRoute.page, path: 'settings')` under `/`. `SettingsRoute` doesn't change.
- **New root route:** `AutoRoute(page: LogsRoute.page, path: '/dev/logs')` in `app_router.dart`, next to Search, City weather and Day detail, so it covers the shell. There are no arguments and no guard (Open question 10). Regenerate `app_router.gr.dart`.
- **Exits from Settings:**
  - Units / Theme / Language → modal `OptionSheet` (no route).
  - Home city → `final city = await context.router.push<City>(SearchRoute(purpose: SearchPurpose.pickHomeCity));` then, if mounted and not null, `cubit.homeCityPicked(city)`.
  - Open-source licences → `showLicensePage(...)`. This is Flutter's API, which pushes on the root `Navigator` itself. It is not a direct `Navigator.push` from our code.
  - Logs → `context.router.push(const LogsRoute())`.
  - Clear cache / Force crash → `ConfirmDialog` (no route).
- Back from Search or Logs returns to the Settings tab with its scroll position.
- `context.router` only, never `Navigator.push`. `app_router_test.dart` gains `/dev/logs`.

## 10. Copy and localization

Existing keys used: `tabSettings` (page title), `units`, `theme`, `language`, `homeCity`, `cancel`, `clear`, `devRibbon`, `errorGenericTitle` (through `FailureCopy`). `chooseYourCity` and `chooseCityHelper` are used by Search in pick mode (unchanged).

New keys (all **new**; Hindi drafts from the `SettingsHindi` artboard where it has them, all **need native review**):

| Key | EN | HI |
|---|---|---|
| `settingsPreferences` | Preferences | प्राथमिकताएँ |
| `settingsLocation` | Location | लोकेशन |
| `settingsAbout` | About | जानकारी |
| `settingsDeveloper` | Developer | डेवलपर |
| `unitsMetric` | Metric | मीट्रिक |
| `unitsImperial` | Imperial | इंपीरियल |
| `unitsMetricValue` | Metric (°C) | मीट्रिक (°C) |
| `unitsImperialValue` | Imperial (°F) | इंपीरियल (°F) |
| `unitsMetricDetail` | °C · km/h · hPa · km | °C · km/h · hPa · km |
| `unitsImperialDetail` | °F · mph · inHg · mi | °F · mph · inHg · mi |
| `themeSystem` | System | सिस्टम |
| `themeSystemDefault` | System default | सिस्टम डिफ़ॉल्ट |
| `themeSystemDetail` | Follows your device setting | आपके डिवाइस की सेटिंग के अनुसार |
| `themeLight` | Light | लाइट |
| `themeDark` | Dark | डार्क |
| `languageNameEnglish` | English | English |
| `languageNameHindi` | हिन्दी | हिन्दी |
| `languageEnglish` | English | अंग्रेज़ी |
| `languageHindi` | Hindi | हिन्दी |
| `homeCityNotSet` | Not set | सेट नहीं है |
| `version` | Version | वर्ज़न |
| `versionValue` | {version} ({build}) | {version} ({build}) |
| `flavor` | Flavor | फ्लेवर |
| `openSourceLicences` | Open-source licences | ओपन-सोर्स लाइसेंस |
| `appName` | Weather | Weather |
| `logs` | Logs | लॉग |
| `forceCrash` | Force crash | फ़ोर्स क्रैश |
| `forceCrashTitle` | Force a test crash? | टेस्ट क्रैश करें? |
| `forceCrashBody` | This throws a test error and reports it as a crash. | यह एक टेस्ट एरर देगा और उसे क्रैश के रूप में रिपोर्ट करेगा। |
| `forceCrashConfirm` | Crash now | अभी क्रैश करें |
| `clearCache` | Clear cache | कैश साफ़ करें |
| `clearCacheTitle` | Clear cached weather? | सहेजा गया मौसम हटाएँ? |
| `clearCacheBody` | Saved forecasts are removed. Favourites, recent searches and settings stay. | सहेजे गए पूर्वानुमान हटा दिए जाएँगे। पसंदीदा, हाल की खोजें और सेटिंग्स बनी रहेंगी। |
| `cacheCleared` | Cache cleared | कैश साफ़ हो गया |

- Placeholders: `version`, `build` `String`. Each key gets an `@key` description in `app_en.arb`. The endonym keys (`languageNameEnglish`, `languageNameHindi`) say "the language's own name; same in every locale". `appName` says "the app's display name, as on the home screen; not translated". `arb_test.dart` must pass. Run `flutter gen-l10n` and commit the generated files.
- The flavor value (`dev` / `prod`) is `Flavor.name`, an identifier and not copy, as the `SettingsHindi` artboard shows. The version numbers come from the platform.
- `forceCrashBody` is new copy. The canvas says "The app will close and send a crash report to Crashlytics (dev project)", which isn't true before Firebase exists (Open question 3).
- Sentence case, no exclamation marks. "Licences" uses UK spelling, as in the app's "Favourites". "Flavor" keeps the build-system term.

## 11. Accessibility

- **Tiles:** one node each. Label = label + ", " + value ("Units, Metric (°C)"; "Home city, Pune"; "Version, 1.0.0 (1)"). `button: true` for tappable tiles only. The leading icon and chevron are excluded. Force crash reads "Force crash, button". Colour isn't the only signal: the label says what the tile does, and the dialog confirms it.
- **Headers:** the page title and each `SectionHeader` are `header: true`. `SectionHeader` already reads the sentence-case title. The Developer header with its chip reads "Developer, DEV".
- **Sheets and dialogs:** `OptionSheet` and `ConfirmDialog` semantics are covered by Phase 2 (radio rows with `checked`, header title, actions as buttons).
- **Contrast:** `ink` / `ink-muted` on `surface` ≥ 4.5:1. `danger` on `surface` ≥ 4.5:1. `on-dev-ribbon` on `dev-ribbon` (white on `#B3261E`) ≥ 4.5:1 (§3.1).
- **Tap targets:** tiles ≥ 56 high and full width. Sheet rows 56. Dialog actions ≥ 48.
- **Text scale:** at 1.3, tiles grow. At 1.6, the value moves under the label. At 2.0, labels and values wrap and the title wraps. Nothing overflows at 390 × 844 or 320 × 568. The sheets scroll (`isScrollControlled`, existing).
- **Reduce motion:** the sheet's close delay uses `AppDurations.resolve` (existing). The theme cross-fade is skipped under `disableAnimations` (Open question 11). No other animation.
- **Focus order:** title → Preferences tiles → Location → About → Developer.
- **Logs:** TalkerScreen's own semantics. Dev only, not audited (Open question 10).

## 12. Decisions that apply

- **D1:** Clear cache removes the cached snapshots. The next load starts with a skeleton and then fetches. Bundles already on screen stay until their next load.
- **D2:** units are a presentation setting. `AppSettingsCubit.unitsChanged` never touches a weather use case. Requests stay `units=metric`, and `UnitFormatter` converts.
- **D3:** language changes `MaterialApp.locale` only. Condition labels come from ARB. OpenWeather's `lang` is never sent, and nothing is refetched.
- **D4–D7:** not touched. D7's cache keys are deleted wholesale by Clear cache.
- **"Flavor-only behaviour is gated on `AppConfig.flavor`, never on `kDebugMode`":** the Developer section and the logs entry.
- **"Never hard-code or log the API key":** About shows the version and flavor only. `AppConfig.toString` already omits the key.
- **"Crashes go through `CrashReporter`, never Crashlytics directly":** Force crash goes through the global handlers to `CrashReporter`.
- **"Blocs depend on use cases (and `Clock`) only"; "Don't add Blocs not in §10 without asking":** `AppSettingsCubit` (in §10) gains use cases. **`SettingsCubit` is not in §10** (Open question 1).
- **"Don't add packages outside tech-stack.md; ask first":** `package_info_plus` (Open question 2).
- **"Don't change public contracts mid-phase without flagging":** `SettingsRepository` gains three methods (planned by F1). `WeatherRepository` gains `clearCache` (new). `AppSettingsCubit`'s constructor gains use cases. `App` gains `appInfo` (and the logger provider, Open question 9). New route `LogsRoute`. `SettingsRoute` is unchanged.
- **"Widgets get Blocs via `BlocProvider(create: (_) => getIt<…>())`; no other `getIt` in widgets":** `SettingsPage` creates `SettingsCubit` this way. `LogsPage` must not call `getIt` (Open question 9).
- **"Use `context.router` only":** sheets, dialogs and `showLicensePage` are Flutter APIs, not routes we push with `Navigator.push`.
- **"No raw values in widgets", "prefer component themes", "private widget classes", "layout branches on width".**
- **"All strings in ARB, both languages in the same change"; "sentence case".**

## 13. Edge cases and errors

**Failure → UI (DESIGN.md §8.3 through `FailureCopy`):**

| Source | Failure | UI |
|---|---|---|
| `UpdateUnits` / `UpdateThemeMode` / `UpdateLocale` | `CacheFailure` | None. The new value stays for the session; after a restart the old value returns (Open question 5) |
| `SetHomeCity` | `CacheFailure` | Snackbar "Something went wrong"; tile shows the value read back |
| `GetHomeCity` | `CacheFailure` / damaged JSON | Tile "Not set" (damaged JSON is already logged and treated as none) |
| `ClearWeatherCache` | `CacheFailure` | Snackbar "Something went wrong" |
| Network / location failures | — | Unreachable: F8 makes no request |

**Odd inputs and situations:**

| Case | Behaviour |
|---|---|
| Saved `units` / `themeMode` / `locale` unreadable (newer app version) | Defaults per field (F1). The tile shows the default. Picking a value overwrites it |
| `language == null`, device in Hindi | Tile "हिन्दी", sheet selects Hindi. Picking Hindi saves `hi` explicitly |
| Device language neither en nor hi | App resolves to English (first supported locale). Tile "English" |
| Same value picked again | No emit, no write |
| Units switched while Home is refreshing | Formatting changes at once; the fetch is unaffected |
| Language switched while a snackbar shows | The snackbar keeps its old text until it closes |
| Long home city name | 1 line + ellipsis (2.0 scale: under the label, wraps) |
| Home city picked that equals the current one | Saved again (harmless), no visible change |
| Home city changed here while GPS is granted | Saved. Home keeps using GPS (F3 rule). The tile shows the new city |
| Home city changed here while Home shows the home city | Home shows the new city on its next load: pull to refresh, retry or relaunch (Open question 8) |
| Clear cache while Favourites has tiles on screen | Tiles keep their in-memory weather. A pull refetches |
| Clear cache twice quickly | Second request ignored while the first runs |
| Clear cache with an empty table | `Success`, "Cache cleared" |
| Force crash in prod | Not reachable (section not built) |
| Force crash under `flutter test` | Tests use a zone or override `PlatformDispatcher.onError` to catch `ForcedTestCrash`; the confirm-cancel path is also tested |
| Licence page in Hindi | Material's own strings come from `flutter_localizations` (hi supported) |
| Rotation / resize | Re-layout by width; cubit state kept |
| Back from Search with no pick | Nothing saved |
| `homeCity` written by Settings, then onboarding reset | Not possible in v1 (no reset) |

## 14. Testing requirements

**Unit, data**
- `SettingsLocalDataSource` (fake `SharedPreferencesWithCache` through `InMemorySharedPreferencesAsync`): `writeUnits` / `writeThemeMode` / `writeLanguage` store `name` under the right key, and `read()` returns them (round trip for every enum value). A failing store (`failing_preferences.dart`) → `CacheException`.
- `SettingsRepositoryImpl`: each setter → `Success`; `CacheException` → `Err(CacheFailure)`. Existing tests stay green.
- `WeatherLocalDataSource.clear()` (`AppDatabase(NativeDatabase.memory())`): deletes every `cached_weather` row and leaves `favorites` and `recent_searches` rows. A closed database → `CacheException`.
- `WeatherRepositoryImpl.clearCache()`: `Success`; `CacheException` → `Err(CacheFailure)`.
- `AppInfo`: `fromPackageInfo` maps version and build number. The version text "1.0.0 (1)" comes from `versionValue`.

**Unit, domain (100 %)**
- `UpdateUnits`, `UpdateThemeMode`, `UpdateLocale`, `ClearWeatherCache`: forward the argument; forward `Success` and `Err`.

**Cubit (`bloc_test`, mocktail, ≥ 90 %)**
- `AppSettingsCubit`: every row of §8's first table, named by behaviour, for example `'emits imperial at once and saves it through UpdateUnits'`, `'emits nothing and saves nothing when the same units are picked'`, `'keeps the new theme when saving fails'`, `'saves the device language explicitly when language was null'`. Plus a check that the cubit's constructor takes no weather use case (D2/D3 by construction) and the F1 test `'starts with the settings it was given and emits nothing'`.
- `SettingsCubit`: every row of §8's second table, for example `'emits the saved home city on start'`, `'shows a failure notice and the read-back city when SetHomeCity fails'`, `'ignores a second clear while one is running'`.

**Widget**
- `SettingsTile`: label, value, chevron shown or hidden, `onTap` null → no ink and no `button` flag, destructive colours equal `colorScheme.error`, merged semantics label, value under the label at 1.6, no overflow at 2.0 / 320 wide, dark.
- `SettingsSection`: header text and the inset dividers between tiles (none after the last). The trailing chip renders.
- `SettingsPage` / `_SettingsView` with a real `AppSettingsCubit` (mocked use cases) or `MockCubit<AppSettings>`, a `MockCubit<SettingsState>`, a mock `StackRouter`, `AppConfig` (dev and prod) and a test `AppInfo`:
  - `SettingsPage` calls `start()` on create (mock cubit registered in `getIt` for this test only, then reset);
  - dev → four sections with the DEV chip; prod → three sections, no "Developer", "Logs", "Force crash" or "Clear cache" anywhere in the tree or semantics;
  - values: "Metric (°C)" / "Imperial (°F)", "System" / "Light" / "Dark", "English" / "हिन्दी" (null language resolved from the test locale), "Pune" / "Not set" / empty while not loaded, "1.0.0 (1)", "dev";
  - Units tile opens the sheet with both rows and subtitles; picking Imperial calls `unitsChanged(Units.imperial)`; dismissing calls nothing. The same for Theme (three rows, "System default" subtitle) and Language (endonyms, subtitle only when different, in en and hi);
  - after picking Imperial with a real `AppSettingsCubit`, a temperature formatted elsewhere on screen (a small probe widget using `UnitFormatter`) shows °F, and no weather use case mock was called (D2). After picking Hindi, `Localizations.localeOf` is `hi` and the page title is "सेटिंग्स" (D3);
  - Home city tile pushes `SearchRoute(purpose: SearchPurpose.pickHomeCity)`; a returned `City` calls `homeCityPicked(city)`; a null return calls nothing;
  - licences tile opens `LicensePage` (find by type);
  - Logs pushes `LogsRoute()`;
  - Clear cache → dialog copy → Cancel calls nothing → Clear calls `clearCacheRequested()`; notices `cacheCleared` → "Cache cleared", `failed` → "Something went wrong", each shown once;
  - Force crash → dialog copy → Cancel throws nothing → "Crash now" raises `ForcedTestCrash` (caught by a test zone / `PlatformDispatcher.onError` override);
  - tab re-activation calls `homeCityReloaded()`;
  - widths 390, 700, 1194 (column ≤ 640, centred, inside the rail); text scale 2.0 at 390 × 844 and 320 × 568 without overflow; light, dark, Hindi; `disableAnimations: true`.
- `LogsPage`: builds `TalkerScreen` with the app's `Talker`, title "Logs", and theme colours from tokens; a logged message appears in the list.
- `App`: changing `AppSettingsCubit` to dark switches `Theme.of(context).brightness`; to `hi` switches the locale; the theme animation duration is zero under `disableAnimations` (Open question 11). `app_test.dart` updated for the new `App` arguments.
- `app_router_test.dart`: `/dev/logs` resolves to `LogsRoute`. Existing routes unchanged.
- `injection_test.dart`: `UpdateUnits`, `UpdateThemeMode`, `UpdateLocale`, `ClearWeatherCache`, `SettingsCubit`, and `AppSettingsCubit` (with param and its new use cases) resolve.
- `arb_test.dart`: every new key in en and hi, with descriptions and placeholders.
- Replace the placeholder test in `settings_page_test.dart`. Regression: `option_sheet` and `confirm_dialog` tests, `adaptive_scaffold_test.dart`, `search_page_test.dart`, `onboarding_page_test.dart`, `home_page_test.dart`, `favorites_page_test.dart` stay green.

**Golden (alchemist, DESIGN.md §9):** `SettingsTile` (not starred): `test/goldens/features/settings/widgets/settings_tile_golden_test.dart`, light + dark, phone width, text scale 1.0, scenarios: value + chevron (Units), informational (Version), destructive (Force crash), no value + chevron (Logs). CI and macOS images committed under `goldens/ci/` and `goldens/macos/`, as for the existing goldens. `OptionSheet` already has its golden. Existing goldens must not change, and no `--update-goldens` is run for them.

**Integration:** none in F8. Phase 9's flow ("switch units") covers Settings end to end.

**Coverage:** domain 100 %, data and Cubits ≥ 90 %, overall ≥ 80 % (`very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`).

## 15. Definition of done

- [x] AC-1.1–1.6: units tile, sheet, instant re-render, no fetch (D2), saved and restored after restart, same-value no-op
- [x] AC-2.1–2.4: theme tile, sheet, cross-fade (none under reduce motion), saved, system follows device
- [x] AC-3.1–3.4: language tile (resolved when null), endonym sheet with subtitles, instant switch with no fetch and no `lang` (D3), saved
- [x] AC-4.1–4.6: home city tile, Search pick mode, save, cancel no-op, failure snackbar, refresh on tab activation
- [x] AC-5.1–5.2: version "x.y.z (n)" from the platform, flavor, licence page
- [x] AC-6.1–6.6: Developer section dev-only (gated on `AppConfig.flavor`), Logs page, Clear cache with confirm and snackbar, Force crash with confirm through the global handlers
- [x] AC-7.1–7.3: compact and centred 640 layouts with the rail, no overflow at 2.0, tokens and ARB only
- [x] `SettingsRepository` (`setUnits`, `setThemeMode`, `setLanguage`), data source and repository changes, `UpdateUnits`, `UpdateThemeMode`, `UpdateLocale` added with tests
- [x] `WeatherRepository.clearCache`, `WeatherLocalDataSource.clear`, `ClearWeatherCache` added with tests
- [x] `AppSettingsCubit` update methods and `SettingsCubit` (if approved, Open question 1) with every §8 sequence covered by `bloc_test`
- [x] `AppInfo` and its package (if approved, Open question 2); `tech-stack.md` and `pubspec.yaml` groups updated
- [x] `SettingsPage`, `SettingsSection`, `SettingsTile`, `_DevChip`, `LogsPage`, `LogsRoute` built; placeholder doc comment replaced; `SettingsRoute` unchanged
- [x] ARB: the new keys in en + hi (Hindi flagged for review), `flutter gen-l10n` run, generated files committed
- [x] `SettingsTile` golden added (light + dark); existing goldens unchanged
- [x] `dart run build_runner build --delete-conflicting-outputs` produces no diff
- [x] `dart format --set-exit-if-changed lib test integration_test` passes
- [x] `flutter analyze`: 0 issues
- [x] `very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random` passes; domain 100 %, data and Cubits ≥ 90 % (run as `flutter test --coverage --test-randomize-ordering-seed random`: `very_good` isn't installed here)
- [x] `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json` and the prod equivalent build
- [ ] Manual device check: switch units/theme/language and see Home, Favourites and Day detail update with no network traffic (Logs shows no HTTP); restart keeps them; change home city with location off; Clear cache then reopen Home shows the skeleton; Force crash appears in Logs as fatal; prod build has no Developer section
- [x] `project-overview.md` (§9 `ClearWeatherCache`, §10 `SettingsCubit`, §11 notes) and `DESIGN.md` (§5.5 tile variants, §6.9, §6.10, §8.2 new keys, changelog), plus `tech-stack.md` if a package is added, updated for what the user approves

## 16. Open questions

Blocking first.

1. **[blocking] A new `SettingsCubit`.** The home city tile needs an async read, a save after Search returns, and a refresh when the tab comes back. Clear cache needs a use case call and a result. §10 lists only `AppSettingsCubit` for Settings, and CLAUDE.md says not to add Blocs that aren't in §10 without asking. *Default assumed:* a page-scoped `SettingsCubit` (`GetHomeCity`, `SetHomeCity`, `ClearWeatherCache`), added to §10. *Alternatives:* (a) put the home city and cache clearing into `AppSettingsCubit`, which would need a wrapper state, makes an app-wide cubit hold page concerns, and still goes stale when Home changes the home city; (b) split dev actions into a `DevToolsCubit` (two new Blocs instead of one).
   **Answer (user, 2026-12-04):** Add `SettingsCubit` (default). Add it to §10.
2. **[blocking] Reading the version and build number.** F8 and DESIGN.md §5.5 show "Version 1.0.0 (12)". Nothing in tech-stack.md exposes it, and CLAUDE.md says to ask before adding a package. *Default assumed:* add `package_info_plus` (group `# Device services:`; update tech-stack.md), read once before `runApp` into a core `AppInfo` value provided to widgets like `AppConfig`. *Alternatives:* (a) an `APP_VERSION` / `APP_BUILD` pair in `env/*.json` (no package, but it duplicates `pubspec.yaml` and drifts); (b) a build_runner step that writes the pubspec version to a generated Dart constant (no runtime package, build number still needs the CLI value); (c) show the flavor only and drop the version row (breaks F8's "version, build number").
   **Answer (user, 2026-12-04):** Add `package_info_plus` (default). Update tech-stack.md and pubspec.
3. **[non-blocking] What "Force crash" does before Firebase exists.** F8 says "to test Crashlytics", but Crashlytics is reserved (F1 Open question 2), `CrashReporter` has no crash method, and the canvas copy promises "The app will close and send a crash report to Crashlytics (dev project)". *Default:* throw an uncaught `ForcedTestCrash` error that the global handlers log and send to `CrashReporter` as fatal (today `LogOnlyCrashReporter`, so it shows in Logs). The app doesn't close. Body copy: "This throws a test error and reports it as a crash." When Crashlytics lands, its reporter records it (and may add a native `crash()`). *Alternative:* add `CrashReporter.forceCrash()` now (a contract change), implemented as a throw in `LogOnlyCrashReporter` and as `FirebaseCrashlytics.instance.crash()` later.
4. **[non-blocking] Clear cache scope and use case.** §9 has no use case for it. The canvas says only saved forecasts are removed. *Default:* new weather-domain `ClearWeatherCache` → `WeatherRepository.clearCache()` → `WeatherLocalDataSource.clear()`, which deletes `cached_weather` only. Add it to §9. *Alternative:* also clear recent searches (the canvas copy says they stay).
5. **[non-blocking] A failed save of units, theme or language.** `PreferencesStore` keeps the new value in memory for the session when the disk write fails. *Default:* keep the new state, show nothing, and rely on the store's `CacheException` message being logged by the repository path. After a restart the old value returns. *Alternative:* revert the state and show a "Something went wrong" snackbar (needs a notice in app-wide state, or the methods returning a `Result` to the page).
6. **[non-blocking] Going back to "follow the device language".** `AppSettings.language` is nullable and null follows the device (F1), but DESIGN.md §5.5 offers only English and हिन्दी. *Default:* no "System" row. The tile shows the resolved language, and any pick saves it explicitly, so there is no way back to following the device. *Alternative:* a third row "System default" that writes null (needs a `PreferencesStore.remove` path and copy).
7. **[non-blocking] The "Change home city" header.** The `ChangeHomeCity` artboard titles Search "Change home city" with "Used when location is off. Current: Pune.". DESIGN.md §5.3 says home-city mode is `SearchPurpose.pickHomeCity` with "Choose your city" and "This city will be used when location is off". DESIGN.md wins. *Default:* reuse pick mode unchanged, with no Search change. *Alternative:* a `SearchPurpose.changeHomeCity` with the current city as an argument and two new keys (a change to `SearchRoute`'s contract and to F6).
8. **[non-blocking] Keeping Home and Settings in step with the home city.** Preferences have no stream. `WeatherBloc` resolves the place on request or refresh only. *Default:* Settings re-reads on tab activation (AC-4.6). Home shows a new home city on its next load (pull to refresh, retry, relaunch); this only matters when GPS is unavailable. *Alternative:* a `WatchHomeCity` stream (a settings repository change) that `WeatherBloc` and `SettingsCubit` listen to, or Home re-requesting on tab activation (changes F3).
9. **[non-blocking] How `LogsPage` gets the `Talker`.** Widgets may call `getIt` only inside `BlocProvider(create:)`. *Default:* `bootstrap.dart` passes `getIt<AppLogger>()` to `App`, which provides it with `RepositoryProvider<AppLogger>.value` (like `AppConfig`), and `LogsPage` reads `context.read<AppLogger>().talker`. *Alternative:* a tiny `LogsCubit` exposing the talker (another Bloc not in §10), or passing the `Talker` as a typed route argument from Settings (Settings would then need it).
10. **[non-blocking] Guarding `/dev/logs` and localising it.** The route exists in both flavors because auto_route routes are static. *Default:* no guard; it is only reachable from the dev-only section, and v1 has no deep links. TalkerScreen's built-in strings stay English (dev tool). *Alternative:* a `DevOnlyGuard` that redirects to `/` in prod.
11. **[non-blocking] Theme cross-fade under reduce motion.** `App` sets `themeAnimationDuration: AppDurations.base` without `AppDurations.resolve`, because `App`'s context sits above `MaterialApp`'s `MediaQuery`. *Default:* F8 makes the duration zero when the platform's `disableAnimations` flag is on (read from the view's `MediaQuery` or the platform dispatcher; the plan picks). *Alternative:* leave it (a 220 ms cross-fade even with reduce motion on).
12. **[non-blocking] Settings tile at large text.** DESIGN.md §5.5 doesn't cover text scale. *Default:* from 1.6 the value moves under the label (the same threshold as the hero and details). *Alternative:* keep one row and let the value ellipsize.
13. **[non-blocking] Canvas details that DESIGN.md lacks or differs on.** Units copy: DESIGN "Metric °C, km/h / Imperial °F, mph" vs canvas tile "Metric (°C)" and sheet subtitle "°C · km/h · hPa · km" → *default:* canvas (it matches §8.4's units). Theme sheet "System default" + "Follows your device setting" vs tile "System" → *default:* canvas (two keys). Language sheet subtitle "Hindi" → *default:* canvas, generalised to "show the name in the UI language when it differs". Dividers inset 56 (DESIGN) vs full width (canvas) → *default:* DESIGN. Section gap 24 (DESIGN `space-6`) vs 20 (canvas) → *default:* DESIGN. Tile label weight 500 (canvas) vs `title` 600 (DESIGN §3.4) → *default:* DESIGN (`titleMedium`). Version, Flavor, Force crash and Clear cache without a chevron, and Force crash in `danger` → *default:* canvas (DESIGN's `SettingsTile` always has a chevron). Hindi artboard shows the home city as "पुणे" → *default:* city names as saved (F6/F7 rule), so "Pune". `ThemeSheetDark` was not opened; compare it before building.
14. **[non-blocking] The licence page's app name.** `showLicensePage` shows an application name, and there is no `appName` key. *Default:* new `appName` "Weather" in both languages (the prod display name, §12), and the version text as `applicationVersion`. *Alternative:* a flavor-aware name ("Weather Dev" in dev).
15. **[non-blocking] New Hindi strings.** The §10 Hindi drafts (several from the `SettingsHindi` artboard, the rest new) need native review in `app_hi.arb` before merge.

# Phase 2 — Core

> Source: `project-overview.md` §15 phase 2; `DESIGN.md` §0 ("Building the theme (Phase 2, Core) → §2, §3, §4"), §3.8; `tech-stack.md`.
> Visual reference: "Weather App — UI" canvas and the Atmos design-system artifact (links in DESIGN.md §0).
> Status: slice A (design foundation) done 2026-12-01, merged in PR #2; follow-ups resolved 2026-12-02. Slices B–E not started.

Phase 2 is large, so it ships in slices, each with its own review stop:

| Slice | Scope | Status |
|---|---|---|
| **A. Design foundation** | Tokens, typography + bundled fonts, theme extensions, `AppTheme` light/dark with component themes, weather SVGs + `WeatherIconMapper` | **Done** (PR #2) |
| B. Errors & DI | `Result`, `Failure`, exceptions, get_it + injectable, `register_module.dart` | Not started |
| C. Networking & logging | Dio, Retrofit `OpenWeatherApi`, interceptors (ApiKey → Retry → Talker → ErrorMapper), Talker `AppLogger`, `CrashReporter` | Not started |
| D. l10n scaffold | ARB files (EN + HI), `flutter gen-l10n`, locale wiring | Not started |
| E. Shared widgets | `AppButton`, `AppIconButton`, `AppLoader`, `AppErrorView`, `EmptyStateView`, `OfflineBanner`, `FlavorBanner`, `SectionHeader`, `AppSnackBar`, `OptionSheet`, `ConfirmDialog`, goldens. Needs D for copy | Not started |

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

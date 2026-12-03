# DESIGN.md — Atmos Design System + Weather App UI Spec
 
> Source of truth for the UI of `weather_app` (Android + iOS).
> Companion to `docs/project-overview.md` (features, screens, flows) and `docs/tech-stack.md` (packages).
> Claude Code: read this file **before** writing any widget, theme or golden test. Never hard-code a colour, size, radius or font in a widget; always go through the tokens in §3 and the Flutter mapping in §4.
> Status: v1. Last updated 2026-11-30.
 
---
 
## 0. How to use this file
 
| You are… | Read |
|---|---|
| Building the theme (Phase 2, Core) | §2 Principles, §3 Foundations, §4 Flutter implementation |
| Building a shared widget (`core/widgets`) | §5 Components |
| Building a feature page | §6 Screens (the page) + §5 (every component it uses) |
| Writing goldens / a11y tests | §7 Accessibility, §9 Golden checklist |
| Adding copy | §8 Copy and localization |
 
Visual references:
- **Design system (Atmos):** tokens, 13 components, weather icon set — https://claude.ai/artifact/LfcmNeWeN4AR4j5w6UHYTf
- **All screens (57 artboards):** "Weather App — UI" canvas — https://claude.ai/artifact/8KfVqJFUZtc6uHTzMiciao (light, dark, every state, sheets, Hindi, tablet; blue-marked artboards are clickable in Play)
- **Icon SVGs:** download from the design system's "Weather icons" group into `assets/icons/weather/` (file names in §3.8).
Rule of precedence: **this file > the canvas > your own judgement.** If the canvas and this file disagree, this file wins; flag the mismatch.
 
---
 
## 1. Design concept
 
**"The sky sets the mood, the layout stays calm."**
 
- Neutral, cool-grey app chrome (backgrounds, cards, nav) that never changes.
- One **condition-tinted hero** per weather view. Its tint comes from the current condition group (clear, clouds, rain, drizzle, thunderstorm, snow, atmosphere) and day/night. This is the only place colour changes with weather.
- Big, confident temperature numerals in a display face; everything else is quiet.
- Solid colour fields, no gradients, no glassmorphism, no photo backgrounds. Works offline, renders fast, passes contrast.
- Own duotone SVG icon set (sun amber, cloud grey, rain blue) — the only illustrative element.
---
 
## 2. Principles
 
1. **Glanceable first.** Temperature + condition readable in < 1 s. Hero numerals are the largest thing on screen.
2. **Calm chrome, expressive data.** Only the hero tint, condition icons and AQI scale carry colour.
3. **States are designed, not afterthoughts.** Every data view has loading (skeleton), content, stale, offline, empty and error.
4. **Accessible by default.** 4.5:1 text contrast in both themes, 48 dp tap targets, semantics on every icon and value, layouts survive 200 % text scale.
5. **Bilingual by construction.** Fonts support Latin + Devanagari; nothing relies on English word length.
6. **Template-grade.** Tokens and components are generic enough to copy into the next Flutter project unchanged (only the condition palette is weather-specific).
---
 
## 3. Foundations (tokens)
 
Token names are kebab-case here and camelCase in Dart (`surface-2` → `surface2`).
 
### 3.1 Colour — base (chrome)
 
| Token | Light | Dark | Usage |
|---|---|---|---|
| `bg` | `#F4F6F8` | `#0B131B` | Scaffold background |
| `surface` | `#FFFFFF` | `#131E28` | Cards, sheets, nav bar |
| `surface-2` | `#EBEEF2` | `#1C2935` | Inset areas: search field, chips, skeleton base, segmented track |
| `surface-3` | `#DDE3E9` | `#25343F` | Skeleton highlight, pressed state on surface-2 |
| `border` | `#D5DBE2` | `#2A3946` | Hairlines, dividers, card outline (1 dp) |
| `border-strong` | `#7A8794` | `#5B6B79` | Input/control outlines (3:1 against bg) |
| `ink` | `#0F1A24` | `#EAF0F5` | Primary text, icons |
| `ink-muted` | `#4F5D6B` | `#9AAAB8` | Secondary text, labels, captions |
| `ink-faint` | `#5F6C79` | `#8494A1` | Tertiary text (≥ 4.5:1 on bg and surface) |
| `primary` | `#1F5F8B` | `#7CC0EC` | Primary buttons, selected nav, links, focus ring |
| `on-primary` | `#FFFFFF` | `#08202F` | Text/icons on `primary` |
| `primary-container` | `#D6E8F5` | `#163A52` | Selected chip, selected nav indicator, star (favourite on) background |
| `on-primary-container` | `#0B3550` | `#D6E8F5` | Text on `primary-container` |
| `sun` | `#F2A93B` | `#F5B955` | Sun glyph, favourite star fill. **Never for text.** |
| `rain` | `#26699F` | `#7CC0EC` | Chance-of-rain text and drop icon. Light is ≥ 4.5:1 on `bg`, `surface`, `surface-2` and `primary-container` (4.64:1) |
| `success` | `#2E7D4F` | `#6FCF97` | Positive status text |
| `warning` | `#9A5B00` | `#F2B45A` | Stale data label, caution text |
| `danger` | `#B3261E` | `#F2938C` | Error text, delete swipe background (with `on-danger`) |
| `on-danger` | `#FFFFFF` | `#3B0907` | Text/icons on `danger` |
| `offline` | `#33414E` | `#2A3946` | Offline banner background |
| `on-offline` | `#FFFFFF` | `#EAF0F5` | Offline banner text |
| `scrim` | `#0F1A24` @ 48 % | `#000000` @ 60 % | Behind sheets and dialogs |
| `dev-ribbon` | `#B3261E` | `#B3261E` | DEV flavor ribbon (text `#FFFFFF`) |
 
### 3.2 Colour — condition hero tints
 
Each condition has a **container** (hero background) and **on-container** (all hero text and inline icons). Hero text is always `on-container`, never `ink`.
 
| Condition group | Light container / on | Dark container / on | Notes |
|---|---|---|---|
| `clear-day` | `#FFE7A8` / `#2B2006` | `#3A2E10` / `#FFE7A8` | Clear, sun above horizon |
| `clear-night` | `#DCE1F2` / `#141B33` | `#1A2140` / `#DCE1F2` | Clear, after sunset |
| `clouds` | `#DCE3EA` / `#16212B` | `#24303B` / `#DCE3EA` | Clouds (801–804) |
| `rain` | `#CFE3F0` / `#0C2638` | `#102A3D` / `#CFE3F0` | Rain (5xx) |
| `drizzle` | `#D7EAEE` / `#0F2A30` | `#13303A` / `#D7EAEE` | Drizzle (3xx) |
| `thunder` | `#D9D4EC` / `#1E1838` | `#221D38` / `#D9D4EC` | Thunderstorm (2xx) |
| `snow` | `#E8F3FA` / `#12263A` | `#1E2A33` / `#E8F3FA` | Snow (6xx) |
| `atmosphere` | `#E4E1DA` / `#26231C` | `#2B2A26` / `#E4E1DA` | Mist, haze, smoke, dust, fog (7xx) |
 
`on-container` passes ≥ 10:1 on its container in both themes, so muted hero text uses `on-container` at **72 % opacity** (still ≥ 4.5:1).
 
Mapping: `WeatherCondition.group` + `isDay` (now between sunrise and sunset in city time) → `ConditionTint`. Only `clear` has a night variant in v1.
 
### 3.3 Colour — Air Quality (AQI 1–5)
 
Lightness steps down as AQI worsens, so the scale is readable without hue.
 
| AQI | Label (EN / HI) | Light | Dark | Text on it |
|---|---|---|---|---|
| 1 | Good / अच्छा | `#BEE8C6` | `#A6DDB2` | `#0F1A24` |
| 2 | Fair / ठीक | `#D8DE7A` | `#C8D45C` | `#0F1A24` |
| 3 | Moderate / मध्यम | `#F2B648` | `#EBA83A` | `#0F1A24` |
| 4 | Poor / खराब | `#E0702B` | `#D2662A` | `#0F1A24` |
| 5 | Very poor / बहुत खराब | `#9E2A44` | `#A8405A` | `#FFFFFF` |
 
The AQI label is always written next to the swatch — colour is never the only signal.
 
### 3.4 Typography
 
Two bundled font families (assets/fonts, no google_fonts), both with Latin + Devanagari coverage:
 
| Role | Family | Files to bundle | Why |
|---|---|---|---|
| Display & numerals | **Anek Latin** (+ **Anek Devanagari** as fallback) | variable or 400/500/600/700 | Tight, modern numerals for temperatures; matching Devanagari design |
| Text & UI | **Mukta** | 400/500/600/700 | Highly legible at small sizes, full Devanagari |
 
`fontFamilyFallback` on every style: `['Anek Devanagari', 'Mukta']` so Hindi never drops to a system font.
 
Type scale (sizes in logical px; line height as px):
 
| Style token | Family | Size / Line | Weight | Letter-spacing | Flutter `TextTheme` slot | Used for |
|---|---|---|---|---|---|---|
| `temp-hero` | Anek | 96 / 96 | 500 | -2 | custom (`AppTextStyles.tempHero`) | Hero temperature |
| `temp-lg` | Anek | 40 / 44 | 500 | -0.5 | custom (`tempLarge`) | Tablet hero secondary, large numerals |
| `temp-tile` | Anek | 28 / 32 | 500 | -0.25 | custom (`AppTextStyles.tempTile`) | Favourite tile temp |
| `display` | Anek | 34 / 40 | 600 | -0.5 | `displaySmall` | Onboarding title |
| `headline` | Anek | 26 / 32 | 600 | -0.25 | `headlineSmall` | Page titles (large app bar), hero city name |
| `title-lg` | Mukta | 20 / 28 | 600 | 0 | `titleLarge` | App bar title, sheet title |
| `title` | Mukta | 17 / 24 | 600 | 0 | `titleMedium` | Card titles, list primary text |
| `body-lg` | Mukta | 16 / 24 | 400 | 0 | `bodyLarge` | Body copy, onboarding text |
| `body` | Mukta | 14 / 20 | 400 | 0 | `bodyMedium` | Secondary list text, descriptions |
| `label` | Mukta | 14 / 20 | 600 | 0.1 | `labelLarge` | Buttons, tabs, chips |
| `caption` | Mukta | 12 / 16 | 500 | 0.2 | `bodySmall` | Timestamps, units, helper text |
| `overline` | Mukta | 11 / 16 | 700 | 0.8, UPPERCASE (EN only) | `labelSmall` | Section headers ("HOURLY", "5-DAY") |
 
Rules: numerals use `FontFeature.tabularFigures()` in hourly strip, daily list and details so columns don't jitter. Don't uppercase Hindi (no-op anyway) — section headers are written in sentence form in `app_hi.arb`.
 
### 3.5 Spacing (4-pt grid)
 
| Token | Value | Usage |
|---|---|---|
| `space-1` | 4 | Icon-to-label gap, tight stacks |
| `space-2` | 8 | Inside chips, between related lines |
| `space-3` | 12 | Between list rows' content, grid gaps |
| `space-4` | 16 | Screen horizontal padding (phone), card padding |
| `space-5` | 20 | Hero padding |
| `space-6` | 24 | Between sections |
| `space-8` | 32 | Onboarding/empty-state blocks, tablet padding |
| `space-10` | 40 | Large vertical breathing room |
| `space-12` | 48 | Min tap target size |
 
### 3.6 Radius
 
| Token | Value | Usage |
|---|---|---|
| `radius-sm` | 8 | Chips, small tiles, skeleton lines |
| `radius-md` | 12 | Inputs, list cards, detail tiles, snackbars |
| `radius-lg` | 20 | Section cards (hourly, daily, details, AQI) |
| `radius-xl` | 28 | Hero card, bottom sheet top corners |
| `radius-full` | 999 | Buttons, pills, nav indicator, search field |
 
### 3.7 Elevation
 
Flat by default: cards are `surface` on `bg` with a 1 dp `border`. Shadows only where something floats:
 
| Token | Value | Usage |
|---|---|---|
| `shadow-none` | none | Cards (default) |
| `shadow-float` | `0 4 16 rgba(15,26,36,0.12)` (dark: `0 4 16 rgba(0,0,0,0.40)`) | Snackbar, drag-in-progress favourite tile |
| `shadow-sheet` | `0 -8 24 rgba(15,26,36,0.10)` (dark: `rgba(0,0,0,0.5)`) | Bottom sheets |
 
### 3.8 Iconography
 
- **Weather icons:** own duotone SVG set in `assets/icons/weather/`, 64×64 viewBox, rendered with `flutter_svg` at 24 / 32 / 48 / 96. Not tinted at runtime (they carry their own fixed colours, designed to work on both themes and all hero tints).
| File | Condition codes |
|---|---|
| `clear_day.svg` | 800 (day) |
| `clear_night.svg` | 800 (night) |
| `partly_cloudy_day.svg` | 801–802 (day) |
| `partly_cloudy_night.svg` | 801–802 (night) |
| `clouds.svg` | 803–804 |
| `drizzle.svg` | 300–321 |
| `rain.svg` | 500–531 |
| `thunderstorm.svg` | 200–232 |
| `snow.svg` | 600–622 |
| `mist.svg` | 701–781 |
 
`WeatherIconMapper` (core/utils) maps `(code, isDay)` → asset path; it's a pure function with unit tests for every code range.
 
- **UI icons:** Material Symbols Rounded (outlined, weight 400) via the built-in `Icons.*_rounded` set; size 24, colour `ink` or `ink-muted`. Every icon-only button has a `tooltip` + `Semantics(label:)`.
### 3.9 Motion
 
| Token | Value | Usage |
|---|---|---|
| `motion-fast` | 120 ms, `Curves.easeOut` | Press states, star toggle |
| `motion-base` | 220 ms, `Curves.easeOutCubic` | Theme/units change cross-fade, sheet open |
| `motion-slow` | 360 ms, `Curves.easeInOutCubic` | Hero tint change between conditions, page transitions |
 
Display times (not motion): snackbar 4 s, 6 s with an action (`AppDurations.snackBar` / `snackBarWithAction`).

Respect `MediaQuery.disableAnimations`: durations collapse to zero. Lottie (onboarding illustration, empty states) is decorative and pauses when animations are disabled.
 
### 3.10 Layout and breakpoints
 
| Class | Width | Navigation | Weather view | Padding |
|---|---|---|---|---|
| Compact (phone) | < 600 | `NavigationBar` (bottom, 3 tabs) | Single column scroll | 16 |
| Medium (small tablet, portrait) | 600–839 | `NavigationRail` | Single column, max content width 640, centred | 24 |
| Expanded (tablet) | ≥ 840 | `NavigationRail` (extended labels ≥ 1200) | Two panes: left = hero + hourly (5/12), right = AQI + details + daily (7/12) | 32, 24 gutter |
 
Implement with a single `AppBreakpoints` helper + `LayoutBuilder`; never branch on `Platform`.
 
---
 
## 4. Flutter implementation
 
### 4.1 Files (`lib/app/theme/`)
 
```
app/theme/
├── app_theme.dart                 # AppTheme.light() / AppTheme.dark() → ThemeData
├── font_licenses.dart             # registerFontLicenses(): OFL of bundled fonts → LicenseRegistry
├── tokens/
│   ├── app_palette.dart           # raw hex constants (private to theme)
│   ├── app_spacing.dart           # AppSpacing.s1 … s12 (double)
│   ├── app_radius.dart            # AppRadius.sm … full (+ BorderRadius helpers)
│   ├── app_durations.dart         # AppDurations.fast/base/slow + curves + resolve() for reduce-motion
│   ├── app_breakpoints.dart       # WindowSizeClass compact/medium/expanded + helpers
│   └── app_typography.dart        # AppTextStyles + buildTextTheme(ColorScheme)
└── extensions/
    ├── app_colors.dart            # ThemeExtension<AppColors> (base tokens not in ColorScheme)
    ├── app_shadows.dart           # ThemeExtension<AppShadows> (§3.7: float, sheet)
    ├── condition_tint.dart        # ConditionTint + ConditionTintKey
    ├── condition_colors.dart      # ThemeExtension<ConditionColors> (§3.2)
    ├── aqi_colors.dart            # ThemeExtension<AqiColors> (§3.3)
    └── context_theme_x.dart       # context.colors / conditions / aqi / shadows / text
```

Fonts are bundled as static instances (400/500/600/700) in `assets/fonts/`; Anek ships upstream only as a variable font, so it was instanced at `wdth` 100. Font family names and asset paths come from flutter_gen (`FontFamily.*`, `Assets.*` in `lib/gen/`).
 
### 4.2 ColorScheme mapping (Material 3)
 
| ColorScheme slot | Token |
|---|---|
| `surface` | `bg` |
| `surfaceContainerLowest` | `surface` |
| `surfaceContainer` | `surface-2` |
| `surfaceContainerHigh` | `surface-3` |
| `onSurface` | `ink` |
| `onSurfaceVariant` | `ink-muted` |
| `outline` | `border-strong` |
| `outlineVariant` | `border` |
| `primary` / `onPrimary` | `primary` / `on-primary` |
| `primaryContainer` / `onPrimaryContainer` | `primary-container` / `on-primary-container` |
| `error` / `onError` | `danger` / `on-danger` |
| `scrim` | `scrim` |
 
Also mapped, so Material defaults stay on-palette: `secondary*` = `primary*` (Atmos has one accent), `surfaceContainerLow` = `surface`, `surfaceContainerHighest` = `surface-3`, `inverseSurface` / `onInverseSurface` = `ink` / `bg`, `inversePrimary` = the other theme's `primary` (snackbar action), `surfaceTint` = transparent (flat).

Everything else (`sun`, `rain`, `warning`, `success`, `ink-faint`, `offline`, `dev-ribbon`) lives in `AppColors`.
 
### 4.3 ThemeExtension shape
 
```dart
@immutable
class ConditionTint {
  const ConditionTint({required this.container, required this.onContainer});
  final Color container;
  final Color onContainer;
  Color get onContainerMuted => onContainer.withValues(alpha: 0.72);
  static ConditionTint lerp(ConditionTint a, ConditionTint b, double t) => ConditionTint(
        container: Color.lerp(a.container, b.container, t)!,
        onContainer: Color.lerp(a.onContainer, b.onContainer, t)!,
      );
}
 
enum ConditionTintKey { clearDay, clearNight, clouds, rain, drizzle, thunder, snow, atmosphere }
 
class ConditionColors extends ThemeExtension<ConditionColors> {
  // One named field per key (clearDay … atmosphere), so instances are const
  // and `of` is an exhaustive switch rather than a map lookup with `!`.
  ConditionTint of(ConditionTintKey key) => switch (key) { … };
  // copyWith + lerp (lerp each tint) …
}
 
extension ContextThemeX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  ConditionColors get conditions => Theme.of(this).extension<ConditionColors>()!;
  AqiColors get aqi => Theme.of(this).extension<AqiColors>()!;
  AppShadows get shadows => Theme.of(this).extension<AppShadows>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
```

`AqiColors` exposes `backgroundFor(index)` / `foregroundFor(index)` for AQI 1–5 (throws outside that range). Each extension has `static const light` / `dark` instances.
 
Component themes to set in `AppTheme` (so widgets stay token-free): `filledButtonTheme`, `outlinedButtonTheme`, `textButtonTheme` (StadiumBorder, min size 48, `label` style), `cardTheme` (surface, `radius-lg`, 1 dp border, elevation 0), `navigationBarTheme` (surface, indicator `primary-container`, height 72), `navigationRailTheme`, `bottomSheetTheme` (surface, `radius-xl` top, drag handle on), `dialogTheme` (`radius-lg`), `snackBarTheme` (floating, `radius-md`, inverse surface = `ink` bg / `bg` text), `inputDecorationTheme` (filled `surface-2`, `radius-full`, no border, focus ring 2 dp `primary`), `listTileTheme` (min height 56, `title` / `body` styles), `switchTheme`, `radioTheme`, `dividerTheme` (`border`, 1 dp), `progressIndicatorTheme`, `appBarTheme` (bg `bg`, no scroll-under tint, `title-lg`). Focus: `filledButtonTheme`, `outlinedButtonTheme`, `textButtonTheme` and `iconButtonTheme` draw a 2 dp `primary` ring outside the shape when focused (`AppTheme.focusRingWidth`); `focusColor` is `primary` at 12 % for list tiles and cards.
 
### 4.4 Theme switching
 
`AppSettingsCubit` exposes `ThemeMode`; `MaterialApp.router(theme: AppTheme.light(), darkTheme: AppTheme.dark(), themeMode: …)`. `themeAnimationDuration = AppDurations.base`. Units and locale changes rebuild formatted values only (D2/D3) — no layout change.
 
---
 
## 5. Components
 
Shared widgets live in `lib/core/widgets/` (cross-feature) or `features/<f>/presentation/widgets/` (feature-only). Every component: const constructor, no business logic, takes plain values or entities, exposes `Semantics`, has a golden in light + dark.
 
### 5.1 Core (cross-feature)
 
| Widget | Location | Spec |
|---|---|---|
| `AppButton` | core/widgets | Variants `primary` (FilledButton), `secondary` (OutlinedButton, `border-strong`), `text` (TextButton). Height 52, `radius-full`, `label` style, optional leading icon 20. `isLoading` swaps label for 20 dp progress (keeps width). `expanded` = full width. |
| `AppIconButton` | core/widgets | 48×48 hit area, 24 icon, required `tooltip`. Variant `tonal` = `surface-2` circle. Optional `color` for the icon (null = `ink`); the favourite star uses it. |
| `AppLoader` | core/widgets | Wraps child in `Skeletonizer`; skeleton base `surface-2`, highlight `surface-3`, `radius-sm` bones (still `surface-2` bones under reduce motion). Shows the real layout with fake data (`WeatherBundle.placeholder()`), not a spinner. Screen readers hear "Loading", not the placeholder values. |
| `AppErrorView` | core/widgets | Centred column, max width 320: 56 `ink-muted` icon in a `surface-2` circle 120 (cloud-off; `search_off` for not found, `location_off` for location failures), `title` message, `body` detail (`ink-muted`), `AppButton.primary` (+ secondary where §8.3 lists two actions). Takes a `Failure` and an `onAction(ErrorAction)` callback: the copy and labels come from `FailureCopy` (§8.3, shared with the onboarding location sheet), the screen decides what each action does. Dev flavor: extra `caption` dev hint (e.g. "Check OPENWEATHER_API_KEY in env/dev.json"). |
| `EmptyStateView` | core/widgets | Same layout as error, with icon, title, body and up to two actions (primary + secondary), stacked full width. Scrolls instead of overflowing at large text scales. `isPrimaryLoading` shows the primary button's progress while an action runs (Home's "Enable location"). |
| `LocationAccessSheet` | core/widgets | The blocked-location bottom sheet (§6.2, §8.3), shared by Onboarding and Home through `showLocationAccessSheet`. |
| `OfflineBanner` | core/widgets | Full-width strip under the status bar, `offline` bg, `on-offline` text, cloud-off icon 18, `caption` "You're offline · Showing saved weather". Height 36 (grows with text scale). Slides down (`motion-base`). Announced with `SemanticsService.announce` once. Shown app-wide by `OfflineBannerHost` in `MaterialApp.builder` (inside the DEV ribbon, above every route, sheet and dialog). The status-bar area above it keeps `bg`. While it shows, routes lose their top inset, so nothing is padded twice; the inset handover follows the slide. |
| `FlavorBanner` | core/widgets | `Banner(location: topEnd, message: 'DEV', color: dev-ribbon)` around the app in dev only. |
| `SectionHeader` | core/widgets | `overline` text in `ink-muted`, optional trailing `TextButton` (e.g. "Clear all"). Padding: 0 / 4 / 8. `Semantics(header: true)`. |
| `AppSnackBar` | core/widgets | Helper `showAppSnackBar(context, message, {actionLabel, onAction})`; floating, `radius-md`, 4 s (with action 6 s, `AppDurations.snackBar` / `snackBarWithAction`). A new snackbar replaces the current one instead of queueing. |
| `OptionSheet<T>` | core/widgets | `showOptionSheet<T>(context, title:, options:, selected:)` → the picked value or null. Modal bottom sheet: drag handle, `title-lg` title, list of `RadioListTile`s (56 high, `title` label, optional `caption` subtitle), selection applies immediately and closes after `motion-fast`. Used for units, theme, language. |
| `ConfirmDialog` | core/widgets | `showConfirmDialog(context, …)` → `true` only on confirm. `AlertDialog`, `title-lg` title, `body` content, actions: text "Cancel" + text/filled destructive (`danger`). Used for "Clear recent searches?". |
| `AdaptiveScaffold` | app/view | Bottom `NavigationBar` (compact) ↔ `NavigationRail` (medium+). Tabs: Home (`home_rounded`), Favourites (`star_rounded`), Settings (`settings_rounded`). Indicator `primary-container`. |
 
### 5.2 Weather feature
 
| Widget | Spec |
|---|---|
| `WeatherView` | The shared body for Home and City weather. Inputs: `WeatherBundle`, `Units`, `now` (UTC, from the state), `onRefresh` (null turns pull to refresh off), `onDayTap`, optional `onHeroVisibilityChanged` (reports whether any of the hero is still in view, measured from the rendered hero; City weather uses it for its title). The layout (single column, centred 640 column, or two panes) comes from the available width. `RefreshIndicator` + `CustomScrollView`. Order: Hero → Hourly → AQI → Details → 5-day → "Last updated" footer. Expanded layout: two panes (§3.10). |
| `WeatherHeroCard` | `radius-xl`, condition `container` bg, padding `space-5`. Row 1: location pin 18 + city name (`headline`, max 2 lines) + `caption` country/date. Row 2: `temp-hero` value + unit superscript (`title-lg`) left, 96 weather icon right. Row 3: condition label (`title`), then one `body` line "Feels like 30° · H 31° · L 21°". All text `on-container` / `on-container-muted`. Semantics: single merged label "Pune, 28 degrees, partly cloudy, feels like 30, high 31, low 21". Stale: a `caption` pill "Updated 25 min ago" below the card, `warning` text on a `surface` pill (the card's tint has no `warning` pairing that passes 4.5:1). Outside the merged semantics label, so it is announced separately. The date is `DateFormat.MMMEd` ("Thu, Dec 3"). At text scale 1.6 and above the icon moves below the temperature. |
| `HourlyForecastStrip` | Card (`radius-lg`). `SectionHeader` "Next 24 hours". Horizontal `ListView`, 8 `HourlyTile`s (6 visible on a phone). Tile: 52 wide, column: time (`caption`, `ink-muted`; first = "Now"), 32 icon, temp (`title`, tabular), rain chance (`caption`, rain-blue `#26699F` light / `#7CC0EC` dark; hidden if < 10 %). Current tile has `primary-container` background, `radius-md`; it is built from the current weather, not from a forecast slot. |
| `DailyForecastList` | Card (`radius-lg`). `SectionHeader` "5-day forecast". 5 `DailyForecastRow`s separated by `border` dividers. Row (min height 56, tappable → Day detail, chevron 20): day name (`title`, 64 wide; "Today"), 28 icon, rain chance caption, **temperature range bar** (min temp `body` muted – bar – max temp `title`). Range bar: 4 high, `radius-full`, track `surface-2`, fill from day min to day max positioned within the 5-day overall range, single `primary` fill (no hue ramp — keep it calm). |
| `WeatherDetailsGrid` | `SectionHeader` "Details". 2-column grid (compact) / 3-column (expanded) of `DetailTile`s, gap `space-3`. Tile: `surface` card `radius-md`, padding `space-4`, icon 20 `ink-muted` + `caption` label, value Anek 24/30 semibold (tabular), optional `caption` sub-value. Tiles: Humidity, Wind (value + direction arrow rotated by `windDeg` + compass label "NW"), Pressure, Visibility, Cloud cover, Sunrise / Sunset (one wide tile spanning 2 columns with a small sun-arc). |
| `AirQualityCard` | Card (`radius-lg`). Header row: "Air quality" `title` + AQI pill (AQI colour bg, number + label). 5-segment scale bar (each segment an AQI colour, the active one 12 tall vs 6). Pollutant row: PM2.5, PM10, O₃, NO₂ in 4 columns: `caption` name, `title` value (tabular), `caption` "µg/m³". |
| `LastUpdatedLabel` | `caption` `ink-faint`, centred: "Updated 2 min ago". Stale (> 10 min): `warning` colour + clock icon. |
| `DayDetailSlotTile` | Row in Day detail: time (`title`, at least 56 wide, grows with text scale), 32 icon + condition (`body`), temp (`title-lg`), then three chips: rain % (`water_drop_rounded`, `rain`, always shown, even 0 %), wind km/h (`air_rounded`) and humidity % (`water_rounded`). Chips: `surface-2` fill, `radius-sm`, `space-2` × `space-1` padding, 16 icon + `caption`. Two-line on compact (time · icon · temp on line 1; chips wrap on line 2, under the icon). One-line on medium and expanded only below text scale 1.6 and when the card is at least 560 × text scale wide; otherwise two-line. From text scale 1.6 the two-line layout stacks into full-width lines. One merged label, not tappable. |
| `DaySummaryHeader` | Day detail top: condition tint container (`radius-xl`), day name `headline` ("Today" for today), date `body` (`MMMMd`, "December 1"), icon 64 (moves below the text from text scale 1.6), "H 30° · L 20°" `title-lg`, dominant condition label. Solid fill, no animation, one merged label. |
| `FavoriteStarButton` | App bar `AppIconButton`: `star_outline_rounded` (`ink`) ↔ `star_rounded` (`sun`). Scale bounce on toggle: up to 1.2 and back over `motion-fast`, none under reduce motion. Tooltip "Add to favourites" / "Remove from favourites"; one merged semantics node with `toggled`. When 10 favourites reached: the outline star turns `ink-faint` but stays tappable, and a tap shows snackbar "You can save up to 10 cities". |
| `WeatherStateView` | The body Home and City weather share: skeleton, content with pull to refresh, the refresh-failure snackbar and the error view. Reads `WeatherBloc` and `AppSettingsCubit`; Home passes a builder for its no-location state. |
 
### 5.3 Search feature
 
| Widget | Spec |
|---|---|
| `CitySearchField` | In the app bar area: a 64 row with back button (an `onBack` callback; the widget never touches the router) + filled field (`surface-2`, `radius-full`, height 48, search icon leading, clear ✕ trailing when not empty), autofocus, `textInputAction: search` (the key only hides the keyboard; search runs as you type), hint "Search for a city". |
| `RecentSearchTile` | `ListTile`, min height 64: history icon 20 `ink-muted`, city (`title`), "State, IN" (`body` muted; the ISO code, there is no country-name table). No trailing icon in v1. |
| `SearchOfflineNotice` | Card above the recents after a search fails offline: `surface-2`, `radius-md`, `cloud_off` icon, "Can't search while offline" (`label`) + body (`body` muted). A live region. Phase 8's app-wide strip is separate. |
| `CityResultTile` | `ListTile`: location icon, city name with the **matched prefix at 700 and the rest at 400** (`title` is already 600, so a 600 prefix would show no difference), "State, IN" (`body` muted; ISO code), trailing country code chip (`surface-2`, `radius-sm`, `caption` w600, hidden from screen readers). Min height 64. No flag emoji. |
| States | Idle (recents, or `EmptyStateView` "Search any city in the world" if no recents), Loading (3 skeleton tiles), Results, No results (`EmptyStateView` "No cities match "xyz"" + body "Check the spelling or try a nearby larger city"), Offline (`SearchOfflineNotice` above the recents, no "Clear all"), Error (`AppErrorView` in the search context, the standard layout; no compact variant). |
| Onboarding / home-city mode | Same page with `SearchPurpose.pickHomeCity`: app bar title "Choose your city" above the field and a `caption` helper "This city will be used when location is off". Returns the picked `City`; the caller saves it as the home city. |
 
### 5.4 Favourites feature
 
| Widget | Spec |
|---|---|
| `FavoriteCityTile` | Card `surface`, `radius-md`, min height 80, padding start `space-1` (around a 48 × 48 handle) and end `space-4`. Left: drag handle (`drag_indicator_rounded`, 24, `ink-faint`, visible always for discoverability) + city `title` (max 2 lines) + a line that depends on the status. Right: 32 icon in a 44×44 `radius-sm` well filled with the condition `container` tint + 28 px temp (`temp-tile`, tabular, at least 48 wide). From text scale 1.6 the temperature moves under the well. No coloured edge stripes. Statuses: `fresh` "IN · Rain" (`body` muted); `stale` "Saved 25 min ago" and `refreshFailed` "Couldn't refresh · saved 3 h ago" (`caption` w600 `warning`, `schedule_rounded` 14); `loading` bones for the line, well and temperature (the name stays real); `unavailable` "Couldn't load weather" with an empty `surface-2` well and no temperature. Reads as one button with a "Remove" action; the handle is its own node, "Reorder Mumbai". |
| Swipe-to-delete | `Dismissible` end-to-start, background `danger` with `delete_rounded` + "Remove" (`on-danger`), `radius-md`. On dismiss → snackbar "Mumbai removed" + "Undo". |
| Reorder | `ReorderableListView` with `proxyDecorator` adding `shadow-float` + scale 1.02. |
| Header | Large title "Favourites" + `caption` counter "4 of 10". When full: counter turns `warning` and gets a 14 `info_outline_rounded` icon. At text scale 2.0 the counter wraps under the title. |
| Empty | `EmptyStateView`: star icon, "No favourite cities yet", "Save cities to check their weather at a glance", primary "Search a city". |
 
### 5.5 Settings feature
 
| Widget | Spec |
|---|---|
| `SettingsSection` | `SectionHeader` + card (`radius-lg`) containing `SettingsTile`s divided by inset `border` dividers (inset 56). An optional `badge` string draws the `DEV` chip next to the header (`dev-ribbon` fill, `on-dev-ribbon` text, `overline`, `radius-full`); header and chip read as one node, "Developer, DEV". |
| `SettingsTile` | `ListTile` min height 56: leading icon in 36 `surface-2` circle, `title` label, the current value (`body` muted) sits in the title row, at the trailing edge, and from text scale 1.6 moves under the label. A chevron shows only on rows that open a page or sheet; informational rows (Version, Flavor) and dev actions (Force crash, Clear cache) have none. Force crash uses `danger`. Tapping opens `OptionSheet`. The merged label is "Units, Metric (°C)". Sheets: Units rows "Metric" (°C · km/h · hPa · km) and "Imperial" (°F · mph · inHg · mi); Theme rows "System default" (Follows your device setting), "Light", "Dark"; Language rows are endonyms (English, हिन्दी), with a subtitle in the UI language only when it differs. |
| Sections | **Preferences**: Units (Metric °C, km/h / Imperial °F, mph), Theme (System / Light / Dark), Language (English / हिन्दी). **Location**: Home city (value = city name or "Not set"). **About**: Version "1.0.0 (12)", Flavor "dev" / "prod", Open-source licences (→ `showLicensePage`). **Developer** (dev flavor only, with a `DEV` chip in the header): Logs (→ `/dev/logs`), Force crash (`danger` text, confirm dialog), Clear cache (confirm dialog → snackbar "Cache cleared"). |
 
### 5.6 Dev tools
 
`LogsPage` = `TalkerScreen` themed with Atmos: bg `bg`, cards `surface`, monospace `JetBrains Mono` **not bundled** → use `fontFamily: 'monospace'` platform default for log text only, applied through the text theme around `TalkerScreen`. Log colours: error, critical, exception and http-error `danger`; warning `warning`; info `ink`; debug and verbose `ink-muted`; http request and response and route `primary`; Bloc `success`.
 
---
 
## 6. Screens
 
Phone frame reference: 390 × 844 (iPhone 14/15). Every screen below is drawn on the canvas in light; Home is also drawn in dark and at tablet size.
 
### 6.1 Splash (native)
- `flutter_native_splash`: background `bg` (light `#F4F6F8`, dark `#0B131B`), centred app icon mark (sun-and-cloud glyph from `partly_cloudy_day.svg` on a `primary` rounded square, 120 dp). Android 12+: same icon on `bg`. No text, no spinner.
- App icon: `primary` (`#1F5F8B`) background, white cloud + amber sun. Dev flavor icon adds a red `DEV` band at the bottom.
### 6.2 Onboarding `/onboarding`
- `bg` scaffold, padding 24. Top 55 %: illustration area — hero-tint `clear-day` container, `radius-xl`, with the large 160 dp `partly_cloudy_day` icon (Lottie later in Phase 8; static SVG fallback).
- `display` title: "Weather for where you are". `body-lg` muted: "Allow location access to see the forecast for your current spot. You can always search for any city instead."
- Bottom: `AppButton.primary` (expanded, `my_location_rounded` icon) "Use my location"; `AppButton.secondary` (expanded) "Search a city instead". `caption` muted: "Your location is only sent to OpenWeather as coordinates to fetch weather."
- Loading state on primary button while the location-services check and the permission dialog run. Onboarding takes no GPS fix; Home gets the position (F3).
- **Permission permanently denied sheet:** `OptionSheet`-style modal: location-off icon 36 in a 72 `surface-2` circle, `title-lg` "Location access is off", `body` with the §8.3 copy ("Allow location for Weather in Settings, or search for a city."), primary "Open settings", secondary "Search a city". Copy and actions come from `FailureCopy`.
- **Location services disabled:** same sheet, title "Location services are off", primary "Turn on location".
### 6.3 Main shell `/`
- `AdaptiveScaffold` with 3 destinations. Home tab is the default. Offline banner sits above the tab content (below status bar), across all tabs.
### 6.4 Home `/home`
- Top app bar (no title, transparent `bg`): leading none; trailing `AppIconButton` search (→ `/search`).
- Body: `WeatherView` for GPS city or home city.
- **States:**
  - Loading (first launch, no cache): `AppLoader` over `WeatherView` with placeholder data.
  - Content (fresh).
  - Stale (cache > 10 min while refreshing): hero shows "Updated 25 min ago" pill; footer label in `warning`.
  - Offline + cache: `OfflineBanner` + content + stale label; pull to refresh → snackbar "No connection. Showing saved weather".
  - Offline, no cache: `AppErrorView` (cloud-off, "You're offline", "Connect to the internet to load the forecast.", Retry).
  - No location source: `EmptyStateView` (location-off icon, "Where should we look?", "Turn on location or pick a city to see the forecast.", primary "Enable location", secondary "Search a city").
  - Error (401/429/5xx): `AppErrorView` with mapped copy.
- Tablet (expanded): two panes as §3.10, rail on the left.
### 6.5 City weather `/city/:lat/:lon`
- App bar: back, title = city name (`title-lg`, one line with an ellipsis; fades in once the hero is fully under the app bar, hidden on top to avoid duplication and while loading, always shown in the error state), trailing `FavoriteStarButton`.
- Body: `WeatherView` (same component, same states).
### 6.6 Day detail `/city/day`
- App bar: back, title "Tuesday" ("Today" for today) + city as `caption` subtitle, one line each with an ellipsis. The app bar grows with the text scale so both lines fit at 2.0.
- `DaySummaryHeader`, then `SectionHeader` "Every 3 hours", list of up to 8 `DayDetailSlotTile`s in a `radius-lg` card with dividers. No loading, error, stale or offline states (typed argument, no network). A day with no slots shows the summary only. Medium and expanded: one column centred at 640, not two panes.
### 6.7 Search `/search`
- See §5.3. Keyboard open in the default state. On medium and expanded widths: one column centred at 640. A failed "Clear all" keeps the recents and shows a snackbar once. Result tap → saves recent → pushes City weather (or, in pick mode, pops with the picked city for the caller to save).
- "Clear all" in the Recent header → `ConfirmDialog` "Clear recent searches?" / "This removes all {count} recent cities." / Cancel · Clear.
### 6.8 Favourites `/favorites`
- Large title header "Favourites" + counter; list of `FavoriteCityTile`s; pull to refresh refreshes all; empty state; snackbar with Undo after delete. A search action sits in the app bar while the list isn't empty (the empty state has its own button). New favourites are added at the end of the list. Tiles show cached weather first; the tab fetches only missing or stale cities on open. On medium and expanded widths the list is one centred 640 column.
### 6.9 Settings `/settings`
- Large title "Settings" (no app bar; it scrolls with the content); sections §5.5. Each picker opens `OptionSheet`. Changes apply instantly with a `motion-base` cross-fade, skipped under reduce motion. On medium and expanded widths the sections are one centred 640 column.
### 6.10 Logs `/dev/logs` (dev only)
- Talker screen, Atmos-themed (§5.6), app bar "Logs" with share and clear actions. No guard (reachable only from the dev-only section); TalkerScreen's own strings stay English.
### 6.11 Screen inventory (canvas artboards)
 
| Artboard | Screen / state | DESIGN.md |
|---|---|---|
| `Main` / `HomeDark` | Home, full scroll, light / dark | §6.4 |
| `HomeTablet` | Home, expanded two-pane + rail | §3.10, §6.4 |
| `HomeLoading` · `HomeOffline` · `HomeOfflineNoCache` · `HomeNoLocation` · `HomeError` | Skeleton · offline with cache (stale) · offline no cache · no location source · 429 with DEV ribbon | §6.4, §8.3 |
| `Splash` · `Onboarding` · `PermissionDenied` · `SearchPickHome` | Launch and first-run flow | §6.1, §6.2, §5.3 |
| `CityWeather` · `DayDetail` | Pushed city (favourite on, rain tint) · 3-hour breakdown | §6.5, §6.6 |
| `SearchRecents` · `SearchResults` · `SearchNoResults` · `ClearRecents` | Search states + confirm dialog | §6.7 |
| `Favorites` · `FavoritesInteract` · `FavoritesEmpty` · `FavoritesDark` | List · swipe/drag/undo · empty · dark | §6.8 |
| `Settings` · `SettingsHindi` · `UnitsSheet` · `ThemeSheet` · `LanguageSheet` · `Logs` | Settings (dev) · Hindi · pickers · Talker logs | §6.9, §6.10 |
| `HomeMedium` · `HomeImperial` · `HomeHindi` · `HomeLargeText` · `HomeOfflineDark` · `CityWeatherScrolled` · `CityFavLimit` | Home and city variants: medium width, imperial units, Hindi, large text, offline dark, scrolled app bar, favourites-limit snackbar | §3.10, §6.4, §6.5, §7 |
| `DayDetailToday` · `DayDetailTablet` | Day detail for today · tablet | §6.6 |
| `SplashDark` · `OnboardingLoading` · `LocationServicesOff` · `ChangeHomeCity` | Launch and location variants | §6.1, §6.2, §5.3 |
| `SearchEmpty` · `SearchLoading` · `SearchError` · `SearchOffline` · `ClearRecentsDark` | More search states | §6.7 |
| `FavoritesFull` · `FavoritesOffline` · `FavoritesInteractDark` · `FavoritesTablet` | Favourites at the limit · offline · dark interactions · tablet | §6.8 |
| `SettingsProd` · `SettingsTablet` · `ThemeSheetDark` · `ClearCacheDialog` · `ForceCrashDialog` | Settings without dev tools · tablet · dark sheet · dev dialogs | §6.9 |
| `ConditionTints` · `AppIcons` | Reference boards: hero tints for every condition · app icon and splash mark | §3.2, §3.8, §6.1 |
 
---
 
## 7. Accessibility
 
- **Contrast:** all text pairs in §3 are ≥ 4.5:1 (hero on-container ≥ 10:1; muted variants ≥ 4.5:1). Non-text UI (control outlines, icons that convey meaning, focus ring) ≥ 3:1 — that's why controls use `border-strong`, not `border`.
- **Targets:** every tappable ≥ 48×48 dp (`MaterialTapTargetSize.padded`).
- **Semantics:**
  - Hero: one merged label (see §5.2). Hourly tile: "6 PM, 27 degrees, partly cloudy, 20 percent chance of rain". Daily row: "Tuesday, high 30, low 20, clear, opens details" (`button: true`).
  - Weather SVGs: `excludeFromSemantics` when the condition text is next to them; otherwise `semanticsLabel`.
  - AQI: "Air quality 3 of 5, moderate".
  - Wind arrow: "Wind 12 kilometres per hour from north-west".
  - Day summary: "Tuesday, December 1, clear, high 30, low 20". Day slot: "18:00, 27 degrees, partly cloudy, 20 percent chance of rain, wind 12 kilometres per hour, humidity 60 percent" (not a button).
  - Favourite star: `toggled` state.
- **Text scale:** test at 1.0, 1.3, 2.0. At ≥ 1.3 the hourly strip tiles grow in height (not width-clipped); detail grid switches to 1 column at ≥ 1.6; hero icon moves below the temperature at ≥ 1.6.
- **Reduce motion:** honour `disableAnimations` (§3.9).
- **Focus/keyboard (tablets with keyboards):** visible 2 dp `primary` focus ring (on buttons, drawn outside the shape so it shows on a `primary` fill; other controls keep Material's `primary`-tinted focus overlay), logical traversal order (hero → hourly → AQI → details → daily). The order is checked as screen-reader order; Tab visits only the controls (app bar actions, then daily rows), because the other cards hold nothing focusable.
---
 
## 8. Copy and localization
 
### 8.1 Voice
Plain, calm, short. Sentence case everywhere (no Title Case Buttons). Numbers before words ("12 km/h"). No exclamation marks. Errors say what happened + what to do.
 
### 8.2 Core strings (EN / HI — Hindi to be reviewed by a native speaker)
 
| ARB key | English | Hindi |
|---|---|---|
| `tabHome` | Home | होम |
| `tabFavorites` | Favourites | पसंदीदा |
| `tabSettings` | Settings | सेटिंग्स |
| `onboardingTitle` | Weather for where you are | जहाँ आप हैं, वहाँ का मौसम |
| `onboardingUseLocation` | Use my location | मेरी लोकेशन इस्तेमाल करें |
| `onboardingSearchInstead` | Search a city instead | इसके बजाय शहर खोजें |
| `feelsLike` | Feels like {temp} | महसूस होता है {temp} |
| `highLow` | H {high} · L {low} | अधिकतम {high} · न्यूनतम {low} |
| `next24Hours` | Next 24 hours | अगले 24 घंटे |
| `fiveDayForecast` | 5-day forecast | 5 दिन का पूर्वानुमान |
| `details` | Details | विवरण |
| `humidity` | Humidity | नमी |
| `wind` | Wind | हवा |
| `pressure` | Pressure | दबाव |
| `visibility` | Visibility | दृश्यता |
| `cloudCover` | Cloud cover | बादल |
| `sunrise` / `sunset` | Sunrise / Sunset | सूर्योदय / सूर्यास्त |
| `airQuality` | Air quality | वायु गुणवत्ता |
| `now` / `today` | Now / Today | अभी / आज |
| `updatedAgo` | Updated {minutes} min ago | {minutes} मिनट पहले अपडेट हुआ |
| `offlineBanner` | You're offline · Showing saved weather | आप ऑफ़लाइन हैं · सहेजा गया मौसम दिख रहा है |
| `retry` | Retry | फिर कोशिश करें |
| `searchHint` | Search for a city | शहर खोजें |
| `recentSearches` | Recent searches | हाल की खोजें |
| `clearAll` | Clear all | सब हटाएँ |
| `favoritesCount` | {count} of {max} | {max} में से {count} |
| `addToFavorites` | Add to favourites | पसंदीदा में जोड़ें |
| `removeFromFavorites` | Remove from favourites | पसंदीदा से हटाएँ |
| `favoritesLimitReached` | You can save up to {max} cities | आप ज़्यादा से ज़्यादा {max} शहर सहेज सकते हैं |
| `cityRemoved` | {city} removed | {city} हटाया गया |
| `undo` | Undo | वापस लें |
| `units` / `theme` / `language` | Units / Theme / Language | इकाइयाँ / थीम / भाषा |
| `homeCity` | Home city | मुख्य शहर |
 
The full key list, with a description per key, is `lib/core/l10n/arb/app_en.arb`; §8.3 copy uses `error<Failure>Title` / `error<Failure>Body` keys (`errorGeneric*` for `ServerFailure`, `UnknownFailure` and `CacheFailure`).

Condition labels (D3) come from ARB keys per OpenWeather code group: `condClear`, `condPartlyCloudy`, `condCloudy`, `condDrizzle`, `condRain`, `condHeavyRain`, `condThunderstorm`, `condSnow`, `condMist`, `condHaze`, `condFog`, `condDust`, `condSmoke`.
 
### 8.3 Failure → copy
 
| Failure | Title | Body | Action |
|---|---|---|---|
| `NetworkFailure` (no cache) | You're offline | Connect to the internet to load the forecast. | Retry |
| `UnauthorizedFailure` | Weather service unavailable | We couldn't connect to the weather service. Please try again later. *(dev: "401 — check OPENWEATHER_API_KEY in env/dev.json")* | Retry |
| `NotFoundFailure` | City not found | We couldn't find weather for this place. | Search again |
| `RateLimitFailure` | Too many requests | Please wait a minute and try again. | Retry |
| `ServerFailure` / `UnknownFailure` / `CacheFailure` | Something went wrong | We couldn't load the weather. Please try again. | Retry |
| `LocationPermissionDeniedFailure` | Location access needed | Allow location to see weather where you are, or search for a city. | Allow location · Search a city |
| `LocationServiceDisabledFailure` | Location services are off | Turn on location to see weather where you are. | Turn on location · Search a city |
| `LocationPermanentlyDeniedFailure` | Location access is off | Allow location for Weather in Settings, or search for a city. | Open settings · Search a city |
 
### 8.4 Formatting
- Temperature: rounded integer + "°" (unit symbol shown only in the hero: "28°C"). Imperial converts in presentation (`UnitFormatter`).
- Wind: metric `km/h` (API m/s × 3.6), imperial `mph`. Pressure: `hPa` (metric) / `inHg` (imperial, 2 decimals). Visibility: `km` / `mi` (1 decimal under 10).
- Times in **city local time** (D4), `HH:mm` for `en_IN`/`hi`, locale-aware via `intl`. Days: "Today", then short weekday ("Tue") in lists, full weekday in Day detail.
---
 

`FailureContext.search` (used by Search) swaps two things only: the generic body becomes "We couldn't search right now. Please try again." and the network row becomes "Can't search while offline" / "Your recent cities still open with their saved weather." Every other row is unchanged.

## 9. Golden checklist (alchemist)
 
Each in light + dark, phone (390×844) + tablet (1194×834) where relevant, text scale 1.0 + 2.0 for the starred ones:
`WeatherHeroCard`* (clear-day, clear-night, rain, thunder, atmosphere), `HourlyTile`, `DailyForecastRow`*, `DetailTile`, `AirQualityCard` (AQI 1, 3, 5), `FavoriteCityTile`*, `AppErrorView`, `EmptyStateView`, `OfflineBanner`, `OptionSheet`, `SettingsTile`.
 
---
 
## 10. Do / Don't
 
| Do | Don't |
|---|---|
| Read colours via `context.colors` / `Theme.of(context).colorScheme` | Write `Color(0xFF…)` in a widget |
| Use `AppSpacing.s4` | Write `EdgeInsets.all(16)` |
| Put condition colour only in the hero, Day summary and icon wells | Tint whole screens, nav bars or app bars by weather |
| Use solid fills | Use gradients, blur/glass, photo backgrounds |
| Pair every colour signal with text (AQI label, stale label) | Rely on colour alone |
| Skeletons that mirror the real layout | Spinners in the middle of a blank screen |
| Sentence case | Title Case Or ALL CAPS (except EN overline) |
 
---
 
## 11. Changelog
- **v1 (2026-11-30):** initial Atmos foundations, components and all v1 screens.
- **v1.1 (2026-12-01):** Phase 2 design foundation implemented. Added the `rain` token to §3.1 (it was already on the canvas and in §5.2) and darkened light `rain` from `#2F78B5` to `#26699F` so the caption on the current hourly tile (`primary-container`) passes 4.5:1, `AppShadows` and `context.shadows`, the extra ColorScheme slots in §4.2, and the real §4.1 file list.
- **v1.2 (2026-12-02):** Bottom navigation bar confirmed at 72 (canvas and design system updated from 80 to match; snackbars above it sit 16 px higher at 88). Canvas and design-system `rain` updated to `#26699F`. Artboard count corrected to 57, and §6.11 now lists every artboard.
 
- **v1.3 (2026-12-02):** Phase 2 l10n scaffold. `favoritesCount` takes the limit as a `{max}` placeholder instead of a literal 10, so D6 has one source. §8.2 points to `app_en.arb` for the full key list and names the §8.3 keys.

- **v1.4 (2026-12-02):** Phase 2 shared widgets. §8.3 gains the `LocationPermissionDeniedFailure` row (new key `allowLocation`) and puts `CacheFailure` on the generic row. §5.1 states what was built: the error and empty layout uses the design system's measurements (56 icon in a 120 circle, max width 320), `AppErrorView` reports an `ErrorAction`, `AppLoader` reads "Loading" to screen readers, and the snackbar helper replaces rather than queues. §3.9 lists the snackbar display times.

- **v1.5 (2026-12-03):** F2 onboarding. §6.2: the loading state covers the location-services check and the permission dialog (no GPS fix); the sheet body uses the §8.3 copy; the sheet icon well is 72 with a 36 icon. §5.1: `AppErrorView`'s copy now comes from `FailureCopy`, which the onboarding sheet shares. §5.3 and §6.7: in pick mode, Search returns the picked `City` and the caller saves it as the home city.

- **v1.6 (2026-12-03):** F3 Home. §5.1 adds `LocationAccessSheet` (moved to core) and `EmptyStateView.isPrimaryLoading`. §5.2: `WeatherView` inputs, the hero's stale pill (a `surface` pill with `warning` text), its date format and large-text layout, and the "Now" hourly tile coming from current weather. §8.2: the F3 strings are in `app_en.arb` and `app_hi.arb`; the Hindi drafts need native review.

- **v1.7 (2026-12-03):** F4 City weather. §5.1: `AppIconButton` gains an optional icon `color`. §5.2: `WeatherView.onHeroVisibilityChanged`, the shared `WeatherStateView`, and `FavoriteStarButton` details (`ink-faint` at the limit, merged `toggled` semantics, bounce to 1.2). §6.5: when the title shows. §8.2: `addToFavorites`, `removeFromFavorites` and `favoritesLimitReached` (`{max}`) are in `app_en.arb` and `app_hi.arb`; the Hindi drafts need native review.
- **v1.8 (2026-12-03):** F5 Day detail. §5.2: `DayDetailSlotTile` chips and layouts (the one-line layout also needs a card at least 560 × text scale wide), `DaySummaryHeader` details. §6.6: "Today" title, app bar grows with text scale, summary only for an empty day, one centred column on medium and expanded. §7: Day summary and Day slot labels. §8.2: `everyThreeHours`, `daySummarySemanticLabel` and `daySlotSemanticLabel` are in `app_en.arb` and `app_hi.arb`; the Hindi drafts need native review. The artboards (`DayDetail`, `DayDetailToday`, `DayDetailTablet`) were not compared.
- **v1.9 (2026-12-03):** F6 Search. §5.3: `CitySearchField` (64 row, `onBack`), `CityResultTile` (prefix 700 / rest 400, ISO code, chip, min height 64), `RecentSearchTile` (no trailing icon), the new `SearchOfflineNotice`, the pick-mode header copy, and the error state using `AppErrorView` in the search context with no compact variant. §6.7: offline state, one centred 640 column, clear-failure snackbar. §8.2: 14 new keys are in `app_en.arb` and `app_hi.arb`; the Hindi drafts need native review. §8.3: `FailureContext.search`. The artboards were read from the canvas by the spec author, not compared as PNGs.
- **v1.10 (2026-12-03):** F7 Favourites. §3.4: new `temp-tile` style (Anek 28/32, `AppTextStyles.tempTile`); `temp-lg` no longer names the favourite tile. §5.4: tile padding, the five statuses and their lines, the header's limit icon and large-text wrap, the merged semantics. §6.8: the app bar search action and the open-time refresh rule. §8.2: the F7 strings are in `app_en.arb` and `app_hi.arb` (including `favoriteTileStatusSemanticLabel`); the Hindi drafts need native review. The dark artboards (`FavoritesDark`, `FavoritesInteractDark`) were not compared.
- **v1.11 (2026-12-04):** F8 Settings. §5.5: `SettingsTile` and `SettingsSection` details (value in the title row, under the label from 1.6, no chevron on informational and dev-action rows, the `badge`), and the sheet copy. §5.6: the log colour map and the monospace text theme. §6.9, §6.10: no app bar, centred 640 column, reduce motion skips the theme fade, no `/dev/logs` guard. §8.2: the F8 strings are in `app_en.arb` and `app_hi.arb` (including `settingsValueSemanticLabel`); the Hindi drafts need native review. The `ThemeSheetDark` artboard was not compared.
- **v1.12 (2026-12-04):** F9 Cross-cutting. §5.1 `OfflineBanner` is shown app-wide by `OfflineBannerHost`. §4.3 and §7: the 2 dp `primary` focus ring on button themes, `focusColor`, and what traversal order means. The accessibility audit lives in `test/a11y/` (tap targets, labels, contrast per screen state, light and dark, phone and tablet). The offline and tablet artboards were not compared (the images are not in the repo). No new strings; the Hindi `offlineBanner` still needs native review.

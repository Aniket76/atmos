# Spec F5-day-detail: Day detail (pushed)

> Source: project-overview.md §1, §4 F5 (+ F3, F4 where they push it), §5, §6 (flow 4), §7 (D2–D5), §8, §10, §13, §14, §15 (Phase 5) · DESIGN.md §3.1, §3.2, §3.4–§3.6, §3.8, §3.10, §5.1 (`SectionHeader`), §5.2 (`DayDetailSlotTile`, `DaySummaryHeader`), §6.6, §6.11, §7, §8.2–§8.4, §9 · CLAUDE.md "Routing", "UI rules", "Accessibility & localization", "Testing" · Specs F3-home.md, F4-city-weather.md (and their plans) · Status: draft · Written: 2026-12-03

## 1. Goal

Day detail shows one forecast day in 3-hour steps. A condition-tinted summary at the top gives the day name, date, icon, high and low, and the main condition. Below it, a card lists every 3-hour slot with its time, condition, temperature, chance of rain, wind and humidity. The user gets here by tapping a row in the 5-day list on Home or City weather. The page gets the day as a typed `DailyForecast` route argument, so it opens instantly with no network call, no cache read and no Bloc. In the template, F5 demonstrates the §1 pattern **"Route guards and typed route arguments"** (the Day detail half): an auto_route page that takes **typed, non-serializable entity arguments**. It is also the reference for a **pure presentation screen**: entities in, tokens and ARB out, with units (D2), language (D3) and city-local time (D4) handled in presentation only.

## 2. Scope

**In:**
- Replace the F3 placeholder `DayDetailPage` (`features/weather/presentation/pages/day_detail_page.dart`) with the real screen at the existing route `/city/day`. The constructor stays `DayDetailPage({required DailyForecast day, required City city, required Duration utcOffset, Key? key})` (Open question 1).
- New widgets in `features/weather/presentation/widgets/`: `DaySummaryHeader` and `DayDetailSlotTile` (DESIGN.md §5.2).
- `DateFormatter` additions in `core/utils/date_formatter.dart`: a full weekday and a day-and-month date, both for a city-local date (§6).
- New ARB keys (en + hi) in §10.
- All tests in §14, and the existing placeholder test rewritten.

**Out (deferred / not built):**
- Any data, domain or Bloc work. No new entity, use case, repository method, DTO, Drift change or SharedPreferences key. `DailyForecast`, `ForecastSlot` and `AggregateDailyForecast` (D5) stay as they are.
- Wind direction per slot. `ForecastSlot` has no `windDeg`, and DESIGN.md §5.2 asks only for speed (Open question 12).
- "Feels like", pressure, visibility, cloud cover or rain volume per slot. Neither F5 nor DESIGN.md asks for them.
- Swiping between days, or a link from Day detail to other days. Neither F5 nor DESIGN.md asks for it.
- A stale or offline marker on Day detail (Open question 7). `ConnectivityCubit` and the `OfflineBanner`: **Phase 8**.
- Deep links into `/city/day`. There are no deep links in v1 (§5).
- Tablet polish beyond §5's layout: **Phase 8**. New goldens beyond DESIGN.md §9 (Open question 11). Integration test and CI: **Phase 9**.

## 3. Dependencies

Already built and assumed (verified in `lib/` and `test/` on 2026-12-03):
- **Phase 2:** Atmos tokens and extensions (`context.colors.rain`, `context.conditions.of(...)`, `ConditionTint.onContainer` / `onContainerMuted`, `context.text`, `AppSpacing`, `AppRadius.borderXl` / `borderMd` / `borderSm`, `AppBreakpoints.windowSizeOf` / `pagePadding` / `maxContentWidth`), `cardTheme` (`radius-lg`, 1 dp border), `dividerTheme`, `appBarTheme` (`bg`, no scroll-under tint, `title-lg`), `SectionHeader` (`overline`, `header: true`), `WeatherIconMapper.iconFor(code:, isDay:)` + flutter_gen SVGs, l10n (`context.l10n`), `pumpApp` (`textScale`, `disableAnimations`) and `golden_frame` test helpers.
- **F1 / F3:** `AppSettingsCubit` provided above `MaterialApp.router` in `App` (state `AppSettings.units`), `Units` in `core/utils/units.dart`, `UnitFormatter({units, locale})` (`temperature`, `windSpeed`, `windUnit`, `percent`, `popPercent`), `DateFormatter` (`cityTime`, `time`, `weekdayShort`, `dayLabel`, `heroDate`), `ConditionLabel.of(code, l10n)` (D3), `ConditionTintMapper.keyFor(code:, isDay:)`.
- **F3:** entities `DailyForecast` (`date` = city-local midnight as UTC, `min`, `max`, `dominantCondition` with `isDay: true`, `slots` sorted by time, `isToday`, getter `pop`) and `ForecastSlot` (`time` UTC, `temp` °C, `condition` with `isDay` from `sys.pod`, `pop` 0–1, `windSpeed` m/s, `humidity` 0–100). `DailyForecastRow.minShownPopPercent` (10). `AppRouter` root route `AutoRoute(page: DayDetailRoute.page, path: '/city/day')` and the generated `DayDetailRoute({required DailyForecast day, required City city, required Duration utcOffset, Key? key})`. The placeholder `DayDetailPage` (`Scaffold(appBar: AppBar())`) and its test `day_detail_page_test.dart`. `test/app/router/app_router_test.dart` already checks `/city/day` with no guard.
- **F4:** `WeatherStateView._openDay` pushes `DayDetailRoute(day:, city: bundle.city, utcOffset: bundle.current.timezoneOffset)` from both Home and City weather. Both entry points work in the running app.
- **F2:** `City` (name, state?, country, lat, lon).

Missing from the codebase, and needed by F5:
- `DaySummaryHeader`, `DayDetailSlotTile`, the slot card, and the real page body.
- A full-weekday formatter and a day-and-month date formatter. `DateFormatter` has only `weekdayShort` and `heroDate`.
- ARB keys for the "Every 3 hours" header and the two merged semantics labels (§10).
- The artboard PNGs (`.claude/docs/design/screens/*.png`) are not in the repo (`.claude/docs/design/` doesn't exist). This spec was written from DESIGN.md §5.2, §6.6 and §6.11 (artboards `DayDetail`, `DayDetailToday`, `DayDetailTablet`). Check them on the canvas before building (Open question 2).

## 4. User stories and acceptance criteria

**US-1: Open a day.**
- AC-1.1 Given Home or City weather shows the 5-day list, when the user taps a row, then `DayDetailRoute(day:, city:, utcOffset:)` is pushed with the tapped `DailyForecast`, the bundle's `City` and `current.timezoneOffset` (already built in F4; regression-tested here).
- AC-1.2 Given the page is built, then it makes **no** network request, reads no cache, creates no Bloc and calls no `getIt`. It renders using only its arguments, `AppSettingsCubit` (units) and `context.l10n`.
- AC-1.3 The page draws its content on the first frame. There is no skeleton, spinner, error view or empty state (DESIGN.md §6.6).

**US-2: App bar.**
- AC-2.1 The app bar has a leading `BackButton` that pops with `context.router.maybePop()`, and a two-line title: the day name in `title-lg` (from `appBarTheme`) and the city name as a `caption` subtitle in `ink-muted`. Both are one line with an ellipsis.
- AC-2.2 The day name is the **full** weekday of `day.date` in the app locale ("Tuesday" / "मंगलवार"). When `day.isToday` is true it reads "Today" / "आज" (Open question 4).
- AC-2.3 The app bar uses `bg` with no scroll-under tint. The condition tint never reaches the app bar.

**US-3: Day summary.**
- AC-3.1 Below the app bar, `DaySummaryHeader` shows on a `radius-xl` container in the tint `context.conditions.of(ConditionTintMapper.keyFor(code: day.dominantCondition.code, isDay: true))`:
  - the day name (`headline`, the same text as AC-2.2),
  - the date (`body`, `onContainerMuted`), formatted as day and month for the locale ("December 3" / "3 दिसंबर", Open question 10),
  - the 64 dp icon `WeatherIconMapper.iconFor(code: day.dominantCondition.code, isDay: true)`,
  - "H 30° · L 20°" (`title-lg`) from the existing `highLow` key, using `day.max` / `day.min`,
  - the dominant condition label (`title`) from `ConditionLabel.of`.
  All text is `onContainer` / `onContainerMuted`, never `ink`.
- AC-3.2 The header uses solid fills only: no gradient, blur or image. It doesn't animate.

**US-4: Every 3 hours.**
- AC-4.1 Under the header, a `SectionHeader` reads "Every 3 hours". Under that, a card (`cardTheme`, `radius-lg`) holds one `DayDetailSlotTile` per entry in `day.slots`, in the given order, separated by `Divider(height: 1)`. That is up to 8 tiles; partial days show fewer.
- AC-4.2 Each tile shows:
  - the slot time `HH:mm` in **city local time**, `DateFormatter.time(slot.time, utcOffset, locale)` (D4),
  - a 32 dp icon from `WeatherIconMapper.iconFor(code: slot.condition.code, isDay: slot.condition.isDay)`, so night slots get night icons,
  - the condition label (`body`),
  - the temperature (`title-lg`, "27°", no unit symbol, DESIGN.md §8.4),
  - the chance of rain (`UnitFormatter.popPercent`) with a drop icon, in `context.colors.rain`,
  - the wind speed with its unit (`windSpeed` + `windUnit`: "12 km/h" / "7 mph"),
  - the humidity ("60%").
  Numbers use tabular figures.
- AC-4.3 The chance of rain is shown on every tile, including 0 % (Open question 8).
- AC-4.4 Given `day.slots` is empty, then the section header and card are not drawn. Only the summary shows (Open question 14).

**US-5: Units, language and time zone.**
- AC-5.1 Temperatures and wind follow `AppSettingsCubit.state.units`. Metric shows °C values and km/h; imperial shows °F values and mph. Changing units while the page is open re-renders it and makes no request (D2).
- AC-5.2 Changing the language while the page is open re-renders every label, weekday, date and condition and makes no request (D3).
- AC-5.3 Slot times and the day name never use the device time zone. For a city at +05:30, a slot at 00:30 UTC reads "06:00". For a city at −03:00, a slot at 03:00 UTC reads "00:00" (D4).

**US-6: Layout.**
- AC-6.1 Compact (< 600): single column, horizontal padding `pagePadding(compact)` (16), sections separated by `AppSpacing.s6`. Slot tiles use the **two-line** layout: line 1 = time, icon + condition, temperature; line 2 = rain, wind and humidity chips.
- AC-6.2 Medium and expanded (≥ 600): single column, max width `AppBreakpoints.maxContentWidth` (640), centred, padding from `pagePadding`. Slot tiles use the **one-line** layout (time, icon + condition, temperature, rain, wind, humidity in one row) while the text scale is below 1.6, and the two-line layout from 1.6 (Open questions 3, 15).
- AC-6.3 The page scrolls when its content is taller than the screen. Nothing overflows at text scale 2.0 on 390 × 844 or 320 × 568.
- AC-6.4 Light and dark themes use tokens only (no raw colours, sizes, radii or durations in widgets).

## 5. Screens and states

### Day detail `/city/day`
Artboards: `DayDetail` (3-hour breakdown), `DayDetailToday` (today), `DayDetailTablet` (tablet). Not checked (Open question 2).

`DayDetailPage({required DailyForecast day, required City city, required Duration utcOffset, Key? key})` (`@RoutePage`, `StatelessWidget`):
- `units = context.select<AppSettingsCubit, Units>((c) => c.state.units)`; `formatter = UnitFormatter(units: units, locale: l10n.localeName)`. These are app-wide settings, not a feature Bloc (Open question 17).
- `Scaffold` → `AppBar(leading: const BackButton(), title: _DayDetailTitle(dayName:, cityName: city.name))` → body `LayoutBuilder` → `CustomScrollView` (or `SingleChildScrollView`) with `SliverPadding(AppBreakpoints.pagePadding(sizeClass))`, centred at `maxContentWidth` on medium and expanded:
  1. `DaySummaryHeader(day:, units: formatter)`
  2. `SizedBox(height: AppSpacing.s6)`
  3. `SectionHeader(title: l10n.everyThreeHours)` (omitted when `day.slots` is empty)
  4. private `_SlotsCard`: `Card(clipBehavior: Clip.antiAlias)` → `Column` of `DayDetailSlotTile`s with `Divider(height: 1)` between them. This mirrors `DailyForecastList`.
  5. Bottom padding `AppSpacing.s6` (and the safe area).
- Private widget classes, not helper methods that return widgets (CLAUDE.md).

**States:**

| State | UI |
|---|---|
| Content (the only state) | Header + "Every 3 hours" + slot card |
| Content, `day.slots` empty | Header only (AC-4.4). `AggregateDailyForecast` never builds such a day, but the entity allows it |
| Loading / error / offline / stale / empty | **None.** The data arrives in memory as a typed argument (DESIGN.md §6.6). Open question 7 records the CLAUDE.md "every data view" rule |

**Layout per breakpoint** (`LayoutBuilder` + `AppBreakpoints.windowSizeOf(width)`, never `Platform`):

| Class | Column | Padding | Slot tile |
|---|---|---|---|
| Compact < 600 | full width | 16 | two-line |
| Medium 600–839 | max 640, centred | 24 | one-line (two-line at text scale ≥ 1.6) |
| Expanded ≥ 840 | max 640, centred | 32 | one-line (two-line at text scale ≥ 1.6) |

The route is a root route, so it covers the shell: no navigation rail (the F4 precedent for City weather, Search).

### `DaySummaryHeader` (`widgets/day_summary_header.dart`)
- `const` constructor. Inputs: `DailyForecast day`, `UnitFormatter units`. The day name comes from `DateFormatter.dayName` (§6), so the header and the app bar match.
- `Container` with `color: tint.container`, `borderRadius: AppRadius.borderXl`, padding `AppSpacing.s5` (the hero's padding).
- Row: a `Column` (day name `headlineSmall`, date `bodyMedium` in `onContainerMuted`, `AppSpacing.s2`, "H … · L …" `titleLarge`, condition `titleMedium`), and the 64 dp icon at the end (`static const double iconSize = 64`, `excludeFromSemantics: true`).
- At text scale ≥ 1.6 the icon moves below the text, like `WeatherHeroCard.iconBelowTextScale`. Day names in Hindi and large text wrap, never overflow.
- One merged semantics node: `Semantics(container: true, excludeSemantics: true, label: l10n.daySummarySemanticLabel(...))`.

### `DayDetailSlotTile` (`widgets/day_detail_slot_tile.dart`)
- `const` constructor. Inputs: `ForecastSlot slot`, `Duration utcOffset`, `UnitFormatter units`, `bool singleLine`. The page decides `singleLine` from width and text scale, so the tile stays layout-dumb.
- Named constants, as in `HourlyTile` / `DailyForecastRow`: `timeWidth = 56` (a **minimum** width; it grows with text scale), `iconSize = 32`, `chipIconSize = 16`, `minHeight = 56`.
- Padding: horizontal `AppSpacing.s4`, vertical `AppSpacing.s3`.
- **Two-line:** line 1 `Row`: time (`titleMedium`, tabular), `AppSpacing.s3`, icon, `AppSpacing.s2`, condition (`bodyMedium`, `Expanded`, wraps), temperature (`titleLarge`, tabular). Line 2 (`AppSpacing.s2` below, starting under the icon): a `Wrap(spacing: AppSpacing.s2, runSpacing: AppSpacing.s2)` of three chips, so at large text the chips wrap instead of overflowing.
- **One-line:** a single `Row`: time, icon, condition (`Expanded`), the three chips, temperature at the end.
- Chip (private `_MetricChip`): `surface-2` fill (`colorScheme.surfaceContainer`), `AppRadius.borderSm`, padding `AppSpacing.s2` horizontal / `AppSpacing.s1` vertical, a 16 dp icon + `bodySmall` (`caption`) text with tabular figures:
  - rain: `Icons.water_drop_rounded`, icon and text in `context.colors.rain` ("20%"),
  - wind: `Icons.air_rounded`, `ink-muted` icon, `ink` text ("12 km/h"),
  - humidity: `Icons.water_rounded`, `ink-muted` icon, `ink` text ("60%") (Open question 9).
- The chips are decorative to screen readers. The whole tile is one merged node: `Semantics(container: true, excludeSemantics: true, label: l10n.daySlotSemanticLabel(...))`. It isn't tappable, so it gets no button role.

## 6. Domain

**No domain changes.** No new entity, failure, use case or repository method. Domain coverage stays at 100 %.

Entities used read-only: `DailyForecast`, `ForecastSlot`, `WeatherCondition`, `ConditionGroup` (through the mappers), `City`.

**Pure presentation helpers (core, unit-tested):**
- `DateFormatter.weekdayLong(DateTime cityDate, String locale)` → `DateFormat.EEEE(locale).format(cityDate)`. `cityDate` is already city-local (UTC-flagged midnight), so no shift happens. Same contract as `weekdayShort`.
- `DateFormatter.dayName({required DateTime cityDate, required bool isToday, required AppLocalizations l10n})` → `isToday ? l10n.today : weekdayLong(cityDate, l10n.localeName)`. The full-weekday twin of `dayLabel`.
- `DateFormatter.dayMonth(DateTime cityDate, String locale)` → `DateFormat.MMMMd(locale).format(cityDate)` ("December 3"; Open question 10).
- Existing, reused: `DateFormatter.time` (D4 shift), `UnitFormatter.temperature` / `windSpeed` / `windUnit` / `percent` / `popPercent`, `ConditionLabel.of`, `ConditionTintMapper.keyFor`, `WeatherIconMapper.iconFor`.

Cases these must handle (tests in §14): `cityDate` as a UTC midnight never moves to another day, whatever the device zone; en and hi output; `isToday` → "Today" / "आज".

## 7. Data

**None.** No endpoint, DTO, mapper, data source, repository, Drift table or migration, SharedPreferences key or cache read. D1 and D7 don't apply. The page shows the slots exactly as the `DailyForecast` carried them when the user tapped the row.

## 8. State management

**No Bloc or Cubit** (project-overview §4 F5, §10; CLAUDE.md "Day detail … No network, no Bloc"). `DayDetailPage` is a `StatelessWidget`.

- It **reads** the app-wide `AppSettingsCubit` for `units` with `context.select`, so a units change rebuilds only what depends on it. It doesn't call or create the cubit (Open question 17).
- The language comes from `context.l10n`. `App` rebuilds `MaterialApp.router` when `AppSettingsCubit.locale` changes.
- There are no events, states, transformers or emission sequences to specify. Nothing to add to §10.

## 9. Navigation

- Route: the existing root `AutoRoute(page: DayDetailRoute.page, path: '/city/day')`. No change to `app_router.dart`. `app_router.gr.dart` changes only if the constructor changes (it doesn't, Open question 1). Run build_runner anyway to confirm no diff.
- **Arguments:** typed and non-serializable: `DailyForecast day` (the entity, as CLAUDE.md requires), `City city` (app bar subtitle) and `Duration utcOffset` (D4 slot times; `DailyForecast` doesn't carry it). The route can't be opened from a URL (no deep links in v1).
- **Entry points:** a 5-day row on Home or City weather, through `WeatherStateView._openDay` (built in F4).
- **Exit:** the back button → `context.router.maybePop()` (the default `BackButton` in an auto_route stack does this; the widget test checks it with a mock `StackRouter`). System back / swipe back does the same. No other navigation.
- No guard. Only `context.router`, never `Navigator.push`.

## 10. Copy and localization

Existing keys used: `today`, `highLow`, `degreesValue`, `percentValue`, `valueWithUnit`, `unitKmh`, `unitMph`, every `cond*` key (through `ConditionLabel`). The back button's tooltip comes from `MaterialLocalizations` (en, hi).

New keys (all **new**):

| Key | EN | HI |
|---|---|---|
| `everyThreeHours` | Every 3 hours | हर 3 घंटे *(needs native review)* |
| `daySummarySemanticLabel` | {day}, {date}, {condition}, high {high}, low {low} | {day}, {date}, {condition}, अधिकतम {high}, न्यूनतम {low} *(needs native review)* |
| `daySlotSemanticLabel` | `{time}, {temp} degrees, {condition}, {rain} percent chance of rain, wind {speed} {units, select, imperial{miles per hour} other{kilometres per hour}}, humidity {humidity} percent` | `{time}, {temp} डिग्री, {condition}, बारिश की संभावना {rain} प्रतिशत, हवा {speed} {units, select, imperial{मील प्रति घंटा} other{किलोमीटर प्रति घंटा}}, नमी {humidity} प्रतिशत` *(needs native review)* |

- Placeholders: `daySummarySemanticLabel` all `String` (`high` / `low` are the formatted numbers without "°", like `dailySemanticLabel`; `condition` lower-cased like the hero). `daySlotSemanticLabel`: `time`, `temp`, `condition`, `speed`, `units` (`String`, "metric" / "imperial", like `windSemanticLabel`); `rain`, `humidity` (`int`).
- Each key gets an `@key` description with placeholder examples in `app_en.arb`. `arb_test.dart` must pass. Run `flutter gen-l10n` and commit the generated files.
- `everyThreeHours` is rendered by `SectionHeader` as an `overline` (upper case in English only). The Hindi is written in sentence form (DESIGN.md §3.4).
- Formatting (DESIGN.md §8.4): temperatures rounded with "°" and no unit symbol; wind km/h or mph; times `HH:mm` (`DateFormat.Hm(locale)`) in city time; full weekday in Day detail (§8.4 "full weekday in Day detail"); numbers through `NumberFormat` for the locale. Sentence case, no exclamation marks.
- City names are shown as returned (F3 Open question 20).

## 11. Accessibility

- **Merged labels** (new; DESIGN.md §7 has no Day detail entries, Open question 13):
  - Summary: "Tuesday, December 3, clear, high 30, low 20" (`daySummarySemanticLabel`, values in the chosen units).
  - Slot: "18:00, 27 degrees, partly cloudy, 20 percent chance of rain, wind 12 kilometres per hour, humidity 60 percent" (`daySlotSemanticLabel`). The rain part is always read, including 0 (AC-4.3).
- Weather SVGs and chip icons use `excludeFromSemantics: true`, because the merged labels carry the condition and values.
- `SectionHeader` gives "Every 3 hours" `header: true`. The app bar title is the route's name (Material `AppBar` semantics).
- **Tap targets:** the back button is 48 × 48 (Material). The page has no other tappable element.
- **Contrast:** header text `onContainer` (≥ 10:1) and `onContainerMuted` (≥ 4.5:1) on every tint (DESIGN.md §3.2). Rain text `context.colors.rain` on `surface-2` passes 4.5:1 in light and dark (§3.1). Chip text `ink` on `surface-2` and the `ink-muted` icons pass.
- **Text scale:** at 1.0, the layouts in §5. At 1.3 the tiles grow in height, and the time column grows past 56 rather than clipping. At 1.6 the header icon moves below the text, and medium/expanded slot tiles switch to two lines. At 2.0 the chips wrap onto extra rows, and app bar day and city stay one line with an ellipsis. No overflow at 390 × 844 or 320 × 568 (artboard-level check: none listed; follows DESIGN.md §7).
- **Reduce motion:** the page has no animation of its own. The page transition is the router default. Nothing to gate on `disableAnimations`, but the widget tests run with it on as well.
- **Traversal order:** back → app bar title → summary → "Every 3 hours" → slot 1 … slot n.

## 12. Decisions that apply

- **D2:** values arrive metric. `UnitFormatter` converts temperature and wind for display. A units change re-renders and fetches nothing (there is nothing to fetch).
- **D3:** condition labels from `ConditionLabel` (ARB). Weekday and date from `intl` for the app locale. No `lang`.
- **D4:** slot times through `DateFormatter.time(slot.time, utcOffset, locale)`, the only place the offset shift happens. `day.date` is already city-local, so `weekdayLong` / `dayMonth` format it unshifted. Never `toLocal()`.
- **D5:** the day and its slots come from `AggregateDailyForecast` upstream. F5 doesn't re-aggregate, re-sort or filter.
- **D1, D6, D7:** not applicable (no data access, no favourites).
- **CLAUDE.md "Routing":** "Day detail receives a `DailyForecast` entity as a typed, non-serializable argument. No network, no Bloc." Use `context.router` only.
- **"Widgets: `const` constructors, no business logic, take entities or plain values; private widget classes, not widget-returning helpers."**
- **"No raw values in widgets":** sizes as named `static const`s on the widget (the F3 pattern) or tokens. Colours from `context.colors`, `colorScheme` and `context.conditions`.
- **"Condition tint only in the hero, Day summary header, favourite icon wells, onboarding illustration":** `DaySummaryHeader` is the only tinted surface here. Solid fill.
- **"Use tabular figures for numbers in lists"**; **"Weather icons via `WeatherIconMapper` and flutter_gen"**; **"Layout branches on width, never on `Platform`"**.
- **"All user-facing strings in ARB, both languages in the same change"**, including the semantics labels.
- **"Don't change public contracts mid-phase without flagging":** the `DayDetailRoute` contract stays as F3 built it (Open question 1).

## 13. Edge cases and errors

**Failure → UI:** none. F5 has no `Result`, no `Failure` and no `FailureCopy` use. DESIGN.md §8.3 doesn't apply.

**Odd inputs and situations:**

| Case | Behaviour |
|---|---|
| Today, late evening (1–2 slots left) | Header "Today"; card lists only those slots |
| Last forecast day is partial (e.g. 3 slots) | Card lists 3 tiles; H/L from those slots (aggregator) |
| Today opened from a stale cached bundle | The slots the entity carries are shown, including any already in the past. No clock is read (Open question 6) |
| Day crossed midnight since the bundle was built (`isToday` out of date) | The entity is trusted: the page may say "Today" for what is now yesterday. Going back to the weather view and refreshing fixes it (Open question 6) |
| Half-hour or quarter-hour offset (+05:30, +05:45, −03:30) | Slot times shift by the exact `Duration` ("05:30", "08:30", …) |
| Slot at local midnight | Belongs to this day (aggregator rule 1); shows "00:00" as the first tile |
| DST change inside the 5-day window | Times use the one `utcOffset` of the bundle, so slots after the change are an hour off. This is a v1 limitation of OpenWeather's single `timezone` value (Open question 16) |
| Night slots | Night icons (`slot.condition.isDay == false`). The header always uses the day icon (`dominantCondition.isDay == true`) |
| `pop` 0 | Rain chip shows "0%" (AC-4.3) |
| `pop` 1 | "100%" |
| Temperature −0.4 °C | "0°", never "-0°" (`UnitFormatter`) |
| Wind 0 m/s | "0 km/h" |
| `day.slots` empty | Summary only, no section header or card (AC-4.4) |
| `min == max` | "H 20° · L 20°" |
| Very long city name in the subtitle | One line, ellipsis |
| Long Hindi weekday / large text in the header | Wraps; icon moves below at ≥ 1.6 |
| Units or language switched in another route, then back | Re-rendered from `AppSettingsCubit` / l10n |
| Rotation / resize across breakpoints | Re-layout by width; one-line vs two-line tiles recomputed |
| Pushed twice quickly (double tap on a row) | Two pages stacked. This is the existing F3/F4 behaviour of `_openDay`; F5 doesn't change it |
| Opened by URL `/city/day` | Not supported in v1 (non-serializable args, no deep links) |

## 14. Testing requirements

**Unit, core**
- `DateFormatter.weekdayLong`: en "Tuesday" and hi "मंगलवार" for `DateTime.utc(2026, 12, 1)`; a UTC-midnight date is never shifted (also when the test sets a non-UTC `TZ`, or checked by asserting the input is used as-is).
- `DateFormatter.dayName`: `isToday: true` → "Today" / "आज"; false → the full weekday.
- `DateFormatter.dayMonth`: en "December 3", hi "3 दिसंबर".

**Unit, domain / data / Bloc:** none new. Domain stays 100 %, data and Bloc ≥ 90 %. All existing tests stay green.

**Widget**
- `DaySummaryHeader`: day name, date, "H 30° · L 20°", condition label, 64 dp icon; the container colour equals `context.conditions.of(ConditionTintMapper.keyFor(...))` for clear (clearDay, not clearNight), rain and thunder; text colour is `onContainer`; imperial shows °F values; Hindi labels; "Today" when `isToday`; the merged label exactly as §11 with descendants excluded; at text scale 1.6 the icon is below the text; text scale 2.0 at 320 wide has no overflow; dark theme.
- `DayDetailSlotTile`: time in city time for +05:30 and −03:00 offsets; night icon for `isDay: false`; condition label; temperature metric vs imperial; rain chip always shown (0 %, 20 %, 100 %) in `colors.rain`; wind "12 km/h" vs "7 mph"; humidity "60%"; `singleLine: true` puts everything in one `Row`, `false` uses two lines with a `Wrap` of chips; the merged label exactly as §11 (metric and imperial, en and hi); text scale 2.0 at 320 wide with `singleLine: false` has no overflow; the time column grows rather than clips at 2.0.
- `DayDetailPage` (pumped through `pumpApp` with only `BlocProvider<AppSettingsCubit>` and a mock `StackRouter`, with `getIt` reset and **nothing registered**, which proves AC-1.2):
  - the app bar shows the full weekday and the city subtitle; "Today" for today;
  - the back button calls `router.maybePop()`;
  - the summary, the "Every 3 hours" header and exactly `day.slots.length` tiles in order, with `length − 1` dividers;
  - empty `slots` → no section header, no card;
  - switching `AppSettingsCubit` units from metric to imperial re-renders the °F values (no other dependency is touched);
  - widths 390 (two-line tiles), 700 and 1194 (one-line tiles, content ≤ 640 wide and centred); medium at text scale 1.6 → two-line tiles;
  - text scale 2.0 on 390 × 844 and 320 × 568: no overflow, scrolls to the last tile;
  - light and dark; `disableAnimations: true`;
  - traversal/semantics: the summary and each tile expose their single merged label.
- Replace both tests in `day_detail_page_test.dart` ("builds", "keeps the day, city and offset it was given") with the above. Keep a check that the page holds the arguments it was given.
- Router: `app_router_test.dart` still resolves `DayDetailRoute` at `/city/day` with no guard (no change expected). Home and City weather page tests that push `DayDetailRoute` stay green (AC-1.1).
- `arb_test.dart`: the three new keys exist in en and hi, with descriptions and placeholders.

**Golden (alchemist, DESIGN.md §9):** none of the §9 entries is a Day detail component, so F5 adds no golden by default (Open question 11). Existing goldens must not change; no `--update-goldens`.

**Integration:** none. The Phase 9 flow (§14) doesn't include Day detail.

**Coverage:** domain 100 %, data and Bloc/Cubit ≥ 90 %, overall ≥ 80 % (`very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`). The new widgets and `DateFormatter` methods should be fully covered by the tests above.

## 15. Definition of done

- [x] AC-1.1–1.3: opened from a 5-day row on Home and City weather with typed args; no network, cache, Bloc or `getIt`; content on the first frame
- [x] AC-2.1–2.3: back button with `context.router`, full weekday (or "Today") + city subtitle, neutral app bar
- [x] AC-3.1–3.2: `DaySummaryHeader` with tint, day name, date, 64 icon, H/L, condition; solid fill, no animation
- [x] AC-4.1–4.4: "Every 3 hours" card with one `DayDetailSlotTile` per slot and dividers; time, icon, condition, temperature, rain (always), wind, humidity; empty slots hide the card
- [x] AC-5.1–5.3: units and language switch live with no request; city-local times (D4)
- [x] AC-6.1–6.4: compact two-line, medium/expanded one-line centred at 640 (two-line at ≥ 1.6), scrolls, no overflow at 2.0, tokens only in light and dark
- [x] `DateFormatter.weekdayLong`, `dayName`, `dayMonth` added with unit tests
- [x] ARB: 3 new keys in en + hi (Hindi flagged for review), `flutter gen-l10n` run, generated files committed
- [x] Placeholder doc comment on `DayDetailPage` replaced with the real one; `DayDetailRoute` contract unchanged
- [x] Existing goldens unchanged; no domain, data, Drift or router-config change
- [x] `dart run build_runner build --delete-conflicting-outputs` produces no diff
- [x] `dart format --set-exit-if-changed lib test integration_test` passes
- [x] `flutter analyze`: 0 issues
- [x] `very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random` passes; domain 100 %, data and Bloc/Cubit ≥ 90 %
- [x] `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json` builds
- [ ] Manual device check: Home → tap a day → Day detail (today and a later day), switch units and language in Settings, back; on a tablet emulator at expanded width
- [x] `project-overview.md` §4 F5 / §5 (route args are `day`, `city`, `utcOffset`) and `DESIGN.md` (§7 Day detail labels, §8.2 new keys, §6.6 any accepted default below, changelog entry) updated for what the user approves

## 16. Open questions

No blocking questions. Every item below has a default that lets the build go ahead.

1. **[non-blocking] Route contract.** project-overview §4 F5 and CLAUDE.md say Day detail "receives the `DailyForecast` entity as a typed route argument". F3 built `DayDetailRoute(day:, city:, utcOffset:)` and said F5 may revise it: `city` is for the subtitle (DESIGN.md §6.6) and `utcOffset` is for city-local slot times (D4), which `DailyForecast` doesn't carry. *Default:* keep the three arguments unchanged (no `.gr.dart` change, F4's `_openDay` untouched) and update the overview's wording. *Alternative:* add `utcOffset` (and perhaps `City`) to `DailyForecast`, which changes a domain entity, the aggregator and its tests.
2. **[non-blocking] Artboards not checked.** `.claude/docs/design/screens/` doesn't exist, and the canvas wasn't opened. This spec follows DESIGN.md §5.2 and §6.6. *Default:* DESIGN.md wins. Before building, compare `DayDetail`, `DayDetailToday` and `DayDetailTablet` for: the chip look (Q9), the tablet layout (Q3), the today title (Q4), the date format (Q10), and whether the rain chip hides under 10 % (Q8). Flag any difference.
3. **[non-blocking] Medium and expanded layout.** DESIGN.md §3.10 defines layouts for the weather view, not Day detail, and `DayDetailTablet` wasn't checked. *Default:* a single column centred at `maxContentWidth` (640) on medium and expanded, with one-line slot tiles. *Alternative:* two panes on expanded (summary left 5/12, slots right 7/12), mirroring `WeatherView`.
4. **[non-blocking] Title for today.** DESIGN.md §6.6 shows "Tuesday", and §8.4 says lists use "Today". The artboard `DayDetailToday` exists but wasn't checked. *Default:* "Today" in both the app bar and the header when `day.isToday`, with the date line giving the calendar date. *Alternative:* always the full weekday.
5. **[non-blocking] The day name appears twice.** DESIGN.md puts the day name in the app bar title and as the header's `headline`. *Default:* follow DESIGN.md (both, always visible; no collapsing title like F4). Screen readers hear it twice (title, then summary label). *Alternative:* drop it from the header, or collapse the app bar title until the header scrolls away (the F4 pattern).
6. **[non-blocking] Past slots and an outdated "today".** The aggregator keeps every slot of the local today, and the bundle can be hours old (D1 cache), so today's card may list times already passed, and `isToday` may be out of date after midnight. Day detail has no clock and no Bloc. *Default:* show the entity as given. *Alternative:* pass `now` as another route argument and hide or dim past slots, which adds to the route contract.
7. **[non-blocking] Designed states vs DESIGN.md §6.6.** CLAUDE.md says every data view has loading, content, stale, offline, empty and error states. DESIGN.md §6.6 says Day detail has no loading or error states, because the data is in memory. Stale and offline aren't mentioned. *Default:* content only, no stale or offline marker (the page has no `fetchedAt`). *Alternative:* pass `isStale` / `fetchedAt` and show the stale pill under the header.
8. **[non-blocking] Rain chance under 10 %.** The hourly tile and daily row hide rain under 10 % (`DailyForecastRow.minShownPopPercent`). DESIGN.md §5.2 lists "rain % with drop icon" for every slot tile. *Default:* always show it in Day detail, so the chip row has a fixed shape and the breakdown is complete. *Alternative:* reuse the 10 % rule and drop the chip.
9. **[non-blocking] Chip styling and icons.** DESIGN.md §5.2 says "chips" without a spec. *Default:* `surface-2` fill, `radius-sm`, `space-2` × `space-1` padding, 16 dp icon + `caption` text (from §3.1, §3.5 and §3.6 "chips"). Icons: rain `water_drop_rounded` in `rain` (DESIGN.md "drop icon"), wind `air_rounded` (as in the details grid), humidity `water_rounded`. The details grid already uses `water_drop_rounded` for **humidity**, so the same drop means different things on two screens. *Alternative:* humidity keeps `water_drop_rounded` and rain uses `umbrella_rounded` (contradicts "drop icon").
10. **[non-blocking] Date format in the header.** DESIGN.md says "date `body`" without a pattern. *Default:* `DateFormat.MMMMd` ("December 3" / "3 दिसंबर"), since the weekday is already the headline. *Alternative:* `MMMEd` like the hero ("Tue, Dec 3"), which repeats the weekday.
11. **[non-blocking] Goldens.** DESIGN.md §9 lists no Day detail component. `DaySummaryHeader` is a tinted surface like the hero, which is goldened. *Default:* no new goldens (F4 precedent); widget tests cover the states. *Alternative:* add `DaySummaryHeader` (clear, rain, thunder) and `DayDetailSlotTile` (one-line and two-line) goldens, light + dark, text scale 1.0 + 2.0, and add them to §9.
12. **[non-blocking] Wind direction.** The forecast API returns `wind.deg` per slot, but `ForecastSlot` doesn't keep it, and DESIGN.md §5.2 asks only for "wind km/h". *Default:* speed only. *Alternative:* add `windDeg` to `ForecastSlot` (entity, DTO mapper, cache payload already has it) and show the compass label.
13. **[non-blocking] Semantics labels not in DESIGN.md §7.** §7 gives merged labels for the hero, hourly and daily, but not for the Day summary or slot tiles. *Default:* the two new merged labels in §10 / §11, in the same style as `heroSemanticLabel` and `hourlySemanticLabelWithRain`, and DESIGN.md §7 updated. *Alternative:* no merged labels (each text read separately), which goes against the §7 pattern.
14. **[non-blocking] A day with no slots.** `AggregateDailyForecast` never builds one, but `DailyForecast` allows it, and the page has no empty state. *Default:* show the summary only, without the section header or card. *Alternative:* assert non-empty in debug.
15. **[non-blocking] When slot tiles switch layout.** DESIGN.md §5.2 says "Phone: two-line layout" and doesn't define the wider layout or its text-scale behaviour. *Default:* two lines on compact; one line on medium and expanded below text scale 1.6; two lines from 1.6 everywhere.
16. **[non-blocking] DST inside the forecast window.** OpenWeather gives one `timezone` offset per response, so slots after a DST change in the next 5 days show times an hour off. *Default:* accept it in v1 (D4 is implemented as "use the API offset").
17. **[non-blocking] "No Bloc" and units.** F5 has "no Bloc", but D2 needs the user's units, which live in `AppSettingsCubit`. *Default:* the page reads the app-wide `AppSettingsCubit` with `context.select` (as `WeatherStateView` does). It creates no Bloc and calls no use case. *Alternative:* pass `Units` as another route argument, which wouldn't update live if units changed in between.
18. **[non-blocking] New Hindi strings.** The three §10 Hindi drafts need the user's native review in `app_hi.arb` before merge.

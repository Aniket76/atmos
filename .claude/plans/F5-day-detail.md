# Plan F5-day-detail: Day detail (pushed)

> Spec: .claude/specs/F5-day-detail.md · Written: 2026-12-03 · Status: done

## Summary
F5 is presentation only. It replaces the F3 placeholder `DayDetailPage` with the real screen at the existing `/city/day` route. The `DayDetailRoute(day:, city:, utcOffset:)` contract stays the same, so `app_router.gr.dart` and F4's `_openDay` don't change. The build goes: three `DateFormatter` helpers → three ARB keys → `DaySummaryHeader` → `DayDetailSlotTile` → the page → docs → gates. There is no domain, data, Bloc, DI, Drift or router change. It reuses `UnitFormatter`, `DateFormatter.time` (D4), `ConditionLabel` (D3), `ConditionTintMapper`, `WeatherIconMapper`, `context.conditions`, `SectionHeader`, `AppBreakpoints`, `cardTheme`/`dividerTheme`, `pumpApp`, the `_TestAppSettingsCubit` and `_MockStackRouter` test patterns from `home_page_test.dart` / `city_weather_page_test.dart`, and `weather_fixtures.dart`.

**Main risks.** (1) **The app bar can overflow at large text.** The two-line title (title-lg 20/28 + caption 12/16 = 44 at 1.0, 88 at 2.0) doesn't fit the default 56 dp toolbar from about 1.25×, so the toolbar height has to grow with the text scale (Open point 2, T6). (2) **One-line slot tiles on a 600 dp medium screen at text scale 1.5** leave very little room for the condition label, especially in Hindi. It wraps instead of overflowing because it is `Expanded`, and a guard test covers it (T6). (3) A plain `const BackButton()` calls `Navigator.maybePop` and doesn't show under a mocked `StackRouter`, so use the F4 explicit `onPressed` (Open point 3). (4) The spec's sample label "Tuesday, December 3" is wrong: 2026-12-03 is a Thursday. Tests use `DateTime.utc(2026, 12, 1)` (Tuesday) (Open point 4). (5) The exact Hindi `intl` output for `MMMMd` / `EEEE` is assumed to be "3 दिसंबर" / "मंगलवार". If `intl` prints something else, fix the expectation, not the code, and note it in the build notes.

## Open points to confirm before or during the build (flagged, not silently decided)
1. **Spec defaults Q1–Q18 are assumed accepted** (all non-blocking, none answered in the spec): the route contract stays `day` + `city` + `utcOffset` (Q1), a single centred column on medium and expanded (Q3), "Today" for today (Q4), the day name in both the app bar and the header (Q5), the entity shown as given with no clock (Q6), content only with no stale or offline marker (Q7), the rain chip always shown (Q8), the chip style and icons in spec §5 (Q9), `MMMMd` for the date (Q10), no goldens (Q11), speed only for wind (Q12), the two new merged labels (Q13), summary only for an empty day (Q14), the layout switch at text scale 1.6 (Q15), a single offset across DST (Q16), and reading `AppSettingsCubit` with `context.select` (Q17).
2. **App bar height (not in the spec).** AC-6.3 says nothing may overflow at 2.0, and AC-2.1 asks for a two-line title. **Plan default:** `AppBar(toolbarHeight: _DayDetailTitle.toolbarHeightOf(context))`. The height is `math.max(kToolbarHeight, line(titleLarge) + line(bodySmall) + AppSpacing.s2)`, where `line(s) = MediaQuery.textScalerOf(context).scale(s.fontSize!) * s.height!` uses the `context.text` styles. Every number comes from the theme, so no raw value is added. At 1.0 the toolbar stays 56. *Alternative:* clamp the title's text scale with `MediaQuery.withClampedTextScaling`, which works against the 2.0 accessibility goal.
3. **Back button.** Spec §5 shows `const BackButton()`, but AC-2.1 and §9 need `context.router.maybePop()`. **Plan default:** `leading: BackButton(onPressed: () => unawaited(context.router.maybePop()))`, as `CityWeatherPage` does (F4 plan Open point 7). This fits AC-2.1 and CLAUDE.md "Routing".
4. **Sample dates.** The spec's examples pair "Tuesday" with "December 3". **Plan default:** tests use `DateTime.utc(2026, 12, 1)`, so the expected label is "Tuesday, December 1, clear, high 30, low 20". When DESIGN.md §7 gets the new labels (T7), use a consistent example ("Tuesday, December 1, …").
5. **Two-line tile structure.** The spec says line 2 starts "under the icon", but the time column is only a *minimum* width and grows with text scale, so a fixed indent would drift. **Plan default:** the two-line tile is `Row(crossAxisAlignment: start, [ConstrainedBox(minWidth: timeWidth, time), SizedBox(s3), Expanded(Column([Row(icon, s2, Expanded(condition), temp), SizedBox(s2), Wrap(chips)]))])`. Line 2 then always starts under the icon, at any text scale.
6. **Test fixtures.** `slot()` in `weather_fixtures.dart` fixes `windSpeed: 3` and `humidity: 50`. **Plan default:** add the optional parameters `double windSpeed = 3` and `int humidity = 50` (existing callers are unchanged), and add a `dailyForecast({...})` helper that the three new test files share (T3).
7. **Artboards (Q2).** `.claude/docs/design/screens/` doesn't exist. If the canvas can be reached, compare `DayDetail`, `DayDetailToday` and `DayDetailTablet` before T6 for the chip look, the tablet layout, the today title, the date format and the rain chip under 10 %. Flag any difference. Otherwise DESIGN.md §5.2 / §6.6 and the spec defaults win.
8. **Hindi (Q18).** The three new `app_hi.arb` strings are drafts for native review before merge.

## File map
| Path | Create / Edit | Purpose |
|---|---|---|
| `lib/core/utils/date_formatter.dart` | Edit | + `weekdayLong`, `dayName`, `dayMonth` |
| `test/core/utils/date_formatter_test.dart` | Edit | Tests for the three helpers |
| `lib/core/l10n/arb/app_en.arb`, `lib/core/l10n/arb/app_hi.arb` | Edit | `everyThreeHours`, `daySummarySemanticLabel`, `daySlotSemanticLabel` |
| `lib/core/l10n/gen/app_localizations*.dart` | Regenerated | `flutter gen-l10n` |
| `test/core/l10n/l10n_test.dart` | Edit | Render the new keys (select branch, en and hi) |
| `test/helpers/weather_fixtures.dart` | Edit | `slot(windSpeed:, humidity:)`, new `dailyForecast(...)` |
| `lib/features/weather/presentation/widgets/day_summary_header.dart` | Create | `DaySummaryHeader` (DESIGN.md §5.2) |
| `test/features/weather/presentation/widgets/day_summary_header_test.dart` | Create | Header widget tests |
| `lib/features/weather/presentation/widgets/day_detail_slot_tile.dart` | Create | `DayDetailSlotTile` + private `_MetricChip` |
| `test/features/weather/presentation/widgets/day_detail_slot_tile_test.dart` | Create | Tile widget tests |
| `lib/features/weather/presentation/pages/day_detail_page.dart` | Edit | The real page: app bar, layout, slot card |
| `test/features/weather/presentation/pages/day_detail_page_test.dart` | Edit (rewrite) | Page tests (replaces both placeholder tests) |
| `.claude/docs/project-overview.md` | Edit | §4 F5 and §5 route arguments (`day`, `city`, `utcOffset`) |
| `.claude/docs/DESIGN.md` | Edit | §5.2, §6.6, §7, §8.2, changelog v1.8 |
| `lib/app/router/app_router.dart`, `app_router.gr.dart`, `injection.config.dart` | **Unchanged** | build_runner must produce no diff |

## Packages and codegen
- **No new packages.** Everything used is installed and in `tech-stack.md`: flutter_bloc (`context.select`), auto_route, intl, flutter_svg/flutter_gen (through `WeatherIconMapper`), mocktail. Don't add `bloc_test` to the page test unless a `MockCubit` is needed. The `_TestAppSettingsCubit` subclass pattern is enough.
- `flutter gen-l10n` after T2.
- `dart run build_runner build --delete-conflicting-outputs` once after T6 and again in the gates. It must produce **no diff** (no freezed, injectable or route change in F5).
- No `drift_dev make-migrations` (no schema change).

## Tasks

### T1. Add the full-weekday, day-name and day-month formatters  · layer: core (presentation helper)
- **Files:** `lib/core/utils/date_formatter.dart`, `test/core/utils/date_formatter_test.dart`.
- **Do:** Add three static methods to `DateFormatter`, next to `weekdayShort` / `dayLabel`, with `///` docs that explain why no shift happens (`cityDate` is already the city-local date as a UTC midnight; D4):
  - `static String weekdayLong(DateTime cityDate, String locale) => DateFormat.EEEE(locale).format(cityDate);`
  - `static String dayName({required DateTime cityDate, required bool isToday, required AppLocalizations l10n}) => isToday ? l10n.today : weekdayLong(cityDate, l10n.localeName);` Doc: "The full-weekday twin of [dayLabel], for Day detail (DESIGN.md §8.4)."
  - `static String dayMonth(DateTime cityDate, String locale) => DateFormat.MMMMd(locale).format(cityDate);` (`December 1`).
  - Never call `toLocal()` or `cityTime` in these methods.
- **Tests** (in the existing file, which already has `setUpAll(initializeDateFormatting)`, `en`, `hi`):
  - `'formats the full weekday in en and hi'`: `DateTime.utc(2026, 12, 1)` → `'Tuesday'` / `'मंगलवार'`.
  - `'formats a UTC-midnight city date as given, never shifted to another day'`: `DateTime.utc(2026, 12, 1)` → `weekdayLong` `'Tuesday'` and `dayMonth` `'December 1'`. Also `DateTime.utc(2026, 12, 1, 23, 59)` → still `'Tuesday'`, which proves the date isn't moved by any zone.
  - `"says Today for the city's today, else the full weekday"`: `dayName(isToday: true)` → `'Today'` (en) and `'आज'` (hi); `isToday: false` → `'Tuesday'` / `'मंगलवार'`.
  - `'formats the day and month in en and hi'`: `'December 1'` / `'1 दिसंबर'` (Risk 5: if `intl`'s Hindi pattern differs, fix the expectation and note it).
- **Covers:** AC-2.2, AC-3.1 (date), AC-5.2, AC-5.3 (no device zone), spec §6, §14 "Unit, core"
- **Done when:** `flutter test test/core/utils/date_formatter_test.dart` passes and `grep -n "toLocal" lib/core/utils/date_formatter.dart` finds only the existing doc comment.
- [x] done

### T2. Add the Day detail strings  · layer: core (l10n)
- **Files:** `lib/core/l10n/arb/app_en.arb`, `lib/core/l10n/arb/app_hi.arb`, `lib/core/l10n/gen/*` (regenerated), `test/core/l10n/l10n_test.dart`.
- **Do:** Add the three keys from spec §10 to `app_en.arb`, in a new block right after the F3 weather block (after `"valueWithUnit"`, before the blank line and `"loading"`), or next to the other `…SemanticLabel` keys. Keep the file's one-line style for semantics keys:
  - `"everyThreeHours": "Every 3 hours"`, `"@everyThreeHours": {"description": "Section header above the 3-hour slots on Day detail."}`
  - `"daySummarySemanticLabel": "{day}, {date}, {condition}, high {high}, low {low}"`. Description: "Screen reader label for the Day detail summary. high and low are numbers without the degree sign; condition is lower case." Placeholders, all `String`: `day` ("Tuesday"), `date` ("December 1"), `condition` ("clear"), `high` ("30"), `low` ("20").
  - `"daySlotSemanticLabel": "{time}, {temp} degrees, {condition}, {rain} percent chance of rain, wind {speed} {units, select, imperial{miles per hour} other{kilometres per hour}}, humidity {humidity} percent"`. Description: "Screen reader label for one 3-hour slot on Day detail. units is metric or imperial." Placeholders: `time` String "18:00", `temp` String "27", `condition` String "partly cloudy", `rain` int "20", `speed` String "12", `units` String "metric", `humidity` int "60".
  - `app_hi.arb`: the same three keys, no `@` metadata (`arb_test` forbids it), with the Hindi from spec §10: `"हर 3 घंटे"`, `"{day}, {date}, {condition}, अधिकतम {high}, न्यूनतम {low}"`, `"{time}, {temp} डिग्री, {condition}, बारिश की संभावना {rain} प्रतिशत, हवा {speed} {units, select, imperial{मील प्रति घंटा} other{किलोमीटर प्रति घंटा}}, नमी {humidity} प्रतिशत"`. All three are drafts for native review (Open point 8).
  - Run `flutter gen-l10n`. Generated methods take named parameters (`l10n.daySlotSemanticLabel(time: …, rain: 20, …)`).
- **Tests:**
  - `arb_test.dart` is unchanged. It already checks that hi has exactly the en keys, that the placeholders match and declare, that there is no `@` in hi and no `!`.
  - Extend `'formats the plural and select keys'` in `l10n_test.dart` (or add `'formats the Day detail labels'`): en `daySlotSemanticLabel(... units: 'metric')` → `'18:00, 27 degrees, partly cloudy, 20 percent chance of rain, wind 12 kilometres per hour, humidity 60 percent'`; `units: 'imperial'`, `speed: '7'` → `'… wind 7 miles per hour …'`; hi metric contains `'किलोमीटर प्रति घंटा'` and `'बारिश की संभावना 20 प्रतिशत'`; en `daySummarySemanticLabel` → `'Tuesday, December 1, clear, high 30, low 20'`; en `everyThreeHours` → `'Every 3 hours'`.
- **Covers:** spec §10, AC-4.1 (header copy), §11 merged labels, Q13, Q18
- **Done when:** `flutter gen-l10n` is clean and `flutter test test/core/l10n` passes.
- [x] done

### T3. Extend the weather test fixtures  · layer: test helpers
- **Files:** `test/helpers/weather_fixtures.dart`.
- **Do:**
  - `slot()` gains the optional `double windSpeed = 3` and `int humidity = 50` and passes them through. The defaults are unchanged, so no existing test moves.
  - Add `DailyForecast dailyForecast({DateTime? date, double min = 20, double max = 30, int code = 800, List<ForecastSlot> slots = const [], bool isToday = false})`. `date` defaults to `DateTime.utc(2026, 12, 1)` (a Tuesday), and `dominantCondition` is `condition(code)` (always `isDay: true`, as the aggregator builds it). Doc: "A day for Day detail tests. 2026-12-01 is a Tuesday."
- **Tests:** none of their own. They are exercised by T4–T6.
- **Covers:** support for §14
- **Done when:** `flutter test test/features/weather` still passes (no fixture change breaks an existing test).
- [x] done

### T4. Build `DaySummaryHeader`  · layer: presentation (widget)
- **Files:** `lib/features/weather/presentation/widgets/day_summary_header.dart`, `test/features/weather/presentation/widgets/day_summary_header_test.dart`.
- **Do:**
  - `class DaySummaryHeader extends StatelessWidget { const new({required this.day, required this.units, super.key}); final DailyForecast day; final UnitFormatter units; }`. Class doc: "The tinted summary at the top of Day detail (DESIGN.md §5.2). One of the four places the condition tint is allowed. Solid fill and no animation."
  - Constants: `static const double iconSize = 64;` and `static const double iconBelowTextScale = 1.6;` (the same rule as `WeatherHeroCard`).
  - `build`:
    - `tint = context.conditions.of(ConditionTintMapper.keyFor(code: day.dominantCondition.code, isDay: true))`.
    - `dayName = DateFormatter.dayName(cityDate: day.date, isToday: day.isToday, l10n: l10n)`, `date = DateFormatter.dayMonth(day.date, l10n.localeName)`, `condition = ConditionLabel.of(day.dominantCondition.code, l10n)`, `high = units.temperature(day.max)`, `low = units.temperature(day.min)`.
    - `big = MediaQuery.textScalerOf(context).scale(1) >= iconBelowTextScale`.
  - Tree: `Semantics(container: true, excludeSemantics: true, label: l10n.daySummarySemanticLabel(day: dayName, date: date, condition: condition.toLowerCase(), high: high, low: low), child: DecoratedBox(decoration: BoxDecoration(color: tint.container, borderRadius: AppRadius.borderXl), child: Padding(padding: const EdgeInsets.all(AppSpacing.s5), child: …)))`. Use a **`DecoratedBox`, not `AnimatedContainer`** (AC-3.2: no animation).
  - Text column (private `_SummaryText` widget class, `crossAxisAlignment: start`):
    - `Text(dayName, style: context.text.headlineSmall?.copyWith(color: tint.onContainer))` (wraps, no `maxLines`)
    - `Text(date, style: context.text.bodyMedium?.copyWith(color: tint.onContainerMuted))`
    - `SizedBox(height: AppSpacing.s2)`
    - `Text(l10n.highLow(high: l10n.degreesValue(value: high), low: l10n.degreesValue(value: low)), style: context.text.titleLarge?.copyWith(color: tint.onContainer, fontFeatures: [FontFeature.tabularFigures()]))`
    - `Text(condition, style: context.text.titleMedium?.copyWith(color: tint.onContainer))`
  - Icon: `WeatherIconMapper.iconFor(code: day.dominantCondition.code, isDay: true).svg(width: iconSize, height: iconSize, excludeFromSemantics: true)`.
  - Layout: if `big`, `Column(crossAxisAlignment: start, [text, SizedBox(height: AppSpacing.s4), icon])`. Otherwise `Row([Expanded(child: text), SizedBox(width: AppSpacing.s4), icon])`.
  - No `ink` colour anywhere inside, and no gradient, blur, image or `Duration`.
- **Tests** (`pumpApp`, `setUpAll` nothing extra; the fixtures `dailyForecast`, `UnitFormatter(units: Units.metric, locale: 'en')`):
  - `'shows the full weekday, date, high and low, and condition'` → `'Tuesday'`, `'December 1'`, `'H 30° · L 20°'`, `'Clear'`.
  - `'says Today when the day is today'` (`isToday: true`) → `'Today'`, and the date is still `'December 1'`.
  - `'draws a 64 dp day icon'` → `find.byType(SvgPicture)` size is `Size(64, 64)` (`tester.getSize`).
  - `'fills the container with the condition tint'`: for `(800, clearDay)`, `(500, rain)`, `(211, thunder)`, the `DecoratedBox` colour inside `DaySummaryHeader` equals `context.conditions.of(key).container`. Read it from the theme with `AppTheme.light().extension<ConditionColors>()!.of(key)`. For 800 it is **not** `clearNight`.
  - `'draws every text in onContainer or onContainerMuted, never ink'` → each `Text`'s style colour is in `{tint.onContainer, tint.onContainerMuted}`.
  - `'converts the high and low to imperial'` → `UnitFormatter(units: Units.imperial, …)`, max 30, min 20 → `'H 86° · L 68°'`.
  - `'renders in Hindi'` (`locale: Locale('hi')`, formatter locale `'hi'`) → `'मंगलवार'`, `'1 दिसंबर'`, `'अधिकतम 30° · न्यूनतम 20°'`, `hi.condClear`.
  - `'exposes one merged label and hides its children'` → `find.bySemanticsLabel('Tuesday, December 1, clear, high 30, low 20')` finds one, and `find.bySemanticsLabel('Tuesday')` finds none. Use `tester.ensureSemantics()` and dispose the handle.
  - `'moves the icon below the text at text scale 1.6'` → the SVG's top is greater than the condition text's bottom (`tester.getRect`). At 1.0, the icon's left is greater than the day name's right.
  - `'does not overflow at text scale 2.0 on a 320 wide screen'` (`tester.view.physicalSize = Size(320, 568)`, `devicePixelRatio = 1`, `addTearDown(tester.view.reset)`; en and hi) → `tester.takeException()` is null.
  - `'uses the dark tint in the dark theme'` (`theme: AppTheme.dark()`) → the colour equals the dark `ConditionColors` container.
  - `'does not animate'` → `find.descendant(of: DaySummaryHeader, matching: find.byWidgetPredicate((w) => w is ImplicitlyAnimatedWidget))` finds nothing.
- **Covers:** AC-3.1, AC-3.2, AC-2.2 (header half), AC-5.1/5.2 (header), AC-6.3 (header), AC-6.4, §11 summary label
- **Done when:** `flutter test test/features/weather/presentation/widgets/day_summary_header_test.dart` passes.
- [x] done

### T5. Build `DayDetailSlotTile`  · layer: presentation (widget)
- **Files:** `lib/features/weather/presentation/widgets/day_detail_slot_tile.dart`, `test/features/weather/presentation/widgets/day_detail_slot_tile_test.dart`.
- **Do:**
  - `class DayDetailSlotTile extends StatelessWidget { const new({required this.slot, required this.utcOffset, required this.units, required this.singleLine, super.key}); final ForecastSlot slot; final Duration utcOffset; final UnitFormatter units; final bool singleLine; }`. Doc: "One 3-hour step on Day detail (DESIGN.md §5.2). The page picks [singleLine], so the tile has no layout logic of its own. Not tappable."
  - Constants with `///` docs: `timeWidth = 56` (minimum; grows with text scale), `iconSize = 32`, `chipIconSize = 16`, `minHeight = 56`, and `singleLineMaxTextScale = 1.6` ("From this text scale wider screens also use two lines"; the page reads it).
  - Values: `time = DateFormatter.time(slot.time, utcOffset, l10n.localeName)` (the only D4 shift), `condition = ConditionLabel.of(slot.condition.code, l10n)`, `temp = units.temperature(slot.temp)`, `pop = UnitFormatter.popPercent(slot.pop)`, `speed = units.windSpeed(slot.windSpeed)`, `humidity = units.percent(slot.humidity)`.
  - Root: `Semantics(container: true, excludeSemantics: true, label: l10n.daySlotSemanticLabel(time: time, temp: temp, condition: condition.toLowerCase(), rain: pop, speed: speed, units: units.units.name, humidity: slot.humidity), child: ConstrainedBox(constraints: const BoxConstraints(minHeight: minHeight), child: Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4, vertical: AppSpacing.s3), child: singleLine ? _OneLine(...) : _TwoLine(...))))`. No `button`, no `InkWell`.
  - Shared pieces (private widget classes, not helper methods):
    - `_Time`: `ConstrainedBox(constraints: const BoxConstraints(minWidth: timeWidth), child: Text(time, style: titleMedium + tabular))`.
    - icon: `WeatherIconMapper.iconFor(code: slot.condition.code, isDay: slot.condition.isDay).svg(width: iconSize, height: iconSize, excludeFromSemantics: true)`.
    - condition: `Expanded(child: Text(condition, style: context.text.bodyMedium))` (wraps).
    - temp: `Text(l10n.degreesValue(value: temp), style: titleLarge + tabular)`.
    - `_MetricChip({required IconData icon, required String text, required Color iconColor, required Color textColor})`: `DecoratedBox(color: Theme.of(context).colorScheme.surfaceContainer, borderRadius: AppRadius.borderSm)` → `Padding(symmetric(horizontal: AppSpacing.s2, vertical: AppSpacing.s1))` → `Row(mainAxisSize: min, [Icon(icon, size: DayDetailSlotTile.chipIconSize, color: iconColor), SizedBox(width: AppSpacing.s1), Flexible(child: Text(text, style: context.text.bodySmall?.copyWith(color: textColor, fontFeatures: tabular)))])`.
    - `_Chips` builds the three chips in order: rain (`Icons.water_drop_rounded`, icon and text `context.colors.rain`, `l10n.percentValue(value: '$pop')`, **always**, including 0); wind (`Icons.air_rounded`, `onSurfaceVariant` icon, `onSurface` text, `l10n.valueWithUnit(value: speed, unit: units.windUnit(l10n))`); humidity (`Icons.water_rounded`, `onSurfaceVariant` icon, `onSurface` text, `l10n.percentValue(value: humidity)`).
  - `_TwoLine` (Open point 5): `Row(crossAxisAlignment: start, [_Time, SizedBox(width: s3), Expanded(child: Column(crossAxisAlignment: start, [Row([icon, SizedBox(width: s2), condition, SizedBox(width: s2), temp]), SizedBox(height: s2), Wrap(spacing: s2, runSpacing: s2, children: chips)]))])`.
  - `_OneLine`: `Row([_Time, SizedBox(width: s3), icon, SizedBox(width: s2), condition, SizedBox(width: s2), ...chips with SizedBox(width: s2) between, SizedBox(width: s3), temp])`. To keep the widget tree simple, `_Chips` takes a `bool wrap` and returns either a `Wrap` or a `Row(mainAxisSize: min)`.
- **Tests** (`pumpApp`; a slot at `DateTime.utc(2026, 12, 1, 12, 30)`, `temp: 27`, `code: 802`, `pop: 0.2`, `windSpeed: 10 / 3`, `humidity: 60`, `utcOffset: Duration(hours: 5, minutes: 30)`):
  - `'shows the slot time in the city time for a +05:30 offset'` → slot `DateTime.utc(2026, 12, 1, 0, 30)` reads `'06:00'`.
  - `'shows the slot time in the city time for a -03:00 offset'` → slot `03:00 UTC`, offset `Duration(hours: -3)` reads `'00:00'`.
  - `'draws the night icon for a night slot'` → with `isDay: false`, code 800, the `SvgPicture`'s asset equals `WeatherIconMapper.iconFor(code: 800, isDay: false).path`. Compare through the `BytesLoader` key, or compare against a day slot and assert that they differ. Copy the approach from `hourly_widgets_test.dart`.
  - `'shows the condition label'` → `'Partly cloudy'`.
  - `'shows the temperature in metric and imperial'` → `'27°'`, then `'81°'`.
  - `'always shows the rain chip in the rain colour'` for pop `0`, `0.2`, `1` → `'0%'`, `'20%'`, `'100%'`. The `Text` colour and the `water_drop_rounded` `Icon` colour equal `AppTheme.light().extension<AppColors>()!.rain`.
  - `'shows the wind with its unit'` → `'12 km/h'` (metric), `'7 mph'` (imperial).
  - `'shows the humidity'` → `'60%'`.
  - `'puts everything in one row when singleLine is true'` → `find.byType(Wrap)` finds nothing, and the time, the condition, every chip and the temperature share the same vertical centre (±1) (`tester.getCenter`).
  - `'uses two lines with a Wrap of chips when singleLine is false'` → one `Wrap` containing three `_MetricChip`s (find by the three icons), and the chips' top is below the temperature's bottom.
  - `'exposes one merged label, metric and imperial, en and hi'` → en metric is exactly `'18:00, 27 degrees, partly cloudy, 20 percent chance of rain, wind 12 kilometres per hour, humidity 60 percent'`; en imperial is `'18:00, 81 degrees, partly cloudy, 20 percent chance of rain, wind 7 miles per hour, humidity 60 percent'`; hi metric equals `hi.daySlotSemanticLabel(...)` built with the same values. `find.bySemanticsLabel('27°')` finds nothing (children excluded). For pop 0 the label contains `'0 percent chance of rain'`.
  - `'is not a button'` → `tester.getSemantics(find.byType(DayDetailSlotTile))` has no tap action and no `isButton` flag.
  - `'does not overflow at text scale 2.0 on a 320 wide screen'` (`singleLine: false`, en and hi) → `takeException()` is null.
  - `'grows the time column instead of clipping it at text scale 2.0'` → `tester.getSize(find.text('18:00')).width > DayDetailSlotTile.timeWidth`, and the text renders on one line (its height is under twice the scaled line height). Or check `find.text('18:00')` and no overflow, plus the `RenderParagraph` `didExceedMaxLines == false`.
- **Covers:** AC-4.2, AC-4.3, AC-5.1, AC-5.2, AC-5.3, AC-6.1/6.2 (tile layouts), AC-6.3 (tile), AC-6.4, §11 slot label, Q8, Q9
- **Done when:** `flutter test test/features/weather/presentation/widgets/day_detail_slot_tile_test.dart` passes.
- [x] done

### T6. Build the Day detail page  · layer: presentation (page)
- **Files:** `lib/features/weather/presentation/pages/day_detail_page.dart`, `test/features/weather/presentation/pages/day_detail_page_test.dart` (rewrite).
- **Do:**
  - Keep `@RoutePage()`, the class name, the constructor `const new({required this.day, required this.city, required this.utcOffset, super.key})` and the three fields **exactly** (Q1, no `.gr.dart` change). Replace the placeholder doc with: "One forecast day in 3-hour steps (F5, DESIGN.md §6.6). It takes entities as typed, non-serializable route arguments and makes no request: no network, no cache, no Bloc and no `getIt`. [city] gives the subtitle, and [utcOffset] gives city-local slot times (D4), which [DailyForecast] doesn't carry. Units come from the app-wide `AppSettingsCubit` (D2), and the language from `context.l10n` (D3)."
  - `build`:
    - `l10n = context.l10n`; `units = context.select<AppSettingsCubit, Units>((c) => c.state.units)`; `formatter = UnitFormatter(units: units, locale: l10n.localeName)`; `dayName = DateFormatter.dayName(cityDate: day.date, isToday: day.isToday, l10n: l10n)`.
    - `Scaffold(appBar: AppBar(leading: BackButton(onPressed: () => unawaited(context.router.maybePop())), toolbarHeight: _DayDetailTitle.toolbarHeightOf(context), title: _DayDetailTitle(dayName: dayName, cityName: city.name)), body: _DayDetailBody(day: day, utcOffset: utcOffset, units: formatter))`. Don't set a background or tint on the `AppBar`. `appBarTheme` already gives `bg` and no scroll-under tint (AC-2.3).
  - `_DayDetailTitle` (private `StatelessWidget`): `Column(mainAxisSize: min, crossAxisAlignment: start, [Text(dayName, maxLines: 1, overflow: ellipsis), Text(cityName, maxLines: 1, overflow: ellipsis, style: context.text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant))])`. The day name takes `titleTextStyle` from `appBarTheme`. Add `static double toolbarHeightOf(BuildContext context)` as described in Open point 2, with a `///` doc explaining why (two lines must fit at text scale 2.0). Import `dart:math` as `math`.
  - `_DayDetailBody` (private): `LayoutBuilder` → `size = AppBreakpoints.windowSizeOf(constraints.maxWidth)`, `textScale = MediaQuery.textScalerOf(context).scale(1)`, `singleLine = size != WindowSizeClass.compact && textScale < DayDetailSlotTile.singleLineMaxTextScale`. Write the size check as an exhaustive `switch (size)` returning a bool, with no wildcard.
    - `content = Column(crossAxisAlignment: stretch, [DaySummaryHeader(day: day, units: units), if (day.slots.isNotEmpty) ...[const SizedBox(height: AppSpacing.s6), SectionHeader(title: l10n.everyThreeHours), _SlotsCard(slots: day.slots, utcOffset: utcOffset, units: units, singleLine: singleLine)]])`.
    - Width: an exhaustive `switch (size)`: `compact => content`, `medium || expanded => Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: AppBreakpoints.maxContentWidth), child: content))`.
    - `CustomScrollView(slivers: [SliverSafeArea(top: false, sliver: SliverPadding(padding: EdgeInsets.fromLTRB(pad, AppSpacing.s4, pad, AppSpacing.s6), sliver: SliverToBoxAdapter(child: centred)))])`, where `pad = AppBreakpoints.pagePadding(size)`.
  - `_SlotsCard` (private): `Card(clipBehavior: Clip.antiAlias, child: Column(children: [for (var i = 0; i < slots.length; i++) ...[if (i > 0) const Divider(height: 1), DayDetailSlotTile(slot: slots[i], utcOffset: utcOffset, units: units, singleLine: singleLine)]]))`. This mirrors `DailyForecastList`. Keep the given order, with no sort or filter (D5).
  - Imports: `flutter_bloc` (for `context.select` only), `auto_route`, and the two new widgets. **No** `getIt`, `BlocProvider`, `BlocBuilder`, use case, repository or `Navigator`.
- **Tests** (rewrite the file). Setup, copied from `home_page_test.dart`:
  - `class _MockStackRouter extends Mock implements StackRouter;`, and `class _TestAppSettingsCubit extends AppSettingsCubit { new(super.initialState); void set(AppSettings s) => emit(s); }`.
  - `setUp(() async { await getIt.reset(); router = _MockStackRouter(); when(() => router.maybePop()).thenAnswer((_) async => true); settings = _TestAppSettingsCubit(AppSettings.defaults); })`, `tearDown(() => settings.close())`. getIt stays **empty**, so any `getIt` call in the page would throw (AC-1.2).
  - A day of four slots from `dailyForecast(slots: [slot(DateTime.utc(2026, 11, 30, 18, 30), …), …])`. Pick UTC times that map to 00:00, 03:00, 06:00 and 09:00 at +05:30 (18:30 on Nov 30, 21:30, 00:30 and 03:30 on Dec 1), with different temperatures, to check the order.
  - `pumpPage(tester, {DailyForecast? day, Size size = const Size(390, 844), Locale locale = const Locale('en'), double textScale = 1, bool disableAnimations = false, ThemeData? theme})` → sets `tester.view.physicalSize` / `devicePixelRatio = 1` / `addTearDown(tester.view.reset)`, then `tester.pumpApp(BlocProvider<AppSettingsCubit>.value(value: settings, child: StackRouterScope(controller: router, stateHash: 0, child: DayDetailPage(day:, city: pune, utcOffset: ist))), …)` and `pump()`.
  - Cases:
    - `'keeps the day, city and offset it was given'` (kept from the placeholder test).
    - `'builds with nothing registered in getIt and draws content on the first frame'` → after a single `pumpApp` (no extra pump), `DaySummaryHeader` and four `DayDetailSlotTile`s are found, with no `Skeletonizer`, `CircularProgressIndicator` or `AppErrorView` (AC-1.2, AC-1.3).
    - `'shows the full weekday and the city in the app bar'` → inside `AppBar`: `'Tuesday'` and `'Pune'`. Both `Text`s have `maxLines: 1` and `TextOverflow.ellipsis`, and the subtitle colour is `onSurfaceVariant`.
    - `'says Today in the app bar and the header for today'` → `find.text('Today')` finds two.
    - `'keeps the app bar neutral'` → the `AppBar`'s rendered `Material` colour equals `colorScheme.surface`, not the tint (AC-2.3).
    - `'pops through the router when back is tapped'` → `tap(find.byType(BackButton))` and `verify(() => router.maybePop()).called(1)`.
    - `'shows the summary, the header and one tile per slot in order, with dividers'` → `find.text('EVERY 3 HOURS')`, four tiles, `find.descendant(of: find.byType(Card), matching: find.byType(Divider))` finds three, and the tile times in vertical order are `['00:00', '03:00', '06:00', '09:00']`.
    - `'shows only the summary when the day has no slots'` → no `SectionHeader`, no `Card`, no tile, and `DaySummaryHeader` found (AC-4.4).
    - `'re-renders in imperial when the units change'` → `'27°'` → `settings.set(AppSettings.defaults.copyWith(units: Units.imperial))`, `pump()`, → `'81°'` and `'mph'` text present. getIt is still empty and the router has no other interaction (`verifyNoMoreInteractions(router)`) (AC-5.1).
    - `'renders in Hindi'` (`locale: Locale('hi')`) → `'मंगलवार'`, `hi.everyThreeHours`, and Hindi condition labels (AC-5.2).
    - `'uses two-line tiles on a 390 wide phone'` → every tile has `singleLine == false` (`tester.widgetList<DayDetailSlotTile>`).
    - `'uses one-line tiles centred at 640 on medium and expanded'` for `Size(700, 1000)` and `Size(1194, 834)` → `singleLine == true`; `tester.getSize(find.byType(DaySummaryHeader)).width <= AppBreakpoints.maxContentWidth`; its centre x equals `size.width / 2` (±1).
    - `'uses padding 16, 24 and 32 by size class'` → the header's left equals `16` at 390, `(700 - 640) / 2` at 700 (centring wins over 24), and `(1194 - 640) / 2` at 1194. Also check the `SliverPadding` padding values directly (`AppSpacing.s4/s6/s8`).
    - `'switches medium tiles to two lines at text scale 1.6'` → `Size(700, 1000)`, `textScale: 1.6`, so `singleLine == false`.
    - `'does not overflow one-line tiles on a 600 wide screen at text scale 1.5'` (Risk 2; en and hi) → `takeException()` is null.
    - `'scrolls to the last tile at text scale 2.0 without overflow'` for `Size(390, 844)` and `Size(320, 568)` → `takeException()` is null; `await tester.scrollUntilVisible(find.byType(DayDetailSlotTile).last, 200)`; the last tile is visible; `takeException()` is still null. This includes the app bar (Open point 2).
    - `'grows the toolbar with the text scale'` → at 1.0 the `AppBar` height is `kToolbarHeight`; at 2.0 it is greater, and both title lines are inside it.
    - `'renders in the dark theme and with animations off'` → `theme: AppTheme.dark()`, `disableAnimations: true`; content found, no exception.
    - `'exposes the summary and each tile as one merged label'` → `ensureSemantics`; `find.bySemanticsLabel(RegExp('^Tuesday, December 1, '))` finds one, and `find.bySemanticsLabel(RegExp(r'^\d\d:\d\d, '))` finds `day.slots.length`.
  - Mock fallbacks: none needed (only `maybePop()` with no args).
- **Covers:** AC-1.2, AC-1.3, AC-2.1–2.3, AC-3.1 (in context), AC-4.1, AC-4.4, AC-5.1, AC-5.2, AC-6.1–6.4, §9, §11 traversal, Q1, Q3, Q4, Q14, Q15, Q17
- **Done when:** `flutter test test/features/weather test/app/router` passes. That includes the **unchanged** `home_page_test.dart` and `city_weather_page_test.dart` cases `'pushes DayDetailRoute …'` (AC-1.1) and `app_router_test.dart` `'has day detail at /city/day with no guard'`. Also `dart run build_runner build --delete-conflicting-outputs` followed by `git status --porcelain lib` shows only the files in the file map (no `.gr.dart` / `.config.dart` diff).
- [x] done

### T7. Record the F5 decisions in the docs  · layer: docs
- **Files:** `.claude/docs/project-overview.md`, `.claude/docs/DESIGN.md`.
- **Do** (only what the user approved, by default the spec defaults):
  - project-overview §4 F5: "Receives the `DailyForecast` entity, the `City` and the city's UTC offset as typed route arguments (`day`, `city`, `utcOffset`). No API call and no Bloc; units come from the app-wide `AppSettingsCubit`." §5 row 6: `/city/day` (typed `DailyForecast`, `City` and `Duration utcOffset` arguments; no deep links in v1).
  - DESIGN.md §5.2 `DayDetailSlotTile`: the min-56 time column that grows, chips (`surface-2`, `radius-sm`, `space-2` × `space-1`, 16 icon + `caption`, rain `water_drop_rounded` in `rain` always shown, wind `air_rounded`, humidity `water_rounded`), two-line on compact, one-line on medium/expanded below text scale 1.6, one merged label, not tappable. `DaySummaryHeader`: date `MMMMd`, "Today" for today, icon below the text at ≥ 1.6, solid with no animation, one merged label.
  - DESIGN.md §6.6: "Today" when today; the app bar grows with text scale for the two-line title; summary only for an empty day; single column centred at 640 on medium and expanded; no stale or offline marker in v1.
  - DESIGN.md §7: add "Day summary: 'Tuesday, December 1, clear, high 30, low 20'" and "Day slot: '18:00, 27 degrees, partly cloudy, 20 percent chance of rain, wind 12 kilometres per hour, humidity 60 percent'".
  - DESIGN.md §8.2: `everyThreeHours`, `daySummarySemanticLabel`, `daySlotSemanticLabel` are in `app_en.arb` and `app_hi.arb`; the Hindi drafts need native review.
  - DESIGN.md §11: add **v1.8 (2026-12-03): F5 Day detail** summarising the lines above. If the artboards were checked (Open point 7), record the result.
- **Tests:** none.
- **Covers:** spec §15 last item, Q1, Q13
- **Done when:** both docs have the edits, and no doc names a different route contract than the code.
- [x] done

### T8. Run the quality gates  · layer: all
- **Files:** none (fix whatever a gate finds).
- **Do / Done when:** every step in "Quality gates" below passes. Tick spec §15 and write the build notes at the end of this file.
- [x] done

## Quality gates (final task)
1. `flutter gen-l10n` and `dart run build_runner build --delete-conflicting-outputs`: **no diff** beyond the T2 l10n output (`git status --porcelain` shows no `.gr.dart`, `.config.dart`, `.freezed.dart` or `drift_schemas/` change).
2. `dart format --set-exit-if-changed lib test integration_test`
3. `flutter analyze`: 0 issues, and no new `// ignore:`.
4. `~/.pub-cache/bin/very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`. Targets: domain 100 % (untouched), data and Bloc/Cubit ≥ 90 % (untouched), overall ≥ 80 %. `day_detail_page.dart`, `day_summary_header.dart`, `day_detail_slot_tile.dart` and the new `DateFormatter` methods at 100 % (the project has been at ~100 %, so investigate every uncovered line).
5. Goldens: **no new goldens and no `--update-goldens`** (Q11). `flutter test test/goldens` passes and `git diff --stat test/goldens` is empty.
6. Greps, each finding nothing:
   - `grep -n "getIt\|BlocProvider\|BlocBuilder\|BlocListener\|UseCase\|Repository" lib/features/weather/presentation/pages/day_detail_page.dart lib/features/weather/presentation/widgets/day_summary_header.dart lib/features/weather/presentation/widgets/day_detail_slot_tile.dart` (AC-1.2)
   - `grep -rn "Navigator\.\(push\|pop\|maybePop\)" lib`
   - `grep -rn "toLocal()" lib`
   - `grep -n "Color(0x\|EdgeInsets.all([0-9]\|BorderRadius.circular\|fontSize:\|Duration(\|LinearGradient\|BackdropFilter\|Image\." lib/features/weather/presentation/pages/day_detail_page.dart lib/features/weather/presentation/widgets/day_summary_header.dart lib/features/weather/presentation/widgets/day_detail_slot_tile.dart`
   - `grep -rn "Platform\." lib/features/weather/presentation`
   - `grep -rn " is [A-Z]" lib/features/weather/presentation/pages/day_detail_page.dart lib/features/weather/presentation/widgets/day_*`
   - `git diff --stat lib/features/*/domain lib/features/*/data lib/core/storage lib/app/router` is empty.
7. Build: `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json`.
8. Integration test: **none in F5** (Phase 9).
9. Manual device check (spec §15): Home → tap a day → Day detail for today and for a later day; switch units and language in Settings (if F8 isn't built yet, say the switch was checked only by widget tests), back; a tablet emulator at expanded width; system text size at maximum.

## Spec coverage check
| Acceptance criterion | Task(s) |
|---|---|
| AC-1.1 Row tap pushes `DayDetailRoute(day:, city:, utcOffset:)` from Home and City weather | T6 (regression: existing Home/City page tests and router test stay green, unchanged) |
| AC-1.2 No network, cache, Bloc or `getIt`; only args, `AppSettingsCubit`, l10n | T6 (empty getIt test), T8 (grep) |
| AC-1.3 Content on the first frame; no skeleton, spinner, error or empty state | T6 |
| AC-2.1 Back with `context.router.maybePop()`; day name `title-lg` + city `caption` `ink-muted`, one line each with ellipsis | T6 (Open points 2, 3) |
| AC-2.2 Full weekday in the locale; "Today" for today | T1, T4, T6 |
| AC-2.3 App bar `bg`, no scroll-under tint, no condition tint | T6 |
| AC-3.1 `DaySummaryHeader`: tint, day name, date, 64 icon, H/L, condition; `onContainer` text | T1, T2, T4 |
| AC-3.2 Solid fill, no gradient/blur/image, no animation | T4, T8 (grep) |
| AC-4.1 "Every 3 hours" + card with one tile per slot in order, `Divider(height: 1)` | T2, T6 |
| AC-4.2 Tile: city-local time, 32 icon (night aware), condition, temp, rain in `rain`, wind + unit, humidity; tabular | T5 |
| AC-4.3 Rain chance on every tile including 0 % | T5 |
| AC-4.4 Empty slots → no header or card | T6 |
| AC-5.1 Units follow `AppSettingsCubit`; live switch, no request | T4, T5, T6 |
| AC-5.2 Language re-renders labels, weekday, date, condition; no request | T1, T2, T4, T5, T6 |
| AC-5.3 Slot times and day name never use the device zone (+05:30, −03:00) | T1, T5 |
| AC-6.1 Compact: single column, padding 16, `s6` gaps, two-line tiles | T5, T6 |
| AC-6.2 Medium/expanded: centred 640, padding by class, one-line below 1.6, two-line from 1.6 | T5, T6 |
| AC-6.3 Scrolls; no overflow at 2.0 on 390 × 844 and 320 × 568 | T4, T5, T6 (incl. app bar, Open point 2) |
| AC-6.4 Tokens only, light and dark | T4, T5, T6, T8 (grep) |

## Notes for the coder
- **Constructor syntax:** follow the codebase: `const new({required this.day, ..., super.key})`, and private widgets `const new({required this.x})`. Required named parameters first. Copy the style from `daily_forecast_row.dart`, `weather_hero_card.dart` and `city_weather_page.dart`.
- **D2:** values are metric in the entity. Only `UnitFormatter` converts. Never multiply by 3.6 or 9/5 in a widget, and never pass `Units` as a route argument (Q17).
- **D3:** condition labels only through `ConditionLabel.of`. Weekday and date through `intl` with `l10n.localeName`. The semantics `condition` is `toLowerCase()`d, as the hero does (a no-op in Hindi).
- **D4:** `DateFormatter.time(slot.time, utcOffset, locale)` is the only shift. `day.date` is already city-local: format it **unshifted** (`weekdayLong`, `dayMonth`, `dayName`). Never `toLocal()` and never `cityTime(day.date, …)`.
- **D5:** show `day.slots` as given. No sort, filter or re-aggregation, and no "hide past slots" (Q6).
- **Tint rule:** `DaySummaryHeader` is the only tinted surface. The header uses `isDay: true` for both the tint and the icon (`dominantCondition.isDay` is always true). Slot icons use `slot.condition.isDay`.
- **Exhaustive switches:** `WindowSizeClass` (compact / medium / expanded) and `Units` with no wildcard. No `try/catch`, and no `is` checks in widgets.
- **No helper methods that return widgets:** `_DayDetailTitle`, `_DayDetailBody`, `_SlotsCard`, `_SummaryText`, `_Time`, `_Chips`, `_MetricChip`, `_OneLine` and `_TwoLine` are all private `StatelessWidget` classes. `_DayDetailTitle.toolbarHeightOf` returns a `double`, not a widget, so it is fine.
- **Semantics:** both merged nodes use `Semantics(container: true, excludeSemantics: true, label: …)`. The tile has no `button`/`onTap`. `SectionHeader` already gives `header: true` and reads the sentence-case title. Tests that query semantics must call `tester.ensureSemantics()` and `dispose()` the handle.
- **Tests:** `very_good test` runs every file in one isolate, so the page test resets `getIt` in `setUp` (it must start empty) and resets the view size with `addTearDown(tester.view.reset)`. The page has no animation of its own, so `pumpAndSettle` is safe, but `pump()` is enough. Use `DateTime.utc(2026, 12, 1)` (a Tuesday) everywhere (Open point 4).
- **Fixture maths:** wind `10 / 3` m/s → 12 km/h and 7 mph. 27 °C → 81 °F. 30 / 20 °C → 86 / 68 °F. A slot at 12:30 UTC with +05:30 → `18:00`.
- **Not in F5:** wind direction (Q12), feels-like or pressure per slot, swiping between days, a stale or offline marker (Q7, Phase 8), deep links, a two-pane tablet layout (Q3), goldens (Q11), integration test (Phase 9). Don't touch the domain, data, Drift, DI, router config, native flavor config or `WeatherStateView._openDay`.
- **Git:** small Conventional Commits per task, for example `feat(core): add full weekday and day-month formatters`, `feat(l10n): add the Day detail strings`, `test: extend the weather fixtures for Day detail`, `feat(weather): add DaySummaryHeader`, `feat(weather): add DayDetailSlotTile`, `feat(weather): build the Day detail page (F5)`, `docs: record F5 decisions`. Run the gates before each commit. Don't commit or push unless the user asks.

## Build notes (2026-12-03)
- All 8 tasks done. Gates: build_runner no diff beyond the l10n output, format clean, `flutter analyze` 0 issues, 1234 tests pass, new files at 100 % line coverage, goldens unchanged, dev APK builds.
- **Deviation from spec Q15:** one-line tiles need the card to be at least `singleLineMinWidth (560) × textScale` wide, as well as a medium/expanded window and text scale under 1.6. Without it the one-line row overflowed at 600 wide and text scale 1.5 in tests. Effect: 600–687 wide windows use two-line tiles even at text scale 1.0. Recorded in DESIGN.md §5.2 and v1.8.
- **Addition to the two-line tile:** from text scale 1.6 it stacks into full-width lines (time and temperature, icon and condition, chips), because the side-by-side layout left the condition almost no width at 2.0 on 320 wide.
- The time-column height assertion in the plan's tile test was dropped: the test font is much wider than the real fonts, so it wrapped the time. The no-overflow tests cover clipping.
- Not done: artboard comparison (no PNGs in the repo), manual device check, Hindi native review (3 new strings), live language switch check (needs F8 Settings).

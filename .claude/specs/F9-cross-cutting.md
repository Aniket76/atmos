# Spec F9-cross-cutting: Cross-cutting (connectivity, shared states, flavor banner, accessibility, adaptive layout)

> Source: project-overview.md §1, §3, §4 F9 (+ F3, F4, F6, F7 where they touch it), §5, §6 (flows 6, 7), §7 (D1), §8, §9, §10, §11, §12, §13, §14, §15 (Phase 8) · tech-stack.md · DESIGN.md §2, §3.1, §3.5, §3.9, §3.10, §4.2, §4.3, §5.1 (`OfflineBanner`, `FlavorBanner`, `AppLoader`, `AppErrorView`, `EmptyStateView`, `AdaptiveScaffold`), §5.2, §5.3, §6.3, §6.4, §6.7, §6.8, §6.11, §7, §8.2, §8.3, §9 · CLAUDE.md "Identity & environment", "Architecture rules", "State management", "DI", "UI rules", "Accessibility & localization", "Testing", "Don'ts" · Specs F1–F8 (and their plans) · Code under `lib/` and `test/` as of 2026-12-04 (`main` at `1b8495e`) · Artboards: `.claude/docs/design/screens/` does not exist, so no artboard PNG was opened (Open question 9) · Status: draft · Written: 2026-12-04

## 1. Goal

F9 adds what every screen shares but no single feature owns. The main item is an **app-wide offline banner**: a global `ConnectivityCubit` follows the device's network status through the `NetworkInfo` abstraction, and the existing `OfflineBanner` strip slides in under the status bar on every screen while the device is offline. F9 also checks the remaining F9 items against the code: the shared state widgets (`AppLoader`, `AppErrorView`, `EmptyStateView`), the dev-only DEV ribbon, the accessibility targets (contrast ≥ 4.5:1, tap targets ≥ 48 dp, semantics, 200 % text, reduce motion, focus) and the adaptive tablet layout. Most of these already exist. F9 closes the gaps and adds the app-level tests that prove them. In the template, F9 demonstrates two §1 patterns. **"App-wide state"** covers connectivity, as a Cubit that wraps a device abstraction through a use case. **"Localization and accessibility, every screen"** is enforced by guideline tests, not by review alone.

## 2. Scope

**In:**
- **Connectivity domain** (new feature folder `features/connectivity/`, Open question 1): the `ConnectivityStatus` enum and the `WatchConnectivity` use case (**new compared with §9**, Open question 2). It wraps core's `NetworkInfo`.
- **`ConnectivityCubit`** (§10, app-wide): created once in `App` and started there.
- **Banner host**: a new `OfflineBannerHost` (`lib/app/view/offline_banner_host.dart`) in `MaterialApp.builder`, inside `FlavorBanner`. It places the existing `OfflineBanner` above every route (tabs and pushed routes) and adjusts the routes' top inset (Open question 4).
- **Accessibility pass** across every screen. App-level guideline tests: `androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline` and `textContrastGuideline`, in light and dark. Text-scale sweeps at 1.3 / 1.6 / 2.0 where a page lacks them. A reduce-motion check. A focus-order check on the expanded weather view. A visible focus indicator on controls (Open question 6). Fix every finding.
- **Verification only (already built, no rebuild):** `AppLoader`, `AppErrorView` (incl. the dev hint), `EmptyStateView`, `FlavorBanner`, `AdaptiveScaffold` (bar < 600, rail ≥ 600, extended ≥ 1200), the two-pane `WeatherView` ≥ 840, and the centred 640 column on the other pages. F9 changes these only if the accessibility pass finds a defect.
- DI registrations, test updates for the new `App` dependency, and doc updates (§15).

**Out (deferred / not built):**
- **Lottie** (onboarding illustration, empty states) and **launcher icons / DEV icon badge** (`flutter_launcher_icons`). Both are Phase 8 items, but they are not F9 bullets, `assets/lottie/` is empty, and launcher icons touch per-flavor native folders (Open question 3).
- Any behaviour change driven by connectivity besides the banner: no auto-refresh on reconnect, no skipped requests while offline, no Search short-circuit (Open question 5). Requests still fail with `NetworkFailure` and the existing per-screen handling stays.
- A context-specific banner text (for example "Search needs a connection" on the `SearchOffline` artboard) (Open question 7).
- Firebase / Crashlytics (reserved since F1 Open question 2).
- Integration test (`app_flow_test.dart`, §14 "offline mode") and CI (`.github/workflows/ci.yaml`): **Phase 9**. Tablet-size and 2.0-scale variants of the DESIGN.md §9 goldens: **Phase 9**.
- Landscape phone layouts (§3 scope: phones in portrait).
- A "back online" announcement or snackbar (DESIGN.md doesn't describe one).

## 3. Dependencies

Already built and assumed (verified in `lib/` and `test/` on 2026-12-04):
- **Phase 2 core:** `OfflineBanner({required bool visible})` (`core/widgets/offline_banner.dart`). It has `minHeight` 36 and `iconSize` 18, slides with `AnimatedAlign` over `AppDurations.resolve(context, AppDurations.base)`, announces `l10n.offlineBanner` once each time it appears, and is excluded from semantics while hidden. It has a unit test and a golden (`test/goldens/core/widgets/offline_banner_golden_test.dart`). Also built: `FlavorBanner(flavor:, child:)` (`Banner`, topEnd, `devRibbon` / `onDevRibbon`, `l10n.devRibbon`), `AppLoader`, `AppErrorView` (with `FailureCopy`, `errorUnauthorizedDevHint` in dev), `EmptyStateView` (`isPrimaryLoading`), `AppIconButton` (required `tooltip`), `AppDurations.resolve` / `resolveFor`, `AppBreakpoints` (`windowSizeOf`, `isRailExtended`, `pagePadding`, `maxContentWidth`, `paneGutter`), `context.colors.offline` / `onOffline`, `AppTheme` with `materialTapTargetSize: padded`, and the `contrast_test.dart` token contrast checks. Goldens exist for every DESIGN.md §9 entry.
- **Phase 3:** `NetworkInfo` (`isConnected`, `onStatusChange`, distinct, a hint and not a guarantee) and `ConnectivityNetworkInfo` (`@LazySingleton(as: NetworkInfo)`, connectivity_plus via `RegisterModule.connectivity`). `connectivity_network_info_test.dart` covers it.
- **F1 / Phase 4:** `App` (`MultiRepositoryProvider` → `BlocProvider<AppSettingsCubit>` → `MaterialApp.router` with `builder: FlavorBanner(...)`) and the `disableAnimations` observer for the theme fade. `MainShellPage` + `AdaptiveScaffold`. `AppBlocObserver` logs every Cubit transition to Talker.
- **F3–F8:** every data view's designed states (`WeatherStateView`, `SearchPage`, `FavoritesPage`), the stale pill and `LastUpdatedLabel`, the snackbar "No connection. Showing saved weather" (`noConnectionShowingSaved`), the offline error view (`errorNetworkTitle` / `errorNetworkBody`), `SearchOfflineNotice`, and the merged semantics labels (`heroSemanticLabel`, `hourlySemanticLabel(WithRain)`, `dailySemanticLabel`, `aqiSemanticLabel`, `windSemanticLabel`, `sunriseSunsetSemanticLabel`, `daySummarySemanticLabel`, `daySlotSemanticLabel`, `favoriteTile*SemanticLabel`, `favoritesCountSemanticLabel`, `settingsValueSemanticLabel`). The two-pane expanded `WeatherView` (`FocusTraversalGroup` per pane).
- **Existing ARB keys used:** `offlineBanner` (en + hi, unused until now), `devRibbon`, `tabHome`, `tabFavorites`, `tabSettings`, `loading`.

Missing from the codebase, and needed by F9:
- `ConnectivityCubit`, a connectivity use case, and anything that shows `OfflineBanner`. Today it is only used in its own tests. Nothing reads `NetworkInfo` outside DI.
- A home for them: §13 has no connectivity folder and no `app/cubit/` (Open question 1).
- Page-level accessibility guideline tests. `meetsGuideline` is used only in five core widget tests (`app_button`, `app_icon_button`, `confirm_dialog`, `option_sheet`, `section_header`).
- A themed visible focus indicator. `AppTheme` sets a focus border only on `inputDecorationTheme` (DESIGN.md §7 asks for a 2 dp `primary` ring, Open question 6).
- The artboard PNGs (`.claude/docs/design/screens/*.png`). This spec relies on DESIGN.md text only (Open question 9).

## 4. User stories and acceptance criteria

**US-1: See when I'm offline, anywhere in the app.**
- AC-1.1 Given the app is running and the device has a network, when the device loses every network interface (`NetworkInfo.onStatusChange` emits `false`), then `ConnectivityCubit` emits `offline`. The `OfflineBanner` strip (`offline` background, `on-offline` 18 cloud-off icon and `caption` text "You're offline · Showing saved weather") slides down over `AppDurations.base` with `AppDurations.baseCurve`, directly under the status bar and across the full window width (above the navigation rail on medium and expanded).
- AC-1.2 Given the banner is showing, when a network comes back (`true`), then the cubit emits `online` and the banner slides up and leaves the semantics tree.
- AC-1.3 The banner shows on every route: the three tabs, Search, City weather, Day detail, Logs and Onboarding. It stays in place across pushes and pops, because it lives in `MaterialApp.builder` above the navigator, inside `FlavorBanner`.
- AC-1.4 Given the app starts while offline, then the banner appears once the first status is known. It doesn't flash on an online start: the initial `unknown` state keeps it hidden.
- AC-1.5 Each time the banner appears, screen readers hear "You're offline · Showing saved weather" once (existing `OfflineBanner` behaviour). A theme or language change while it shows doesn't repeat the announcement. A language change updates its text.
- AC-1.6 While the banner is visible, route content isn't double-padded. App bars and safe areas below it start under the strip, not under a second status-bar gap. While it is hidden, routes keep their normal top inset (Open question 4).
- AC-1.7 Under `disableAnimations`, the banner appears and disappears with no slide (existing `AppDurations.resolve`).
- AC-1.8 Connectivity never triggers a fetch, a cache read or a Bloc event (Open question 5). Home with cache plus offline shows the banner, the cached content and the stale label. Pull to refresh still shows "No connection. Showing saved weather" (DESIGN.md §6.4, flow 6). Home offline without cache shows the banner plus the "You're offline" error view with Retry (flow 7).

**US-2: Know whether a build is dev.**
- AC-2.1 Given `AppConfig.flavor == Flavor.dev`, then the red "DEV" ribbon shows at the top-end corner over every route, including over the offline banner. Given `Flavor.prod`, there is no ribbon and no extra semantics node. The gate is `AppConfig.flavor`, never `kDebugMode` (existing; F9 adds a regression test with the banner visible).

**US-3: Shared states look and behave the same everywhere.**
- AC-3.1 Every data view (Home, City weather, Search, Favourites) uses `AppLoader` for loading (skeleton with placeholder data, read as "Loading"), `AppErrorView` for errors (copy from `FailureCopy`, plus the dev hint for `UnauthorizedFailure` in dev only), and `EmptyStateView` for empty states. None uses a centred spinner. F9 verifies this with a grep-backed review and fixes any page that deviates. Expected: none.

**US-4: Use the app with assistive settings.**
- AC-4.1 **Tap targets:** every tappable control on every screen passes `androidTapTargetGuideline` (48 × 48) and `iOSTapTargetGuideline` (44 × 44), in light and dark, at 390 × 844 and at 1194 × 834.
- AC-4.2 **Labels:** every tappable control passes `labeledTapTargetGuideline`. Every icon-only button has a `tooltip` and a semantics label from ARB (no literals).
- AC-4.3 **Contrast:** every screen state in §5's audit matrix passes `textContrastGuideline` in light and dark, including the offline strip (`on-offline` on `offline`) and the DEV ribbon text.
- AC-4.4 **Text scale:** each audit screen lays out without overflow at 1.3, 1.6 and 2.0 on 390 × 844, and at 2.0 on 320 × 568. That includes the shell's bar labels and the offline banner, which grows in height. The DESIGN.md §7 behaviours hold: hourly tiles grow taller at ≥ 1.3, the details grid is 1 column at ≥ 1.6, and the hero icon moves under the temperature at ≥ 1.6. Existing per-widget tests already cover most of this. F9 adds the missing page-level cases (§14).
- AC-4.5 **Reduce motion:** with `disableAnimations: true`, every explicit animation finishes in one frame: the offline banner, hero tint, City weather title fade, star bounce, option sheet close, Favourites drag, and theme fade. All of these go through `AppDurations.resolve` / `resolveFor` today, and F9 keeps it that way and adds an app-level test.
- AC-4.6 **Focus:** on the expanded `WeatherView`, keyboard traversal visits hero → hourly → AQI → details → daily (DESIGN.md §7). Every focusable control shows a visible focus indicator in `primary` (Open question 6).
- AC-4.7 **Merged labels:** hero, hourly tile, daily row, AQI, wind, day summary and day slot keep the DESIGN.md §7 merged labels (regression: existing tests stay green; F9 adds none unless the audit finds a gap).

**US-5: Use the app on a tablet.**
- AC-5.1 Below 600 the shell uses a bottom `NavigationBar`. From 600 it uses a `NavigationRail`, extended with labels from 1200. Home and City weather use two panes from 840 (left 5/12: hero + hourly; right 7/12: AQI + details + daily; gutter 24; padding 32). Search, Day detail, Favourites and Settings use one centred column of at most 640 on medium and expanded (existing; F9 adds the shell-level tests with the banner visible at 700 and 1194 wide).
- AC-5.2 Layout branches on width (`LayoutBuilder` + `AppBreakpoints`), never on `Platform`. F9's grep review confirms there is no `Platform.` / `defaultTargetPlatform` branching in `lib/` presentation code.

## 5. Screens and states

### Global: `OfflineBannerHost` (`lib/app/view/offline_banner_host.dart`)
- `const OfflineBannerHost({required Widget child})`, a `StatelessWidget`. `App`'s `MaterialApp.router.builder` becomes `FlavorBanner(flavor: …, child: OfflineBannerHost(child: child!))`.
- It reads `context.select<ConnectivityCubit, bool>((c) => c.state is ConnectivityOffline)`. `unknown` and `online` both mean hidden.
- Layout: a `Column` with the banner on top and `Expanded(child: <route child>)` below. When visible, the strip sits **under** the status bar. The status-bar area above it keeps the page background (`colorScheme.surface` = `bg`), and the route below gets its top `MediaQuery` padding and view padding removed, so the strip takes the status bar's place in the layout. When hidden, the route keeps its normal top inset. The inset handover follows the banner's animation, so nothing jumps (Open question 4; the plan picks the mechanism, for example an optional `topInset` on `OfflineBanner` or a host-side `AnimatedPadding`). Existing `OfflineBanner` goldens must not change unless the plan says the change is intended.
- No `getIt` call: the cubit comes from `App`'s provider.
- Directionality and `Overlay`: the builder sits inside `MaterialApp`, so `Localizations`, `Theme` and `MediaQuery` are available. The banner needs no overlay.

**States:**

| `ConnectivityState` | Banner | Route inset |
|---|---|---|
| `unknown` (start-up, before the first check, or after a stream error) | hidden | normal |
| `online` | hidden (slides up if it was showing) | normal |
| `offline` | visible (slides down; announced once) | top inset taken by the strip |

**Layout per breakpoint:** the strip is full window width in every class (it sits above `AdaptiveScaffold`, so it spans the rail too). Height 36 at text scale 1.0, growing with the text (existing). There is no other per-breakpoint change.

### Screens covered by the accessibility audit
Each row is pumped in light and dark at 390 × 844 (and at 1194 × 834 where marked T), with the guideline checks in §14:

| Screen | States audited | Artboards (DESIGN.md §6.11, not opened) |
|---|---|---|
| Onboarding | idle, loading button, permission sheet, services-off sheet | `Onboarding`, `OnboardingLoading`, `PermissionDenied`, `LocationServicesOff` |
| Home (T) | content, stale, offline with cache + banner, offline no cache + banner, no location, error (429, dev hint off/on) | `Main`, `HomeDark`, `HomeTablet`, `HomeMedium`, `HomeOffline`, `HomeOfflineDark`, `HomeOfflineNoCache`, `HomeNoLocation`, `HomeError`, `HomeLargeText`, `HomeHindi` |
| City weather (T) | content with star on and off, at limit, error | `CityWeather`, `CityWeatherScrolled`, `CityFavLimit` |
| Day detail (T) | a day with slots, an empty day | `DayDetail`, `DayDetailToday`, `DayDetailTablet` |
| Search | recents, results, no results, offline notice + banner, error, pick mode | `SearchRecents`, `SearchResults`, `SearchNoResults`, `SearchOffline`, `SearchError`, `SearchPickHome`, `SearchEmpty` |
| Favourites (T) | list, full (10), empty, offline + banner | `Favorites`, `FavoritesFull`, `FavoritesEmpty`, `FavoritesOffline`, `FavoritesTablet` |
| Settings (T) | dev, prod, Hindi | `Settings`, `SettingsProd`, `SettingsHindi`, `SettingsTablet` |
| Shell | bar (390), rail (700), extended rail (1280), each with the banner visible | — |

Loading skeletons are excluded from `textContrastGuideline` (placeholder text drawn as bones is not real text). They are checked for the "Loading" label only.

## 6. Domain

All pure Dart. Domain may import core's pure abstractions, as `GetCachedWeather` already does with `Clock`.

**Entity (new):** `features/connectivity/domain/entities/connectivity_status.dart`
```dart
/// Whether the device has a network interface. A hint for the UI, never a
/// guarantee that OpenWeather is reachable (see `NetworkInfo`).
enum ConnectivityStatus { online, offline }
```

**Use case (new, not in §9; Open question 2):** `features/connectivity/domain/usecases/watch_connectivity_use_case.dart`
```dart
@injectable
class WatchConnectivity {
  const WatchConnectivity(this._networkInfo); // core NetworkInfo

  /// Emits the current status first, then every change, never the same
  /// value twice in a row.
  Stream<ConnectivityStatus> call();
}
```
Rules that must hold (100 % covered):
1. The first event is the result of `NetworkInfo.isConnected`, mapped `true → online`, `false → offline`.
2. Then each `onStatusChange` value, mapped the same way.
3. Consecutive duplicates are dropped, including a change event equal to the initial check.
4. A change that arrives while the initial check is still running is not lost. The stream subscribes to changes before it awaits the check. If a change arrives first, the check's result is discarded in favour of the change.
5. An error from `isConnected` or the change stream is forwarded as a stream error. The use case doesn't swallow it, and the cubit decides what to do.
6. Cancelling the returned stream cancels the underlying subscription.

No repository: like `LocationRepositoryImpl` wrapping `LocationService` directly, `NetworkInfo` already is the device-side source and has no data to map. **Failures:** none. A stream of statuses has no `Result` (CLAUDE.md allows `Stream<T>` contracts).

No other entity, failure or use case changes.

## 7. Data

- **Endpoints:** none.
- **Drift / SharedPreferences:** none. Connectivity isn't stored.
- **`NetworkInfo` / `ConnectivityNetworkInfo`:** unchanged. connectivity_plus reports interfaces, and an empty list while switching networks counts as offline (existing `_hasNetwork`), so a brief Wi-Fi → mobile handover can flash the banner (Open question 8).
- **Cache rules:** D1 is unchanged. The banner is purely informational, and cached content keeps showing under it.

## 8. State management

### `ConnectivityCubit` (§10, app-wide)
`features/connectivity/presentation/cubit/connectivity_cubit.dart`, `@injectable`. Constructor: `WatchConnectivity` only (no `NetworkInfo`, repository or `getIt`).

State (`connectivity_state.dart`, freezed sealed):
```dart
@freezed
sealed class ConnectivityState with _$ConnectivityState {
  /// Before the first status, or after the status stream failed. The banner
  /// stays hidden, so an online start never flashes it.
  const factory ConnectivityState.unknown() = ConnectivityUnknown;
  const factory ConnectivityState.online() = ConnectivityOnline;
  const factory ConnectivityState.offline() = ConnectivityOffline;
}
```

Methods:
- `void start()`: subscribes once to `WatchConnectivity()`. A second call is ignored. Each status maps with an exhaustive `switch`: `online → emit(online())`, `offline → emit(offline())`. Freezed equality means a repeat isn't re-emitted.
- Stream error: `addError(error, stackTrace)` (so `AppBlocObserver` logs it and reports it as non-fatal) and `emit(unknown())`. The subscription stays, so a later status still arrives. No `try/catch`.
- `close()`: cancels the subscription.

Created in `App` next to `AppSettingsCubit`: `MultiBlocProvider` with `BlocProvider(create: (_) => getIt<ConnectivityCubit>()..start(), lazy: false)`, so the status is known before the first route needs it. `App`'s constructor is unchanged.

| Call / event | Situation | Emits |
|---|---|---|
| created | — | `[]` (initial `unknown`) |
| `start` | first status online | `[online]` |
| | first status offline | `[offline]` |
| | online → offline → online | `[online, offline, online]` |
| | duplicate statuses | no extra emission |
| | stream error after online | `[online, unknown]` + error reported |
| | error, then offline | `[unknown, offline]` |
| `start` twice | — | one subscription; `WatchConnectivity` called once |
| `close` | while subscribed | subscription cancelled; no emission after close |

No other Bloc changes. `WeatherBloc`, `SearchBloc`, `FavoritesCubit`, `FavoriteToggleCubit`, `SettingsCubit`, `AppSettingsCubit` and `OnboardingCubit` don't read connectivity (Open question 5).

## 9. Navigation

- No new route, guard or argument. `app_router.dart` and `app_router.gr.dart` are unchanged.
- The banner host sits in `MaterialApp.router.builder`, above the root navigator, so it covers root routes (Search, City weather, Day detail, Logs, Onboarding) and the shell's tabs alike.
- Modal sheets and dialogs open on the root navigator below the host, so they appear under the strip. The strip stays visible above a sheet's scrim. This is intended: offline is app-wide status. The `scrim` doesn't cover the strip.

## 10. Copy and localization

No new keys by default (Open question 7).

| Key | EN | HI | Status |
|---|---|---|---|
| `offlineBanner` | You're offline · Showing saved weather | आप ऑफ़लाइन हैं · सहेजा गया मौसम दिख रहा है | existing, first use in a screen; Hindi still needs native review (DESIGN.md §8.2) |
| `devRibbon` | DEV | DEV | existing |
| `tabHome` / `tabFavorites` / `tabSettings` | Home / Favourites / Settings | होम / पसंदीदा / सेटिंग्स | existing (audit: shell labels at 2.0) |
| `loading` | Loading | लोड हो रहा है | existing (skeleton label) |
| `noConnectionShowingSaved`, `errorNetworkTitle`, `errorNetworkBody`, `searchOfflineTitle`, `searchOfflineBody` | — | — | existing, unchanged; shown alongside the banner |

If the audit finds an unlabelled control, its label is a new key in both `app_en.arb` and `app_hi.arb` in the same change, with Hindi marked for native review. Every new key is listed in the build summary and in DESIGN.md §8.2's changelog line. Sentence case, no exclamation marks.

## 11. Accessibility

- **Banner semantics:** the strip text is read as-is. It is announced once per appearance through `SemanticsService.sendAnnouncement` (existing). While hidden, it is excluded from semantics, so it isn't focusable or readable. Its icon adds no extra node.
- **Traversal:** the strip comes first in reading order, above the route. With the DEV ribbon, the ribbon text stays a decorative `Banner` (existing behaviour; the audit confirms it adds no stray tap target).
- **Contrast:** `on-offline` on `offline` is white on `#33414E` (light) and `#EAF0F5` on `#2A3946` (dark). Both are ≥ 4.5:1 and are added to `contrast_test.dart` if not already there. The DEV ribbon is white on `#B3261E`.
- **Tap targets / labels / text scale / reduce motion / focus:** see US-4. Thresholds come from DESIGN.md §7: 1.3 (hourly tiles taller), 1.6 (details grid 1 column, hero icon below the temperature, Settings value under the label, Favourites temperature under the well), 2.0 (everything wraps, no overflow at 390 × 844 or 320 × 568).
- **Focus indicator:** a visible 2 dp `primary` ring on focused controls. It is set once in `AppTheme` component themes, never per widget (Open question 6).
- **Audit output:** the build summary lists each finding and its fix, or states "no findings" per screen.

## 12. Decisions that apply

- **D1:** cached content keeps showing under the banner. Connectivity changes nothing about cache-first loading or the 10-minute stale rule.
- **D2 / D3:** the banner text follows the app locale instantly (ARB). No fetch, and no `lang` param.
- **D4–D7:** not touched.
- **"`NetworkInfo` … device/platform access only through abstractions":** the cubit reaches connectivity only through `WatchConnectivity` → `NetworkInfo`. Nothing imports connectivity_plus outside `core/network/` and `register_module.dart`.
- **"Blocs depend on use cases (and `Clock`) only":** `ConnectivityCubit` takes `WatchConnectivity`, not `NetworkInfo`.
- **"Don't add Blocs that aren't in §10":** `ConnectivityCubit` is in §10. No other Bloc is added.
- **"Flavor-only behaviour is gated on `AppConfig.flavor`":** DEV ribbon (existing). The dev hint in `AppErrorView` stays flavor-gated.
- **"Widgets get Blocs via `BlocProvider(create: (_) => getIt<…>())`":** `App` creates `ConnectivityCubit` this way. The host reads it with `context.select`.
- **"No raw values in widgets"; "prefer component themes":** the host uses tokens only. The focus ring goes in `AppTheme`.
- **"Layout branches on width, never on `Platform`":** AC-5.2.
- **"Respect `MediaQuery.disableAnimations`":** AC-4.5.
- **"All user-facing strings go in ARB":** no new literals. Any new label is added in en + hi.
- **"Don't change locked decisions (folder layout) without asking":** the new `features/connectivity/` folder (Open question 1).
- **"Don't change public contracts mid-phase without flagging":** `App`'s provider tree gains `ConnectivityCubit` (constructor unchanged). `MaterialApp.builder` changes. `OfflineBanner` may gain an optional parameter (Open question 4).
- **"Never update goldens to make a failing test pass unless the change was intended":** applies to `offline_banner_golden_test.dart` and any golden touched by the focus theme.

## 13. Edge cases and errors

**Failure → UI (DESIGN.md §8.3):** F9 adds no failure path. The existing mappings stay. `NetworkFailure` still shows "You're offline" / Retry with no cache, and the snackbar "No connection. Showing saved weather" with cache. Search's `FailureContext.search` copy also stays. The banner shows alongside them, not instead of them.

**Odd inputs and situations:**

| Case | Behaviour |
|---|---|
| Captive portal / Wi-Fi without internet | `NetworkInfo` says online, so there is no banner. Requests fail and show the per-screen `NetworkFailure` UI (the existing "hint, not a guarantee" rule) |
| VPN only, ethernet, Bluetooth tether | Counts as online (any non-`none` interface) |
| Empty interface list while switching networks | Counts as offline. The banner may flash for the length of the switch (Open question 8) |
| Rapid flapping | Each distinct change emits. The banner animation retargets mid-slide (`AnimatedAlign`), and the announcement fires only on a hidden → visible change |
| App starts offline | `unknown` → `offline`. The banner slides in after the first check, and Home shows its cache or the offline error view |
| App backgrounded, network changes, app resumed | connectivity_plus emits the new status on its stream. There is no extra re-check on resume (Open question 8) |
| `isConnected` throws (plugin error) | Cubit reports the error, state `unknown`, banner hidden. Later changes still arrive |
| Banner visible while a bottom sheet / dialog is open | Strip stays above the scrim (§9) |
| Banner visible on Onboarding before any data exists | Shown. Onboarding needs no network until Home loads |
| Banner + DEV ribbon | Ribbon draws over the strip's top-end corner; both readable |
| Banner at text scale 2.0 on 320 wide | Strip text wraps onto two lines, the strip grows, and the route below shrinks. No overflow |
| Banner visible during a theme change | Colours cross-fade with the theme (or instantly under reduce motion). No re-announcement |
| Language switched while the banner shows | Text updates; no re-announcement |
| Hot restart / tests without the plugin | Tests provide a fake `NetworkInfo` or a mocked `WatchConnectivity`. `App` tests register a mock `ConnectivityCubit` in `getIt` |

## 14. Testing requirements

**Unit, domain (100 %)**
- `WatchConnectivity` with a fake `NetworkInfo` (a `StreamController<bool>` plus a `Completer<bool>` for `isConnected`): emits the initial status (true → online, false → offline); then the changes; drops a change equal to the initial status; drops repeated changes; keeps a change that arrives before the initial check completes and discards the stale check result; forwards an error from `isConnected` and from the change stream; cancelling cancels the fake's subscription (`hasListener` false).

**Cubit (`bloc_test`, mocktail, ≥ 90 %)**
- `ConnectivityCubit`: every row of §8's table, named by behaviour, for example `'emits [offline] when the first status is offline'`, `'emits [online, offline, online] as the network drops and returns'`, `'emits [online, unknown] and reports the error when the status stream fails'`, `'subscribes once when start is called twice'`, `'cancels the subscription on close'`. Also `'starts as unknown and emits nothing before start'`.

**Widget**
- `OfflineBannerHost` (with a `MockCubit<ConnectivityState>`): hidden for `unknown` and `online` (height 0, no semantics node with the banner text); visible for `offline`, with the strip directly under the status-bar area (pumped with a non-zero `MediaQuery.padding.top`), the child's top padding removed while visible and restored when hidden; the slide runs over `AppDurations.base`, or zero under `disableAnimations`; the announcement fires once per offline transition (`tester.takeAnnouncements()` or a `SemanticsService` capture); at text scale 2.0 on 320 × 568 there is no overflow and the strip grows; full width at 390, 700 and 1194 including the rail; light and dark; Hindi text.
- `App` (`app_test.dart`): register a mock `ConnectivityCubit` in `getIt`. `App` creates and starts it (`start()` called once, not lazily). Offline shows the banner above the start route and above a pushed route (`SearchRoute`). The DEV ribbon still shows with the banner (dev) and neither ribbon nor its semantics appear in prod. Existing `app_test.dart` cases are updated for the new provider and stay green.
- `injection_test.dart`: `WatchConnectivity` and `ConnectivityCubit` resolve. `ConnectivityCubit` is a new instance per resolve (`@injectable`).
- **Accessibility audit tests** (new folder `test/a11y/`, one file per screen, mirroring §5's matrix): for each state, in light and dark, `expect(tester, meetsGuideline(androidTapTargetGuideline))`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline` (skipping skeleton states for contrast). Blocs/Cubits are `MockBloc` / `MockCubit` with fixture states (`test/helpers/weather_fixtures.dart`, `favorites_fixtures.dart`, `search_fixtures.dart`). Pages are pumped with `pumpApp` (or a variant that wraps the shell). T-marked screens are also checked at 1194 × 834.
- **Text-scale sweep:** for each audit screen not already covered at page level (expected gaps: `HomePage` no-location and error states, `MainShellPage` bar and rail labels, the banner host), pump at 1.3 / 1.6 / 2.0 on 390 × 844 and at 2.0 on 320 × 568, and expect no `FlutterError` overflow (`tester.takeException()` null).
- **Reduce motion:** with `disableAnimations: true`, toggling connectivity, toggling the star (City weather) and scrolling the City weather title all settle in a single `pump()` (no pending animation frames: `tester.hasRunningAnimations` false after one pump).
- **Focus order:** on an expanded `WeatherView` (1194 × 834), moving focus with Tab visits the hero, hourly, AQI, details and daily groups in that order. A focused `AppButton` / `AppIconButton` paints the `primary` focus indicator (Open question 6).
- Regression: every existing test stays green, including `offline_banner_test.dart`, `flavor_banner_test.dart` (if present), `adaptive_scaffold_test.dart`, `weather_view_test.dart`, `contrast_test.dart`, and every page test.

**Golden (alchemist, DESIGN.md §9):** `OfflineBanner` already has its golden (light + dark). F9 adds no new golden entry. If Open question 4's chosen mechanism or Open question 6's focus theme changes an existing golden, the change must be intended and named in the summary. `--update-goldens` runs only for those files. Phone + tablet and 2.0 variants of the §9 list are Phase 9.

**Integration:** none in F9. Phase 9's `app_flow_test.dart` covers "offline mode" end to end.

**Coverage:** domain 100 % (`WatchConnectivity`), Cubit ≥ 90 % (`ConnectivityCubit`), data unchanged, overall ≥ 80 % (`very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`, or `flutter test --coverage --test-randomize-ordering-seed random` where `very_good` isn't installed, as in F8).

## 15. Definition of done

- [x] AC-1.1–1.8: `ConnectivityCubit` drives the app-wide `OfflineBanner` on every route; hidden while unknown; announced once; no double inset; reduce motion; no fetch on connectivity change
- [x] AC-2.1: DEV ribbon dev-only, gated on `AppConfig.flavor`, visible over the banner
- [x] AC-3.1: every data view uses `AppLoader` / `AppErrorView` / `EmptyStateView`; no centred spinner
- [x] AC-4.1–4.7: tap-target, label and contrast guidelines pass on every audited screen in light and dark (and tablet where marked); no overflow at 1.3 / 1.6 / 2.0; reduce motion; focus order and visible focus indicator; merged labels unchanged
- [x] AC-5.1–5.2: bar / rail / extended rail, two panes ≥ 840, centred 640 elsewhere; no `Platform` branching in presentation
- [x] `ConnectivityStatus`, `WatchConnectivity`, `ConnectivityCubit` + `ConnectivityState`, `OfflineBannerHost` built; `App` provides and starts the cubit; `MaterialApp.builder` updated
- [x] Every audit finding fixed and listed in the summary (or "no findings" per screen); any new ARB key added in en + hi (Hindi flagged for review), `flutter gen-l10n` run
- [x] Existing goldens unchanged, or changed only where intended and named
- [x] `dart run build_runner build --delete-conflicting-outputs` produces no diff (freezed state, injectable config)
- [x] `dart format --set-exit-if-changed lib test integration_test` passes
- [x] `flutter analyze`: 0 issues
- [x] `very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random` passes; domain 100 %, Cubits ≥ 90 %
- [ ] `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json` and the prod equivalent build
- [ ] Manual device check: airplane mode on/off shows and hides the strip on Home, Search, City weather and Settings; TalkBack/VoiceOver announces it once; Home with cache stays usable under it; 200 % system font on a phone; a tablet (or 1194-wide emulator) shows the rail and two panes with the strip spanning both
- [x] Docs updated for what the user approves: `project-overview.md` §9 (`WatchConnectivity`), §10 (`ConnectivityCubit` notes: lives in `features/connectivity/presentation/cubit/`, started in `App`), §13 (the `connectivity/` feature folder, `app/view/offline_banner_host.dart`), §4 F3 (the banner is no longer deferred); `DESIGN.md` §5.1 `OfflineBanner` placement (host, status-bar handling, above sheets), §7 focus indicator as built, changelog v1.12

## 16. Open questions

Blocking first.

1. **[blocking] Where `ConnectivityCubit` and its use case live.** §10 names `ConnectivityCubit` as app-wide, but §13's locked folder layout has no place for it. Core has no domain or presentation layers, and there is no `app/cubit/`. CLAUDE.md says not to change the folder layout without asking. *Default assumed:* a new feature folder `features/connectivity/` with `domain/entities/connectivity_status.dart`, `domain/usecases/watch_connectivity_use_case.dart` and `presentation/cubit/connectivity_{cubit,state}.dart`, with no `data/` (the `location` feature already omits `presentation/`). It is added to §13. This mirrors `AppSettingsCubit`, which is app-wide but lives in `features/settings/presentation/cubit/`. *Alternatives:* (a) `lib/app/cubit/connectivity_cubit.dart` with the use case in `core/network/` (core would then hold a use case, which no other core folder does); (b) put it under `features/settings/` (wrong owner).
   **Answer (user):** use the default, `features/connectivity/`. Add it to §13.
2. **[non-blocking] A connectivity use case that §9 doesn't list.** CLAUDE.md says Blocs depend on use cases only, and F3 Open question 2 already noted that `NetworkInfo` is a core abstraction, not a use case. *Default:* add `WatchConnectivity` (one action: watch the status, current value first), which depends on `NetworkInfo` directly with no repository, and add it to §9. *Alternatives:* (a) let the cubit take `NetworkInfo` directly, as a documented exception like `Clock` in `WeatherBloc`; (b) two use cases, `CheckConnectivity` + `WatchConnectivity` (the cubit then merges them, which moves rule 4 of §6 into the cubit).
3. **[non-blocking] Lottie and launcher icons.** §15 Phase 8 lists "Lottie and app icons", and F1–F7 deferred them to Phase 8, but F9's bullets don't mention them. `assets/lottie/` is empty (no animation files exist), and launcher icons need per-flavor native assets (`flutter_launcher_icons`, the DEV badge), and CLAUDE.md asks before editing native flavor config outside Phase 1. *Default:* out of F9; a separate "Phase 8 polish" spec covers them once the Lottie files and icon artwork exist. *Alternative:* include them here (needs the assets and an OK for the native icon changes).
4. **[non-blocking] How the strip meets the status bar.** DESIGN.md says "under the status bar" (§5.1) and "above the tab content (below status bar)" (§6.3), but it doesn't say what fills the status-bar area or how routes below avoid a second top inset. The artboards couldn't be checked. *Default:* the status-bar area keeps the page background (`bg`). The strip sits right under it. While the strip is visible, routes get their top padding and view padding removed, and the handover follows the slide animation. The mechanism (an optional `topInset` on `OfflineBanner`, or the host animating padding) is the plan's choice, keeping the existing `OfflineBanner` golden unchanged where possible. *Alternative:* the strip's `offline` colour extends behind the status bar (light status-bar icons via `AnnotatedRegion`). That is a stronger signal, but it is a visual change to the banner and its golden.
5. **[non-blocking] Should connectivity change behaviour, not just show the banner?** Nothing in the docs asks for it, and F6 Open question 5 left "skip searches while offline" as an alternative. *Default:* banner only. No auto-refresh when the network returns, no skipped requests, and no Bloc listens to `ConnectivityCubit`. Requests still run and fail into the existing `NetworkFailure` UI. *Alternatives:* (a) Home / City weather send `WeatherRefreshed` on offline → online when showing cached or error content; (b) `SearchBloc` skips requests while offline and shows `SearchOfflineNotice` at once. Either one would add a use-case-level dependency on connectivity to those Blocs, plus tests.
6. **[non-blocking] The 2 dp `primary` focus ring (DESIGN.md §7).** Only text fields have one today. Material 3 shows a tonal overlay, not a ring, on focused buttons, list tiles and nav items. *Default:* add the ring through `AppTheme` component themes. `FilledButton` / `OutlinedButton` / `TextButton` / `IconButton` get a `WidgetStateProperty` side (2 dp `primary` when focused). List tiles, nav bar / rail destinations, cards with `InkWell` and checkbox/radio rows keep Material's focus overlay, tinted `primary` through `focusColor`. Existing goldens are unaffected (nothing is focused in them). *Alternative:* a custom focus decorator on every focusable widget (more code), or accept Material's overlay everywhere and amend DESIGN.md §7.
7. **[non-blocking] One banner text everywhere.** DESIGN.md §5.1 gives one text, "You're offline · Showing saved weather". F6 recorded that the `SearchOffline` artboard shows "You're offline · Search needs a connection", and "Showing saved weather" reads oddly on Settings or Onboarding. *Default:* DESIGN.md wins (it is the source of truth over the canvas), so `offlineBanner` everywhere and no new keys. *Alternative:* a route-aware text (Search and non-weather routes get "You're offline" alone, or the Search variant). That needs new keys (`offlineBannerShort`, `offlineBannerSearch`, en + hi) and a way for the host to know the current route.
8. **[non-blocking] Flapping and resume.** connectivity_plus can report no interface for a moment while switching Wi-Fi ↔ mobile, which would flash the banner. On resume, the plugin is relied on to emit any change made while backgrounded. *Default:* no debounce and no resume re-check. Every distinct status shows at once, matching "the banner reflects the device", and the slide animation softens a blip. *Alternatives:* (a) delay going offline by a short grace period (for example 1–2 s, a new `ConnectivityCubit` constant), shown immediately when going online; (b) re-run `isConnected` on `AppLifecycleState.resumed` (needs a lifecycle hook in the cubit or `App`).
9. **[non-blocking] Artboards not checked.** `.claude/docs/design/screens/*.png` does not exist, and this spec was written from DESIGN.md text only. Earlier specs read the canvas HTML instead. *Default:* DESIGN.md wins. Before building, compare `HomeOffline`, `HomeOfflineDark`, `HomeOfflineNoCache`, `SearchOffline`, `FavoritesOffline` (strip position, status-bar fill, copy) and `HomeTablet` / `FavoritesTablet` / `SettingsTablet` (strip across the rail), and flag differences.
10. **[non-blocking] Strip above modal sheets and dialogs.** Because the host sits above the navigator, the strip stays visible, and isn't covered by the scrim, when a sheet or dialog is open. DESIGN.md doesn't say. *Default:* keep it visible (connectivity is app-wide status, and the strip takes no input). *Alternative:* place the host inside each page's scaffold so overlays cover it, which means wiring it into every page instead of one place.
11. **[non-blocking] Scope of the accessibility audit fixes.** The audit may find defects in widgets owned by F2–F8 (for example a control under 48 dp or an unlabelled icon). CLAUDE.md says only build what the current spec asks for. *Default:* F9 fixes accessibility defects wherever they are, since F9 owns "Accessibility" app-wide. It changes no behaviour or public contract, and lists each fix in the summary. A fix that would change a public contract or a locked token is proposed, not made. *Alternative:* F9 only reports findings and each feature owner fixes them later.
12. **[non-blocking] Hindi for `offlineBanner`.** The existing Hindi draft "आप ऑफ़लाइन हैं · सहेजा गया मौसम दिख रहा है" shows on screen for the first time in F9, and DESIGN.md §8.2 marks all Hindi as needing native review. *Default:* keep it, and flag it for native review before merge.

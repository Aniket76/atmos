# Plan F9-cross-cutting: Cross-cutting (connectivity, shared states, flavor banner, accessibility, adaptive layout)

> Spec: .claude/specs/F9-cross-cutting.md · Written: 2026-12-04 · Status: done

## Summary
F9 adds one feature and one audit. First the feature, bottom-up: a new `features/connectivity/` folder (approved, Q1) with the `ConnectivityStatus` enum, the `WatchConnectivity` use case over core's `NetworkInfo`, and the app-wide `ConnectivityCubit` + freezed `ConnectivityState`. Then `OfflineBannerHost` (`lib/app/view/`). It sits in `MaterialApp.router.builder` inside `FlavorBanner`, shows the existing `OfflineBanner` unchanged, and hands the route's top inset to the strip. `App` creates and starts the cubit. Next comes the focus ring, set once in `AppTheme`. Then the audit: new `test/a11y/` guideline tests per screen (tap targets, labels, contrast; light and dark; phone and tablet), the missing text-scale sweeps, a reduce-motion test, and a focus/traversal-order test on the expanded `WeatherView`. Each finding is fixed in the widget that owns it. The plan reuses `OfflineBanner`, `FlavorBanner`, `AdaptiveScaffold`, `AppDurations.resolve`, the `FavoriteToggleCubit` subscription pattern, `pumpApp`, the page tests' `_MockStackRouter` + `StackRouterScope` harness, and the fixtures `pune`, `mumbai`, `london`, `bundle()` and `favorite()`.

**Main risks.** (1) Every `App` test now resolves a `ConnectivityCubit` from `getIt`. `app_test.dart`'s `setUp` must register a mock, or all its cases fail (T5). (2) `MaterialApp`'s builder output sits under `WidgetsApp`'s error `DefaultTextStyle` (red, double underline), because there is no `Material` above the navigator. The host must give the strip a `Material(type: transparency)` ancestor (T4). (3) `textContrastGuideline` on real pages can fail on things no token test sees, such as text over the hero tint or skeleton bones. Skeleton states skip contrast (spec §5). Expect a few real findings, and budget time for them in T7–T10. (4) **The spec's keyboard order "hero → hourly → AQI → details → daily" can't be met literally.** Hero, hourly, AQI and details hold no focusable control, so Tab never lands on them. T11 tests the order for screen-reader traversal (`simulatedAccessibilityTraversal`) and for Tab across the focusable controls. The default geometric semantics sort will probably read hero → AQI → hourly in two panes. If it does, the planned fix is per-pane `Semantics` sort keys (Open point 3). (5) A 2 dp `primary` ring is invisible on a `primary`-filled button (Open point 2). (6) Expected generated diffs: `injection.config.dart` and the new `connectivity_state.freezed.dart` only. No route, ARB or golden changes unless the audit forces them.

## Open points to confirm before or during the build (flagged, not silently decided)
1. **How the inset is handed over (spec Q4).** **Plan default:** `OfflineBanner` stays unchanged, so its golden and tests stay unchanged. The host runs one `TweenAnimationBuilder<double>` (0 → 1 when offline, over `AppDurations.resolve(context, AppDurations.base)` with `AppDurations.baseCurve`, the same timing as the banner's `AnimatedAlign`). Above the strip it draws a `bg` fill of height `top × t`. It gives the route `padding.top` and `viewPadding.top` of `top × (1 − t)`. The total top stays continuous, nothing jumps, and the two animations start in the same frame, so they stay in step. The fill is wrapped in an `AnnotatedRegion<SystemUiOverlayStyle>` (dark icons on the light theme, light icons on dark), because the route's `AppBar` no longer covers the status bar while the strip shows.
2. **Focus ring on filled buttons (spec Q6).** A `primary` ring on a `primary` fill can't be seen. **Plan default:** every button type gets `BorderSide(color: primary, width: 2, strokeAlign: BorderSide.strokeAlignOutside)` when focused (Filled, Outlined, Text and Icon, through their component themes). Filled buttons also keep Material's focus overlay, so the fill changes too. `ThemeData.focusColor` = `primary` at `AppTheme.focusOverlayOpacity` (0.12) for list tiles, `InkWell` cards and other overlay-only widgets. Navigation bar and rail keep their Material defaults. *Alternative:* an inner 2 dp `onPrimary` ring on filled buttons only (more visible, but not the DESIGN.md colour). Record the choice in DESIGN.md §7 (T13).
3. **Focus order (AC-4.6).** **Plan default:** "hero → hourly → AQI → details → daily" is checked as **semantics traversal order**, which is what TalkBack, VoiceOver and switch access use. Tab order is checked across the focusable controls (app bar actions → daily rows). Non-interactive cards are not made focusable, because that would add empty tab stops. If the traversal test fails, wrap `_LeftPane` and `_RightPane` (expanded only) in `Semantics(container: true, sortKey: OrdinalSortKey(0 / 1))`. Say so in the summary.
4. **Where the mock connectivity enters page tests.** **Plan default:** `pumpApp` gains an optional `ConnectivityState? connectivity`. When it is set, the builder wraps the child in `BlocProvider<ConnectivityCubit>.value(value: <static mock>)` + `OfflineBannerHost`. When it is null (every existing call), nothing changes.
5. **Spec defaults Q2–Q12 are assumed accepted** (all non-blocking): `WatchConnectivity` added to §9 (Q2). Lottie and launcher icons are out (Q3). Banner only, with no behaviour change (Q5). One banner text everywhere (Q7). No debounce and no resume re-check (Q8). The strip stays above sheets and dialogs (Q10). F9 fixes accessibility defects wherever they are (Q11). The Hindi `offlineBanner` is flagged for native review (Q12). **Q9:** before T4, open `HomeOffline`, `HomeOfflineDark`, `HomeOfflineNoCache`, `SearchOffline`, `FavoritesOffline`, `HomeTablet`, `FavoritesTablet` and `SettingsTablet` on the canvas. Check the strip position, the status-bar fill, the copy and the strip across the rail. Flag any difference instead of silently following either source.

## File map
| Path | Create / Edit | Purpose |
|---|---|---|
| `lib/features/connectivity/domain/entities/connectivity_status.dart` | Create | `ConnectivityStatus { online, offline }` |
| `lib/features/connectivity/domain/usecases/watch_connectivity_use_case.dart` | Create | `WatchConnectivity` |
| `test/features/connectivity/domain/usecases/watch_connectivity_use_case_test.dart` | Create | 100 % domain tests (spec §6 rules 1–6) |
| `lib/features/connectivity/presentation/cubit/connectivity_state.dart` (+ `.freezed.dart`) | Create | `ConnectivityState` (`unknown` / `online` / `offline`) |
| `lib/features/connectivity/presentation/cubit/connectivity_cubit.dart` | Create | `ConnectivityCubit` |
| `test/features/connectivity/presentation/cubit/connectivity_cubit_test.dart` | Create | Every row of spec §8's table |
| `lib/core/di/injection.config.dart` | Regenerated | `WatchConnectivity`, `ConnectivityCubit` |
| `test/core/di/injection_test.dart` | Edit | New `'F9 connectivity dependencies'` group |
| `lib/app/theme/app_theme.dart` | Edit | Focus ring on button themes, `iconButtonTheme`, `focusColor` |
| `test/app/theme/app_theme_test.dart`, `test/app/theme/contrast_test.dart` | Edit | Focus ring resolves; ring ≥ 3:1 |
| `test/core/widgets/app_button_test.dart`, `app_icon_button_test.dart` | Edit | Focused button paints the ring |
| `lib/app/view/offline_banner_host.dart` | Create | `OfflineBannerHost` |
| `test/app/view/offline_banner_host_test.dart` | Create | Host widget tests |
| `lib/app/app.dart` | Edit | `MultiBlocProvider` with `ConnectivityCubit`; builder wraps the host |
| `test/helpers/connectivity_helper.dart` | Create | `MockConnectivityCubit`, `connectivityCubitWith(...)` |
| `test/helpers/pump_app.dart` | Edit | Optional `connectivity` (Open point 4) |
| `test/app/app_test.dart` | Edit | Register the mock; new F9 group |
| `test/helpers/a11y.dart` | Create | `expectAccessible`, sizes, `setSurface` |
| `test/a11y/shell_a11y_test.dart`, `onboarding_a11y_test.dart`, `home_a11y_test.dart`, `city_weather_a11y_test.dart`, `day_detail_a11y_test.dart`, `search_a11y_test.dart`, `favorites_a11y_test.dart`, `settings_a11y_test.dart`, `reduce_motion_a11y_test.dart` | Create | The audit matrix (spec §5) |
| `test/features/weather/presentation/widgets/weather_view_test.dart` | Edit | Traversal and Tab order at 1194 × 834 |
| `lib/features/weather/presentation/widgets/weather_view.dart` | Edit (only if T11's test fails) | Pane sort keys (Open point 3) |
| Any widget the audit flags (+ its test), `lib/core/l10n/arb/app_{en,hi}.arb`, `lib/core/l10n/gen/*` | Edit (only on a finding) | Fixes; new labels in en + hi |
| `.claude/docs/project-overview.md`, `.claude/docs/DESIGN.md` | Edit | Record the F9 decisions |
| `lib/core/widgets/offline_banner.dart`, `flavor_banner.dart`, `lib/core/network/**`, `app_router.dart` / `.gr.dart`, every Bloc other than the new cubit, existing goldens, `drift_schemas/**`, `pubspec.yaml` | **Unchanged** | Checked in the gates |

## Packages and codegen
- **No new package.** Everything is already installed and listed in tech-stack.md: `bloc`, `flutter_bloc`, `freezed_annotation`, `injectable`, `connectivity_plus` (only behind `NetworkInfo`). Tests use `bloc_test`, `mocktail` and `flutter_test` (`meetsGuideline`, `takeAnnouncements`, `SemanticsController.simulatedAccessibilityTraversal`).
- `dart run build_runner build --delete-conflicting-outputs` after T1 (injectable use case), T2 (freezed state + injectable cubit) and in T14 (final check: no diff).
- `flutter gen-l10n` only if an audit task adds a key.
- Goldens: **no** `--update-goldens` by default. T3 and T14 run `flutter test test/goldens` to prove they are unchanged. If a fix in T7–T10 changes a widget that has a golden, update only that file and name it in the summary as an intended change.

## Tasks

### T1. Add `ConnectivityStatus` and `WatchConnectivity`  · layer: domain
- **Files:** `features/connectivity/domain/entities/connectivity_status.dart`, `features/connectivity/domain/usecases/watch_connectivity_use_case.dart`, `test/features/connectivity/domain/usecases/watch_connectivity_use_case_test.dart`, `injection.config.dart` (regenerated).
- **Do:**
  - Entity: the spec §6 enum with its doc comment, word for word. Pure Dart, no imports.
  - Use case (`@injectable`, `const new(this._networkInfo);`, `final NetworkInfo _networkInfo;`). Class doc: "Watches whether the device has a network, for the offline banner (F9). Wraps core's `NetworkInfo` directly, with no repository: it has no data to map (like `LocationRepositoryImpl` over `LocationService`)." Then `call()` with the spec doc comment ("Emits the current status first, then every change, never the same value twice in a row."):
    ```dart
    Stream<ConnectivityStatus> call() {
      StreamSubscription<bool>? changes;
      var changed = false;
      late final StreamController<ConnectivityStatus> controller;
      controller = StreamController<ConnectivityStatus>(
        onListen: () {
          // Subscribe before checking, so a change during the check isn't
          // lost; once a change has arrived, the check's answer is stale.
          changes = _networkInfo.onStatusChange.listen(
            (connected) {
              changed = true;
              controller.add(_statusOf(connected));
            },
            onError: controller.addError,
            onDone: controller.close,
          );
          _networkInfo.isConnected.then(
            (connected) {
              if (!changed) controller.add(_statusOf(connected));
            },
            onError: (Object error, StackTrace stackTrace) {
              if (!changed) controller.addError(error, stackTrace);
            },
          );
        },
        onCancel: () => changes?.cancel(),
      );
      return controller.stream.distinct();
    }

    static ConnectivityStatus _statusOf(bool connected) =>
        connected ? ConnectivityStatus.online : ConnectivityStatus.offline;
    ```
    Use `unawaited(...)` around the `.then` chain to satisfy `discarded_futures`. If adding to the controller after cancel trips the analyzer or a test, guard with `controller.isClosed` / a local `cancelled` flag. Domain may import `dart:async`, `injectable` and `core/network/network_info.dart` (a pure abstraction, as `GetCachedWeather` imports `Clock`).
  - Run build_runner.
- **Tests (`_FakeNetworkInfo implements NetworkInfo` with a `StreamController<bool>.broadcast()` for `onStatusChange` and a `Completer<bool>` for `isConnected`; collect with `stream.listen(events.add, onError: errors.add)` + `await pumpEventQueue()`):**
  - `'emits online first when the device is connected'`; `'emits offline first when it is not'`.
  - `'emits each change after the initial status'` (true, then false, true → `[online, offline, online]`).
  - `'drops a change equal to the initial status'` (check true, change true → `[online]`).
  - `'drops repeated changes'` (false, false → one `offline`).
  - `'keeps a change that arrives before the check and discards the stale check'` (change false while the completer is pending, then complete true → `[offline]` only).
  - `'forwards an error from isConnected'` (`completeError(StateError('x'))` → `errors` has it, no status).
  - `'ignores a late check error once a change has arrived'` (branch coverage).
  - `'forwards an error from the change stream and keeps listening'` (`addError`, then `true` → error plus `online`).
  - `'closes when the change stream closes'` (`await controller.close()` → the `onDone` fires).
  - `'cancelling the stream cancels the change subscription'` (`await sub.cancel()` → `changes.hasListener` false).
  - `'subscribes to changes before it checks'` (the fake records the order of the `onStatusChange` getter and the `isConnected` call → `['changes', 'check']`).
- **Covers:** spec §6 rules 1–6; AC-1.1, AC-1.2, AC-1.4 (domain side)
- **Done when:** build_runner clean; `flutter test test/features/connectivity/domain` passes; 100 % line coverage on both files.
- [x] done

### T2. Add `ConnectivityState` and `ConnectivityCubit`  · layer: presentation (cubit)
- **Files:** `features/connectivity/presentation/cubit/connectivity_state.dart` (+ `.freezed.dart`), `connectivity_cubit.dart`, `test/features/connectivity/presentation/cubit/connectivity_cubit_test.dart`, `injection.config.dart`, `test/core/di/injection_test.dart`.
- **Do:**
  - State, in the codebase's freezed style (`part 'connectivity_state.freezed.dart';`):
    ```dart
    /// What the app knows about the device's network (F9 offline banner).
    @freezed
    sealed class ConnectivityState with _$ConnectivityState {
      /// Before the first status, or after the status stream failed. The
      /// banner stays hidden, so an online start never flashes it.
      const factory unknown() = ConnectivityUnknown;

      /// The device has a network interface.
      const factory online() = ConnectivityOnline;

      /// The device has no network interface.
      const factory offline() = ConnectivityOffline;
    }
    ```
  - Cubit (`@injectable`). Doc: "App-wide connectivity for the offline banner (F9, §10). `App` creates it once and starts it. It only shows status: no Bloc listens to it, and it never triggers a fetch (spec Q5)." It has `new(this._watchConnectivity) : super(const ConnectivityState.unknown());` and `StreamSubscription<ConnectivityStatus>? _subscription;`.
    ```dart
    /// Starts following the device. A second call does nothing.
    void start() {
      if (_subscription != null) return;
      _subscription = _watchConnectivity().listen(
        (status) => emit(switch (status) {
          ConnectivityStatus.online => const ConnectivityState.online(),
          ConnectivityStatus.offline => const ConnectivityState.offline(),
        }),
        // Reported through AppBlocObserver (logged, non-fatal). The
        // subscription stays, so a later status still arrives.
        onError: (Object error, StackTrace stackTrace) {
          addError(error, stackTrace);
          emit(const ConnectivityState.unknown());
        },
      );
    }

    @override
    Future<void> close() async {
      await _subscription?.cancel();
      await super.close();
    }
    ```
    No `try/catch`, no `NetworkInfo` and no `getIt`. Note in a comment that Bloc emits the first state even when it equals the initial one, which is why "error, then offline" yields `[unknown, offline]`.
  - Run build_runner.
- **Tests (`bloc_test`, `_MockWatchConnectivity extends Mock implements WatchConnectivity`, a `StreamController<ConnectivityStatus>` per test):**
  - `'starts as unknown and emits nothing before start'`.
  - `'emits [online] when the first status is online'`; `'emits [offline] when the first status is offline'`.
  - `'emits [online, offline, online] as the network drops and returns'`.
  - `'emits nothing more for a repeated status'` (online, online → `[online]`; the use case already de-dupes, and this proves the freezed equality).
  - `'emits [online, unknown] and reports the error when the status stream fails'` (`errors: () => [isA<StateError>()]`).
  - `'emits [unknown, offline] when an error is followed by offline'`.
  - `'subscribes once when start is called twice'` (`verify(() => watch()).called(1)`).
  - `'cancels the subscription on close'` (`controller.hasListener` false after `close()`; adding afterwards throws nothing).
  - `injection_test.dart`, new group `'F9 connectivity dependencies'` (no database, so a plain `tearDown(getIt.reset)`): `'resolve WatchConnectivity'`; `'build a new ConnectivityCubit each time, starting unknown'` (not `same`, `state == const ConnectivityState.unknown()`, close both). Use `configureDependencies(configFor(Flavor.dev))` as the other groups do. If that resolves `Connectivity` lazily, nothing touches the plugin until `start()`.
- **Covers:** spec §8 table; AC-1.1, AC-1.2, AC-1.4, §13 (`isConnected` throws)
- **Done when:** build_runner clean; `flutter test test/features/connectivity test/core/di` passes; `connectivity_cubit.dart` ≥ 90 %.
- [x] done

### T3. Add the focus ring to `AppTheme`  · layer: app (theme)
- **Files:** `lib/app/theme/app_theme.dart`, `test/app/theme/app_theme_test.dart`, `test/app/theme/contrast_test.dart`, `test/core/widgets/app_button_test.dart`, `test/core/widgets/app_icon_button_test.dart`.
- **Do (Open point 2):**
  - Add `/// Opacity of the focus overlay on list tiles, cards and other ink (DESIGN.md §7). static const double focusOverlayOpacity = 0.12;` and `/// Width of the keyboard focus ring (DESIGN.md §7). static const double focusRingWidth = 2;`.
  - Add a private helper:
    ```dart
    // DESIGN.md §7: a visible 2 dp primary ring on keyboard focus, drawn
    // outside the shape so it never covers the label.
    static WidgetStateProperty<BorderSide?> _focusSide(ColorScheme scheme, {BorderSide? otherwise}) =>
        WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.focused)
            ? BorderSide(color: scheme.primary, width: focusRingWidth, strokeAlign: BorderSide.strokeAlignOutside)
            : otherwise);
    ```
  - `filledButtonTheme`: `FilledButton.styleFrom(...).copyWith(side: _focusSide(scheme))`. `outlinedButtonTheme`: drop `side:` from `styleFrom` and use `.copyWith(side: _focusSide(scheme, otherwise: BorderSide(color: scheme.outline)))`. `textButtonTheme`: `.copyWith(side: _focusSide(scheme))`. Add `iconButtonTheme: IconButtonThemeData(style: ButtonStyle(side: _focusSide(scheme)))`. `AppIconButton`'s own `IconButton.styleFrom` sets no `side`, so the theme value applies. Check this in the test.
  - `ThemeData(focusColor: scheme.primary.withValues(alpha: focusOverlayOpacity), …)`.
- **Tests:**
  - `app_theme_test.dart` (light and dark): `'button themes draw a 2 dp primary ring when focused'` (resolve `filledButtonTheme.style!.side!` for `{WidgetState.focused}` → primary, 2, outside; for `{}` → null). Do the same for text and icon. For outlined, `{}` → `outline` 1 dp. `'focusColor is primary at the focus overlay opacity'`.
  - `contrast_test.dart`: `'the focus ring (primary) is ≥ 3:1 on bg and surface'`.
  - `app_button_test.dart`: `'paints the focus ring when focused with the keyboard'`. Set `FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional` (restore it in `addTearDown`). Pump the three variants, `sendKeyEvent(LogicalKeyboardKey.tab)`, and pump. The first button's inner `Material.shape` is a `StadiumBorder` whose `side.color == primary` and `width == 2`. `app_icon_button_test.dart`: the same for `AppIconButton`.
  - Run `flutter test test/goldens`: unchanged (nothing is focused in a golden).
- **Covers:** AC-4.6 (indicator), spec §11 focus indicator, Q6
- **Done when:** `flutter test test/app/theme test/core/widgets test/goldens` passes with no golden diff.
- [x] done

### T4. Build `OfflineBannerHost`  · layer: presentation (app)
- **Files:** `lib/app/view/offline_banner_host.dart`, `test/app/view/offline_banner_host_test.dart`, `test/helpers/connectivity_helper.dart`.
- **Do (before coding, do the Q9 canvas check from Open point 5):**
  - `OfflineBannerHost` (`StatelessWidget`, `const new({required this.child, super.key});`). Doc: "Shows the app-wide offline strip (DESIGN.md §5.1) above every route. `App` puts it in `MaterialApp.builder`, inside `FlavorBanner`, so it stays put across pushes and above sheets and dialogs (spec §9). While the strip shows, it takes the status bar's place in the layout, so routes aren't padded twice."
    ```dart
    @override
    Widget build(BuildContext context) {
      // unknown and online both hide it: an online start never flashes it.
      final offline = context.select<ConnectivityCubit, bool>(
        (cubit) => cubit.state is ConnectivityOffline,
      );
      final media = MediaQuery.of(context);
      final theme = Theme.of(context);
      return TweenAnimationBuilder<double>(
        tween: Tween(end: offline ? 1 : 0),
        // Same timing as OfflineBanner's slide, so the inset handover and
        // the strip move together (zero under reduce motion).
        duration: AppDurations.resolve(context, AppDurations.base),
        curve: AppDurations.baseCurve,
        child: child,
        builder: (context, t, route) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StatusBarFill(height: media.padding.top * t, brightness: theme.brightness),
            // Above the navigator there is no Material, so the strip's text
            // would inherit WidgetsApp's error style.
            Material(type: MaterialType.transparency, child: OfflineBanner(visible: offline)),
            Expanded(
              child: MediaQuery(
                data: media.copyWith(
                  padding: media.padding.copyWith(top: media.padding.top * (1 - t)),
                  viewPadding: media.viewPadding.copyWith(top: media.viewPadding.top * (1 - t)),
                ),
                child: route!,
              ),
            ),
          ],
        ),
      );
    }
    ```
    `Tween(end: …)` with no `begin` starts at the end value on the first build, so an app that opens offline shows the strip after the first status without animating the inset from zero. That is fine: `unknown` comes first, then `offline` animates in. Private `_StatusBarFill` (`StatelessWidget`): `AnnotatedRegion<SystemUiOverlayStyle>(value: brightness == Brightness.light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light, child: ColoredBox(color: Theme.of(context).colorScheme.surface /* bg */, child: SizedBox(height: height)))`. No raw values. Every size comes from `MediaQuery` or `OfflineBanner`.
  - `test/helpers/connectivity_helper.dart`:
    ```dart
    /// A ConnectivityCubit stand-in for widget tests.
    class MockConnectivityCubit extends MockCubit<ConnectivityState> implements ConnectivityCubit;

    /// A mock that starts at [initial] and then emits [changes]. `start` is stubbed.
    MockConnectivityCubit connectivityCubitWith(ConnectivityState initial, {Stream<ConnectivityState>? changes}) { … whenListen(...); when(cubit.start).thenReturn(null); … }
    ```
- **Tests (`pumpHost(tester, cubit, {theme, locale, textScale, disableAnimations, size, topPadding = 24})`: sets `tester.view.physicalSize`, `devicePixelRatio = 1`, `tester.view.padding = FakeViewPadding(top: topPadding)` and `viewPadding` the same, with `addTearDown(tester.view.reset)`. It pumps `MaterialApp(theme, locale, l10n delegates, builder: (c, child) => BlocProvider<ConnectivityCubit>.value(value: cubit, child: OfflineBannerHost(child: child!)), home: const _Probe())`. `_Probe` is a `Scaffold` whose body is a `Builder` that writes `MediaQuery.paddingOf(context).top` and `MediaQuery.viewPaddingOf(context).top` to test variables):**
  - `'hides the strip while unknown'` and `'… while online'`: the `OfflineBanner` height is 0, `find.bySemanticsLabel("You're offline · Showing saved weather")` finds nothing (`ensureSemantics`), and the probe's top padding is 24.
  - `'shows the strip under the status-bar area while offline'`: the fill is 24 high, the strip's top equals 24, its height equals `OfflineBanner.minHeight`, and the probe's top padding and view padding are 0.
  - `'restores the route inset when the network returns'` (offline → online via a `StreamController`; after settling the probe is back at 24 and the strip is at 0).
  - `'moves the inset with the slide'`: halfway through `AppDurations.base` the strip is between 0 and 36, the probe's padding is between 0 and 24, and fill + strip + probe padding together are ≥ 24 (no jump).
  - `'switches at once under disableAnimations'` (one `pump()` after the change → final layout).
  - `'announces once per offline transition'`: online → offline → online → offline gives `takeAnnouncements()` lengths 1, 0, 1. `'does not announce again on a theme or language change'`.
  - `'shows Hindi text'` ("आप ऑफ़लाइन हैं · सहेजा गया मौसम दिख रहा है").
  - `'draws the strip text without the fallback underline'` (the strip's `RichText` style `decoration` is null or `TextDecoration.none`).
  - `'spans the full width at 390, 700 and 1194'`, with an `AdaptiveScaffold` as `home` at 700 and 1194, so the strip is above the rail: the strip width equals the view width, and the strip's bottom is ≤ the rail's top.
  - `'grows and does not overflow at text scale 2.0 on 320 × 568'` (`takeException()` null; strip height > 36). Also add the 1.3 and 1.6 sweep at 390 × 844.
  - `'uses the bg fill and light or dark status-bar icons'` (light and dark): the fill `ColoredBox.color == colorScheme.surface`; the `AnnotatedRegion` value matches.
  - `'meets the contrast guideline in light and dark'` (`meetsGuideline(textContrastGuideline)` with the strip visible).
- **Covers:** AC-1.1, AC-1.2, AC-1.4, AC-1.5, AC-1.6, AC-1.7, AC-4.3 (strip), AC-4.4 (banner), spec §5 global, §13 rows (flapping, theme or language change, 2.0 on 320)
- **Done when:** `flutter test test/app/view test/core/widgets/offline_banner_test.dart` passes; `flutter test test/goldens/core/widgets/offline_banner_golden_test.dart` passes unchanged.
- [x] done

### T5. Provide and start `ConnectivityCubit` in `App`  · layer: app
- **Files:** `lib/app/app.dart`, `test/app/app_test.dart`, `test/helpers/pump_app.dart`.
- **Do:**
  - `App.build`: replace the single `BlocProvider(create: getIt<AppSettingsCubit>…)` with
    ```dart
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AppSettingsCubit>(param1: widget.initialSettings)),
        // App-wide and eager: the status is known before the first route
        // needs it (F9).
        BlocProvider(create: (_) => getIt<ConnectivityCubit>()..start(), lazy: false),
      ],
      child: BlocBuilder<AppSettingsCubit, AppSettings>(…unchanged…),
    )
    ```
    `builder:` becomes `FlavorBanner(flavor: widget.config.flavor, child: OfflineBannerHost(child: child!))`. Update its comment: "Above the navigator, so the ribbon and the offline strip stay put across routes and above sheets; the ribbon draws over the strip." Class doc: add "follows connectivity for the offline strip". The constructor is unchanged.
  - `pump_app.dart` (Open point 4): add `ConnectivityState? connectivity`. When it is non-null, the builder returns `MediaQuery(…, child: BlocProvider<ConnectivityCubit>.value(value: connectivityCubitWith(connectivity), child: OfflineBannerHost(child: child!)))`. Update the doc.
  - `app_test.dart` `setUp`: `connectivityCubit = connectivityCubitWith(const ConnectivityState.online(), changes: connectivityStates.stream)` (a broadcast `StreamController<ConnectivityState>`, closed in `tearDown`); `getIt.registerFactory<ConnectivityCubit>(() => connectivityCubit);`. The existing cases are otherwise unchanged.
- **Tests (`app_test.dart`, new group `'Offline strip (F9)'`):**
  - `'creates and starts ConnectivityCubit once, eagerly'` (`verify(connectivityCubit.start).called(1)` after the first `pump`, before anything reads it).
  - `'shows the strip above the Home tab when offline'` (emit `offline`, `pumpAndSettle`, strip text found, `OfflineBannerHost` is an ancestor of the `Navigator` and a descendant of `FlavorBanner`).
  - `'keeps the strip on a pushed route'` (`router.push(SearchRoute())` with a registered `SearchBloc` mock in its initial state, or `OnboardingRoute(onComplete: () {})` as the existing splash test does, which needs no new mock; the strip is still found once).
  - `'hides the strip again when the network returns'`.
  - `'draws the DEV ribbon over the strip in dev'` (offline; `find.byType(Banner)` paints after the strip, because `Banner` is an ancestor of the host). `'shows the strip with no ribbon or ribbon semantics in prod'` (`find.bySemanticsLabel('DEV')` finds nothing).
  - `'sends no weather event when connectivity changes'` (AC-1.8: `clearInteractions(weatherBloc)`, emit offline → online → offline, `verifyNever(() => weatherBloc.add(any()))`).
  - `'keeps the strip visible above an open sheet'` (offline, open the Settings units sheet, the strip is still hit-testable at the top: `tester.getRect(strip).top` equals the status-bar inset, and the sheet's barrier is below it in the tree).
- **Covers:** AC-1.3, AC-1.8, AC-2.1, spec §8 (creation), §9, §13 (banner + sheet, banner + DEV)
- **Done when:** `flutter test test/app` passes; every existing page test still passes (`flutter test test/features`).
- [x] done

### T6. Add the audit helper and audit the shell and Onboarding  · layer: test (+ fixes)
- **Files:** `test/helpers/a11y.dart`, `test/a11y/shell_a11y_test.dart`, `test/a11y/onboarding_a11y_test.dart`, plus any widget fixed (and its test).
- **Do:**
  - `a11y.dart`:
    ```dart
    const phone = Size(390, 844);
    const smallPhone = Size(320, 568);
    const tablet = Size(1194, 834);
    const themes = [('light', …AppTheme.light), ('dark', …AppTheme.dark)];

    /// Sets a logical [size] at device pixel ratio 1, reset after the test.
    void setSurface(WidgetTester tester, Size size) { … }

    /// DESIGN.md §7 guidelines. Skeleton states pass contrast: false (bones
    /// aren't text).
    Future<void> expectAccessible(WidgetTester tester, {bool contrast = true}) async {
      final handle = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      if (contrast) await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    }

    /// Pumps at each DESIGN.md §7 scale and expects no overflow.
    // (Callers loop over [(phone, 1.3), (phone, 1.6), (phone, 2.0), (smallPhone, 2.0)].)
    const textScaleSweep = [...];
    ```
  - Shell: pump `AdaptiveScaffold(selectedIndex: 0, …, child: const Text('page'))` with `pumpApp(…, connectivity: const ConnectivityState.offline())` at 390 (bar), 700 (rail) and 1280 (extended), light and dark. Run `expectAccessible` for each. Run the text-scale sweep for the bar and the rail (390 and 700 at 2.0), in en and hi.
  - Onboarding: reuse `onboarding_page_test.dart`'s harness (the `OnboardingCubit` mock in `getIt`, `_MockStackRouter`). States: `idle`, `requestingLocation` (the loading button: contrast allowed, because it is a real button), `locationBlocked(LocationPermanentlyDeniedFailure)` with the sheet open, and `locationBlocked(LocationServiceDisabledFailure)` with the sheet open. Each runs in light and dark at `phone`, once with `connectivity: offline`.
  - **Finding protocol (every audit task):** when a guideline fails, fix it in the widget that owns it. Use the smallest change: a token, a `tooltip`, a `Semantics` label from ARB, or `materialTapTargetSize`. Then add a regression test to that widget's own test file and note "<screen>: <finding> → <fix>" for the build summary. A new label means a new key in `app_en.arb` + `app_hi.arb` (Hindi marked for review) and `flutter gen-l10n`. A fix that would change a public contract or a locked token is proposed to the user, not made (spec Q11). A screen with no finding is recorded as "no findings".
- **Tests:** test names follow `'<state> meets the tap target, label and contrast guidelines (<theme>, <size>)'` and `'<state> does not overflow at text scale <s> on <w>'`.
- **Covers:** AC-4.1, AC-4.2, AC-4.3, AC-4.4 (shell labels), AC-5.1 (shell with the banner), spec §5 rows Shell + Onboarding
- **Done when:** `flutter test test/a11y/shell_a11y_test.dart test/a11y/onboarding_a11y_test.dart` passes and every touched widget's own tests pass.
- [x] done

### T7. Audit Home and City weather  · layer: test (+ fixes)
- **Files:** `test/a11y/home_a11y_test.dart`, `test/a11y/city_weather_a11y_test.dart`, plus any widget fixed (and its test).
- **Do:** reuse the harness from `home_page_test.dart` / `city_weather_page_test.dart` (the `WeatherBloc` mock via `registerFactoryParam`, `FavoriteToggleCubit` mock for City weather, `testAppSettingsCubit()`, `StackRouterScope`), with `bundle()` / `pune` from `weather_fixtures.dart` and a fixed `now`. Use `pump()` plus a fixed `pump(duration)`, never `pumpAndSettle`, in skeleton states.
  - Home states, at `phone` and `tablet`, light and dark: loaded; stale (`isStale: true`); **offline with cache** (stale + `connectivity: offline`: banner, content and stale label all found); **offline no cache** (`WeatherState.error(NetworkFailure)` + `connectivity: offline`: banner + "You're offline" + Retry); `noLocation`; error 429 (`RateLimitFailure` or the codebase's 429 failure) in `Flavor.prod` (no hint) and `Flavor.dev` with `UnauthorizedFailure` (dev hint visible); loading (`contrast: false`; also expect `find.bySemanticsLabel('Loading')`).
  - Home text-scale sweep (the spec's gaps): `noLocation` and the 429 error, over `textScaleSweep`.
  - City weather, at `phone` and `tablet`, light and dark: loaded with the star off and on; at the limit (`FavoriteToggleState.ready(isAtLimit: true)`, then tap → the limit snackbar is visible, then `expectAccessible`); error.
- **Covers:** AC-1.8 (screens), AC-3.1 (Home/City use `AppLoader`/`AppErrorView`), AC-4.1–4.4, AC-4.7 (existing tests stay green), spec §5 rows Home + City weather
- **Done when:** `flutter test test/a11y/home_a11y_test.dart test/a11y/city_weather_a11y_test.dart test/features/weather` passes.
- [x] done

### T8. Audit Day detail and Search  · layer: test (+ fixes)
- **Files:** `test/a11y/day_detail_a11y_test.dart`, `test/a11y/search_a11y_test.dart`, plus any widget fixed (and its test).
- **Do:** reuse the `day_detail_page_test.dart` and `search_page_test.dart` harnesses (`SearchBloc` mock via `registerFactory`, `london` / `singapore` / `recentSearch()` from `search_fixtures.dart`).
  - Day detail, at `phone` and `tablet`, light and dark: a day with slots, and an empty day (summary only).
  - Search, at `phone`, light and dark: recents, results, no results, the offline notice **with** `connectivity: offline`, error, pick mode (`SearchPurpose.pickHomeCity` header) and empty (no recents → `EmptyStateView`). Loading uses `contrast: false`.
- **Covers:** AC-3.1 (Search uses `EmptyStateView` / `AppErrorView` / skeleton), AC-4.1–4.4, spec §5 rows Day detail + Search
- **Done when:** `flutter test test/a11y/day_detail_a11y_test.dart test/a11y/search_a11y_test.dart test/features/search test/features/weather` passes.
- [x] done

### T9. Audit Favourites and Settings  · layer: test (+ fixes)
- **Files:** `test/a11y/favorites_a11y_test.dart`, `test/a11y/settings_a11y_test.dart`, plus any widget fixed (and its test).
- **Do:** reuse the `favorites_page_test.dart` and `settings_page_test.dart` harnesses (`FavoritesCubit` / `SettingsCubit` mocks in `getIt`; `favorite(mumbai)` etc.).
  - Favourites, at `phone` and `tablet`, light and dark: list (2 items); full (10 items, header at the limit); empty; offline (items with `stale` / `refreshFailed` statuses + `connectivity: offline`). Check that the drag handle and every tile action pass `labeledTapTargetGuideline`.
  - Settings, at `phone` and `tablet`, light and dark: dev (the Developer section and its badge), prod (no section), and Hindi (`locale: Locale('hi')`). Then open the units sheet and run `expectAccessible` on the sheet.
- **Covers:** AC-3.1 (Favourites `EmptyStateView`), AC-4.1–4.4, spec §5 rows Favourites + Settings
- **Done when:** `flutter test test/a11y/favorites_a11y_test.dart test/a11y/settings_a11y_test.dart test/features/favorites test/features/settings` passes.
- [x] done

### T10. Add the reduce-motion test  · layer: test (+ fixes)
- **Files:** `test/a11y/reduce_motion_a11y_test.dart`, plus any animation fixed (and its test).
- **Do / Tests (every pump uses `pumpApp(…, disableAnimations: true)`; "settles" means one `pump()` after the trigger, then `expect(tester.hasRunningAnimations, isFalse)` and the final layout):**
  - `'the offline strip appears and leaves in one frame'` (`OfflineBannerHost` with a `connectivityCubitWith` stream).
  - `'the City weather star settles in one frame when toggled'` (the `FavoriteToggleCubit` mock emits ready(false) → ready(true); the star's `ScaleTransition` / bounce is idle).
  - `'the City weather title settles in one frame after scrolling past the hero'` (`drag` the scroll view past the hero, one `pump()`, title opacity 1).
  - `'the hero tint changes in one frame'` (emit a loaded state with another condition).
  - `'the option sheet closes in one frame'` (Settings → Units → pick: after one `pump()` plus the route's zero-length transition, the sheet is gone. If a Material route transition still runs, record it as a finding: route transitions are Flutter's, and DESIGN.md §3.9 covers our own motion only).
  - `'a Favourites drag settles in one frame'` (drag a handle and release).
  - The theme fade is already covered in `app_test.dart` (F8). Reference it; don't duplicate it.
  - If any check fails, route that animation through `AppDurations.resolve` / `resolveFor` in its widget, and add a regression test there.
- **Covers:** AC-1.7, AC-4.5
- **Done when:** `flutter test test/a11y/reduce_motion_a11y_test.dart` passes.
- [x] done

### T11. Check the focus and traversal order on the expanded `WeatherView`  · layer: presentation (weather) + test
- **Files:** `test/features/weather/presentation/widgets/weather_view_test.dart`, `lib/features/weather/presentation/widgets/weather_view.dart` (only if needed).
- **Do (Open point 3):**
  - Test `'reads hero, hourly, AQI, details and daily in that order at 1194 × 834'`: `setSurface(tablet)`, pump `WeatherView` with `bundle()` (AQI present), and `ensureSemantics`. Then `final nodes = tester.semantics.simulatedAccessibilityTraversal().toList();`. Find the index of the first node whose label matches each of these, in turn: the hero's merged label (`heroSemanticLabel`), the first hourly tile (`hourlySemanticLabel*`), AQI ("Air quality … of 5"), the first detail tile, and the first daily row ("…, opens details"). Expect the indexes to be strictly increasing.
  - Test `'moves keyboard focus through the left pane before the right'`: `alwaysTraditional` highlight. Press Tab repeatedly, collecting `FocusManager.instance.primaryFocus?.context` ancestors. The daily rows are reached in list order, and nothing in the right pane is focused before the last focusable in the left pane (today the left pane has none, so the first Tab lands on the first daily row).
  - If the traversal test fails (the expected geometric sort is hero → AQI → hourly), wrap each pane in the `WindowSizeClass.expanded` branch: `Semantics(container: true, sortKey: const OrdinalSortKey(0), child: FocusTraversalGroup(child: _LeftPane(...)))` and `OrdinalSortKey(1)` for the right pane, with the comment "// DESIGN.md §7: read the left pane, then the right, not row by row." The compact and medium layouts are unchanged. Run `flutter test test/goldens/features/weather`: the hero and other goldens stay unchanged (semantics don't paint).
  - Test `'reads the sections in the same order in one column at 390'` (regression for compact).
- **Covers:** AC-4.6 (order), AC-4.7, AC-5.1 (two panes ≥ 840)
- **Done when:** `flutter test test/features/weather/presentation/widgets` passes; goldens unchanged.
- [x] done

### T12. Review shared states, width branching and icon labels  · layer: review (no code expected)
- **Files:** none expected. Any fix goes into the owning widget and its test.
- **Do (search `lib/`, excluding generated files, and record each result for the summary):**
  - AC-3.1: `CircularProgressIndicator|LinearProgressIndicator` outside `core/widgets/app_button.dart` (the button's own loading state) → expect none. Every `WeatherState` / `SearchState` / `FavoritesState` loading branch uses `AppLoader`, every error branch `AppErrorView`, every empty branch `EmptyStateView`. Check `weather_state_view.dart`, `search_page.dart`, `favorites_page.dart` and `home_page.dart`.
  - AC-5.2: `Platform\.|defaultTargetPlatform|kIsWeb` under `lib/app/view`, `lib/core/widgets` and `lib/features/*/presentation` → expect none. (`core/monitoring/app_logger.dart` uses `defaultTargetPlatform` for console colours. It is not presentation layout. Note it and leave it.)
  - AC-4.2: every `IconButton(` / `Icon(` used as a tap target is an `AppIconButton` (required `tooltip`) or has a `tooltip` and an ARB label. Grep for `IconButton(` outside `app_icon_button.dart`. Check that no `semanticLabel:` / `tooltip:` / `Semantics(label:` is a string literal.
  - AC-2.1: `kDebugMode` appears only in doc comments (confirmed 2026-12-04).
  - AC-5.1: `adaptive_scaffold_test.dart`, `weather_view_test.dart` and the page tests already assert bar / rail / extended, two panes ≥ 840 and the 640 column. List them in the summary. T6 adds the shell-with-banner cases.
- **Covers:** AC-2.1, AC-3.1, AC-4.2, AC-5.1, AC-5.2
- **Done when:** each search result is written into the build summary; any fix has a passing test.
- [x] done

### T13. Record the F9 decisions in the docs  · layer: docs
- **Files:** `.claude/docs/project-overview.md`, `.claude/docs/DESIGN.md`.
- **Do (only what the user approved; list anything unapproved in the summary instead):**
  - Overview §4 F3 (line "The offline banner is deferred to Phase 8 (`ConnectivityCubit`)") → "The app-wide offline strip (F9, `ConnectivityCubit`) shows above it." §9: add the row `| connectivity | WatchConnectivity (current status, then changes; wraps core's NetworkInfo, no repository) |`. §10 `ConnectivityCubit` notes: "Offline banner; `unknown` / `online` / `offline`; lives in `features/connectivity/presentation/cubit/`; created and started in `App` (not lazy); no Bloc listens to it." §13: add `│       ├── connectivity/ domain/ presentation/  (WatchConnectivity, ConnectivityCubit; no data/)` and `offline_banner_host.dart` to the `app/view/` line.
  - DESIGN.md §5.1 `OfflineBanner`: "Shown app-wide by `OfflineBannerHost` in `MaterialApp.builder` (inside the DEV ribbon, above every route, sheet and dialog). The status-bar area above it keeps `bg`. While it shows, routes lose their top inset, so nothing is padded twice. The inset handover follows the slide." §4.3 component themes: the focus ring on the Filled, Outlined, Text and Icon button themes, plus `focusColor`. §7: the focus ring as built (Open point 2), and traversal order meaning screen-reader order plus Tab across controls (Open point 3). §11: `v1.12 (2026-12-04)`. F9: the app-wide strip, the focus ring and the accessibility audit (`test/a11y/`). Say which offline and tablet artboards were or weren't compared (Q9). The `offlineBanner` Hindi still needs native review. List any new keys.
- **Covers:** spec §15 docs item
- **Done when:** the docs read consistently with the code (no tests).
- [x] done

## Quality gates (final task)

### T14. Run the gates  · layer: all
- **Do (CI order):**
  1. `dart run build_runner build --delete-conflicting-outputs`, then `git status`: only the expected generated diffs (`injection.config.dart`, `connectivity_state.freezed.dart`). `app_router.gr.dart` and `drift_schemas/**` are unchanged. If T6–T10 added keys, `flutter gen-l10n` produces no further diff.
  2. `dart format --set-exit-if-changed lib test integration_test`.
  3. `flutter analyze`: 0 issues.
  4. `very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random` (or `flutter test --coverage --test-randomize-ordering-seed random` plus an lcov check where `very_good` isn't installed, as in F8). Then check `coverage/lcov.info`: `watch_connectivity_use_case.dart` 100 %, `connectivity_cubit.dart` ≥ 90 %, `offline_banner_host.dart` ≥ 90 %, overall ≥ 80 %.
  5. `flutter test test/goldens`: every existing golden is unchanged. Any intended change from an audit fix is named in the summary.
  6. `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json` and `flutter build apk --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json`.
  7. Manual device check (spec §15): airplane mode on and off shows and hides the strip on Home, Search, City weather and Settings, with no double top gap and readable status-bar icons. TalkBack/VoiceOver announces it once. Home with cache stays usable under it, and pull to refresh shows "No connection. Showing saved weather". 200 % system font on a phone. A 1194-wide emulator shows the rail and two panes with the strip across both, plus keyboard Tab showing the primary ring. Reduce motion: the strip appears with no slide.
- No integration test in F9 (Phase 9).
- **Summary must list:** each audit finding and its fix, or "no findings" per screen; T12's search results; any new ARB keys (Hindi flagged); any golden changed and why; Open points 1–3 as built; the Q9 artboard comparison result.
- [x] done (steps 6 and 7, the APK builds and the device check, still to do by hand)

## Spec coverage check
| Acceptance criterion | Task(s) |
|---|---|
| AC-1.1 offline → strip slides down under the status bar, full width, above the rail | T1, T2, T4, T5 |
| AC-1.2 online → slides up, leaves semantics | T1, T2, T4, T5 |
| AC-1.3 every route; stays across pushes (builder, inside `FlavorBanner`) | T5 (pushed route), T6–T9 (each screen with the banner) |
| AC-1.4 offline start shows it after the first status; no flash online | T1 (initial status), T2 (`unknown` first), T4 |
| AC-1.5 announced once; no repeat on theme or language; text follows the language | T4 |
| AC-1.6 no double inset; normal inset when hidden | T4 |
| AC-1.7 no slide under `disableAnimations` | T4, T10 |
| AC-1.8 no fetch or event from connectivity; Home offline with and without cache | T2 (no Bloc listens), T5 (`verifyNever`), T7 (screens) |
| AC-2.1 DEV ribbon dev-only, over the strip, `AppConfig.flavor` gate | T5, T12 |
| AC-3.1 `AppLoader` / `AppErrorView` / `EmptyStateView`, no centred spinner | T7, T8, T9, T12 |
| AC-4.1 tap targets (Android + iOS), light and dark, phone and tablet | T6, T7, T8, T9 |
| AC-4.2 labelled targets; tooltips and ARB labels | T6–T9, T12 |
| AC-4.3 text contrast per audited state, incl. the strip and the ribbon | T3 (ring), T4 (strip), T6–T9 |
| AC-4.4 no overflow at 1.3 / 1.6 / 2.0 and 2.0 on 320; §7 behaviours | T4 (banner), T6 (shell), T7 (Home gaps); existing page tests for the rest |
| AC-4.5 reduce motion for every explicit animation | T10 (+ the F8 theme-fade test) |
| AC-4.6 traversal order on the expanded `WeatherView`; visible `primary` focus indicator | T3, T11 |
| AC-4.7 merged labels unchanged | T7, T11 (existing tests green) |
| AC-5.1 bar / rail / extended; two panes ≥ 840; centred 640 elsewhere | T6, T11, T12 (existing tests listed) |
| AC-5.2 no `Platform` branching in presentation | T12 |

## Notes for the coder
- **Constructor and freezed syntax.** This codebase uses the new Dart forms: `const new(this._x);`, `new(this._x) : super(...)`, freezed `const factory online() = ConnectivityOnline;` (no class-name prefix), empty class bodies as `class X extends Y implements Z;`. Match them.
- **Dependency rule.** `ConnectivityCubit` takes `WatchConnectivity` only. Never inject `NetworkInfo`, `Connectivity` or a repository into it. Nothing outside `core/network/` and `register_module.dart` imports `connectivity_plus`. `OfflineBannerHost` reads the cubit with `context.select` and never calls `getIt`. The only `getIt` call is `App`'s `BlocProvider.create`.
- **D1 / spec Q5.** Connectivity is informational. Don't make `WeatherBloc`, `SearchBloc`, `FavoritesCubit` or any other Bloc listen to it, skip a request, or refresh on reconnect. Requests still fail into the existing `NetworkFailure` UI next to the strip.
- **D2 / D3.** The strip's text is `l10n.offlineBanner`, so a language change re-renders it with no fetch. No new strings unless the audit needs a label.
- **Exhaustive switches.** Map `ConnectivityStatus` with a `switch` expression. The host uses `state is ConnectivityOffline` in a `select`, which is a single-case test and not an `is` chain with a fallback. If review prefers it, use `switch (cubit.state) { ConnectivityOffline() => true, ConnectivityOnline() || ConnectivityUnknown() => false }`.
- **`OfflineBanner` stays unchanged** (Open point 1). Its golden and `offline_banner_test.dart` must stay green without updates.
- **Tokens.** The host uses `colorScheme.surface` (bg), `AppDurations.base` / `baseCurve` via `resolve`, and sizes from `MediaQuery`. No `Color(…)`, raw `Duration` or `EdgeInsets` literals. The theme constants (`focusRingWidth`, `focusOverlayOpacity`) live in `AppTheme` with a DESIGN.md comment.
- **Tests and getIt.** `very_good test` runs every file in one isolate. Every test that registers in `getIt` must `await getIt.reset()` in `tearDown`. Restore `tester.view` (`addTearDown(tester.view.reset)`, which also resets the fake padding), `FocusManager.instance.highlightStrategy`, `accessibilityFeaturesTestValue` and `localesTestValue`.
- **Guideline tests.** Call `tester.ensureSemantics()` (the helper does this). Skeleton states never use `pumpAndSettle` (the shimmer never settles): pump a fixed duration and pass `contrast: false`. `androidTapTargetGuideline` skips nodes touching the screen edge, so pump at the real 390 × 844 rather than a tall test surface.
- **Not in F9:** Lottie, launcher icons and the DEV icon badge; Firebase/Crashlytics; a route-aware banner text (Q7); a connectivity debounce or resume re-check (Q8); the integration test, CI and the tablet / 2.0 golden variants (Phase 9); landscape phone layouts; a "back online" snackbar. Don't edit native flavor config or `OfflineBanner`'s public API.
- **Commits** (only when asked): `feat(connectivity): add WatchConnectivity`, `feat(connectivity): add ConnectivityCubit`, `feat(theme): add the keyboard focus ring`, `feat(app): add the app-wide offline strip`, `feat(app): provide and start ConnectivityCubit`, `test(a11y): audit the shell and onboarding`, `test(a11y): audit Home and City weather`, `test(a11y): audit Day detail and Search`, `test(a11y): audit Favourites and Settings`, `test(a11y): check reduce motion`, `fix(weather): read the two panes in order` (only if T11 needs it), `docs: record F9 decisions`. Use a `fix(<feature>): …` commit for each audit fix.

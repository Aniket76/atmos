# Spec F2-onboarding: Onboarding and location permission

> Source: project-overview.md §1, §4 F2 (+ F1, F3, F6, F8 where they touch it), §5, §6 (flows 1, 8), §8, §9, §10, §11, §13, §14, §15 (Phase 4) · DESIGN.md §3.2, §3.8, §3.9, §3.10, §5.1, §5.3, §6.2, §6.7, §6.11, §7, §8.2, §8.3, §9 · CLAUDE.md "Architecture rules", "Routing", "UI rules", "Accessibility & localization" · Status: draft · Written: 2026-12-03

## 1. Goal

On first launch the user lands on one calm screen that says why the app wants their location. They then either grant it ("Use my location") or pick a home city ("Search a city instead"). Either path marks onboarding as complete, and the router carries on to the main shell (Home tab), so onboarding never shows again. If location is blocked, or the device's location services are off, a bottom sheet explains it and offers system settings, with search as the fallback. In the template, this feature demonstrates two patterns from §1: **"Device permissions and services"** (geolocator behind `LocationService`, reached only through use cases) and **"Route guards and typed route arguments"**, finishing the `OnboardingGuard` / `redirectUntil` flow that F1 started.

## 2. Scope

**In:**
- `OnboardingPage` at `/onboarding`, built in place of F1's blank placeholder (DESIGN.md §6.2): illustration, title, body, two buttons, privacy caption, and the loading state on the primary button.
- The location-access bottom sheet in two variants: permission permanently denied, and location services off (DESIGN.md §6.2).
- `OnboardingCubit` (§10), which runs the permission flow and the home-city flow.
- Domain and data for: completing onboarding (`CompleteOnboarding`), saving the home city (`SetHomeCity`), requesting location permission (`RequestLocationPermission`), and opening system settings (`OpenAppSettings`, `OpenLocationSettings`; see Open question 6).
- The `City` entity (§8), because the home city needs it.
- The location domain contract `LocationRepository` and its implementation over the existing `LocationService`.
- Resuming the pending `redirectUntil` in `OnboardingGuard` once onboarding completes.
- A typed `SearchRoute(purpose: SearchPurpose.pickHomeCity)` that returns the picked `City`. The real Search page is Phase 6 (Open question 1).
- Moving the failure → copy mapping out of `AppErrorView` into a shared `FailureCopy`, so the sheet and `AppErrorView` read copy from one place (Open question 8).
- New ARB keys (en + hi) for the onboarding body and privacy caption.
- Tests for all of the above (§14).

**Out (deferred):**
- The Search screen itself (field, debounce, results, recents, pick-mode title and helper): **F6 / Phase 6**. F2 uses only its route and result contract.
- Home, GPS fix, reverse geocoding, `GetCurrentPosition`, `CheckLocationPermission`, `GetCityFromCoordinates`, and the "Where should we look?" empty state: **F3 / Phase 5**.
- `GetHomeCity` and the Settings "Home city" row: **F8 / Phase 4** (Settings). F2 only writes the home city.
- The main shell UI (`AdaptiveScaffold`, tabs, rail): **Phase 4**, shell slice. F2 hands off to whatever `MainShellRoute` shows.
- The Lottie illustration: **Phase 8**. F2 uses the static `partly_cloudy_day.svg` (Phase 2 decision: no Lottie for now).
- A Hindi iOS permission prompt (`InfoPlist.strings`): not until the user asks (Phase 3 decision).
- The integration test `first launch → onboarding via search → Home`: **Phase 9**.
- Goldens: DESIGN.md §9 lists none for onboarding (Open question 17).

## 3. Dependencies

Already built, and assumed here:
- **Phase 2:** `Result` / `Success` / `Err`, sealed `Failure` (with the three location failures), `guardResult` / `failureFor`, `AppButton` (with `isLoading`), `AppErrorView` + `ErrorAction`, `EmptyStateView`, tokens (`AppSpacing`, `AppRadius`, `AppDurations.resolve`, `AppBreakpoints`), `context.colors` / `conditions` / `text`, `ConditionTintKey.clearDay`, l10n (`context.l10n`), `Assets.icons.weather.partlyCloudyDay` (flutter_gen), and the `pumpApp` test helper.
- **Phase 3:** `LocationService` / `GeolocatorLocationService` (`isServiceEnabled`, `requestPermission`, `openAppSettings`, `openLocationSettings`; coarse-only Android permission; English iOS usage text), `LocationPermissionStatus`, `Coordinates`, `PreferencesStore` (memory-first writes, `CacheException` on a failed disk write), `PreferenceKey.onboardingCompleted` and `PreferenceKey.homeCity`.
- **F1 (merged, PR #9):** `AppRouter` with `OnboardingRoute` (`/onboarding`, no args) and `MainShellRoute` (`/`, `initial`, guarded), `OnboardingGuard` (calls `resolver.redirectUntil(const OnboardingRoute())`, but nothing resolves it yet), `OnboardingRepository.isCompleted()`, `GetOnboardingStatus`, `OnboardingLocalDataSource.isCompleted()`, `SettingsRepository.getSettings()`, `SettingsLocalDataSource.read()`, and the placeholder `OnboardingPage` / `MainShellPage`.

Missing from the codebase, and needed by F2:
- `features/location/domain/` and `features/location/data/` hold only `.gitkeep`. There is no `City` entity and no location repository. F2 creates `City` and `LocationRepository`, and `GeocodingRepository` stays for F3/F6.
- `features/search/` is empty. There is no `SearchPage`, no `SearchRoute` and no `SearchPurpose` (Open question 1, **blocking**).
- `MainShellPage` is still a blank placeholder. After onboarding the user reaches an empty scaffold until the Phase 4 shell slice lands. That is acceptable for F2 (Open question 18).
- The artboard PNGs (`.claude/docs/design/screens/*.png`) are not in the repo. This spec was checked against the canvas artboards `Onboarding`, `OnboardingLoading`, `PermissionDenied`, `LocationServicesOff` and `SearchPickHome`, read directly from the "Weather App — UI" canvas (DESIGN.md §0).

## 4. User stories and acceptance criteria

**US-1: First launch shows onboarding.**
- AC-1.1 Given `onboardingCompleted` is unset, when the app starts, then `/onboarding` shows the title "Weather for where you are", the body copy, a primary button "Use my location" with the `my_location_rounded` icon, a secondary button "Search a city instead", and the caption "Your location is only sent to OpenWeather as coordinates to fetch weather." (DESIGN.md §6.2).
- AC-1.2 The illustration is a `radius-xl` container filled with `context.conditions.of(ConditionTintKey.clearDay).container`, centring `partly_cloudy_day.svg` at 160 dp. It is excluded from semantics.
- AC-1.3 Given the locale is `hi`, then every string on the page comes from `app_hi.arb`. The page contains no string literals.

**US-2: "Use my location", permission granted.**
- AC-2.1 Given location services are on and the user grants permission at the system prompt (or it was already granted), when they tap "Use my location", then the primary button shows its loading state until the flow finishes, `onboardingCompleted` is saved as `true`, and the router continues to the main shell (`/`). Onboarding is no longer in the stack.
- AC-2.2 While loading, a second tap on "Use my location" does nothing (`AppButton.isLoading`, plus a cubit guard).
- AC-2.3 No home city is saved on this path.
- AC-2.4 Onboarding makes no network call and takes no GPS fix. Home (F3) gets the position (Open question 4).

**US-3: "Use my location", permission declined (can ask again).**
- AC-3.1 Given the user declines at the system prompt and the platform reports `denied` (not `deniedForever`), then the page returns to idle with both buttons enabled. No sheet and no snackbar are shown, and onboarding is not completed (Open question 10).
- AC-3.2 A later tap on "Use my location" asks again (the system prompt shows if the platform allows).

**US-4: Permission permanently denied.**
- AC-4.1 Given the permission request returns `deniedForever`, then a modal bottom sheet opens with the `location_off_rounded` icon in a `surface-2` circle, the title "Location access is off", the body for `LocationPermanentlyDeniedFailure`, a primary button "Open settings" and a secondary button "Search a city".
- AC-4.2 Tapping "Open settings" closes the sheet and opens this app's page in system settings (`OpenAppSettings`). Onboarding stays on screen in idle.
- AC-4.3 Tapping "Search a city" closes the sheet and starts the home-city flow (US-6).
- AC-4.4 Dismissing the sheet (scrim tap, drag down, back) returns to idle with nothing else happening.

**US-5: Location services off.**
- AC-5.1 Given the device's location services are off, when the user taps "Use my location", then the system permission prompt is **not** shown, and the same sheet opens with the title "Location services are off", the body for `LocationServiceDisabledFailure`, a primary button "Turn on location" and a secondary button "Search a city".
- AC-5.2 "Turn on location" closes the sheet and opens the system location settings (`OpenLocationSettings`). "Search a city" and dismissal behave as in AC-4.3 and AC-4.4.

**US-6: "Search a city instead" sets the home city.**
- AC-6.1 Tapping "Search a city instead", or "Search a city" in the sheet, pushes `SearchRoute(purpose: SearchPurpose.pickHomeCity)` with `context.router.push<City>(…)`.
- AC-6.2 Given Search pops with a `City`, then `SetHomeCity(city)` saves it under `PreferenceKey.homeCity`, `CompleteOnboarding` saves `onboardingCompleted = true`, and the router continues to the main shell. Onboarding and Search are no longer in the stack.
- AC-6.3 Given Search pops with `null` (back without picking), then onboarding stays in idle and nothing is saved.
- AC-6.4 Location permission is never requested on this path.

**US-7: Completing onboarding resumes the guarded navigation.**
- AC-7.1 `OnboardingGuard` redirects with `resolver.redirectUntil(OnboardingRoute(onComplete: () => resolver.next()))`. When the page calls `onComplete`, the pending navigation to `MainShellRoute` resolves, and auto_route removes `OnboardingRoute` (Open question 3).
- AC-7.2 `onComplete` is called exactly once per onboarding run, even if the page rebuilds.
- AC-7.3 Given onboarding completed, when the app is restarted, then the guard calls `resolver.next()` and onboarding is not shown (F1 AC-4.2, still true).
- AC-7.4 Navigation uses `context.router` / the resolver only, never `Navigator.push`.

**US-8: Saving fails.**
- AC-8.1 Given `CompleteOnboarding` or `SetHomeCity` returns `Err(CacheFailure)`, then the flow still completes and the user reaches the main shell. The value is in memory for this session (`PreferencesStore` contract), so the worst case is seeing onboarding again on the next launch (Open question 15).

**US-9: Layout, text scale and themes.**
- AC-9.1 At 390 × 844 and text scale 1.0, the whole page fits with no scrolling.
- AC-9.2 At text scale 2.0 (and at 1.3 / 1.6), nothing overflows or clips. The page scrolls, and both buttons stay reachable.
- AC-9.3 On medium and expanded widths, the content is one column, at most `AppBreakpoints.maxContentWidth` (640) wide, centred, with padding 24 (medium) or 32 (expanded).
- AC-9.4 In the dark theme, every colour comes from tokens (dark `clear-day` container, `ink`, `ink-muted`, `primary`). There are no raw colours.

## 5. Screens and states

### Onboarding `/onboarding`
Artboards: `Onboarding`, `OnboardingLoading`, `PermissionDenied`, `LocationServicesOff` (DESIGN.md §6.11). The `SearchPickHome` artboard is the Phase 6 Search page in pick mode.

**Layout (compact, < 600):** `bg` scaffold, no app bar, `SafeArea`. Horizontal padding `AppSpacing.s6` (24, per DESIGN.md §6.2, not the 16 compact default). From top to bottom:
1. **Illustration:** clear-day `container`, `AppRadius.borderXl`, `partly_cloudy_day.svg` at 160 dp, centred. It takes the height left over after the content below, with a minimum of the icon plus `AppSpacing.s8` padding on each side. Below that minimum, the page scrolls (Open question 13).
2. `AppSpacing.s6` gap, then the `display` title (`displaySmall`, `Semantics(header: true)`), `AppSpacing.s3` gap, then the `body-lg` body in `ink-muted`.
3. Bottom group, with `AppSpacing.s8` bottom padding: `AppButton.primary(expanded, icon: Icons.my_location_rounded)` "Use my location", `AppSpacing.s3` gap, `AppButton.secondary(expanded)` "Search a city instead", `AppSpacing.s3` gap, then the `caption` (`bodySmall`) privacy note in `ink-muted`, centred.

**Medium (600–839) / Expanded (≥ 840):** the same column, constrained to `AppBreakpoints.maxContentWidth` and centred, with padding `AppSpacing.s6` / `AppSpacing.s8`. There is no two-pane layout. Branch with `LayoutBuilder` + `AppBreakpoints.windowSizeOf`, never on `Platform`.

**States** (from `OnboardingState`):

| State | UI |
|---|---|
| `idle` | Both buttons enabled |
| `requestingLocation` | Primary `isLoading: true` (the spinner replaces the label and the width is kept). Secondary stays enabled, as on the `OnboardingLoading` artboard |
| `locationBlocked(failure)` | Same as idle, and a `BlocListener` opens the location-access sheet for `failure` |
| `completed` | Same as idle. A `BlocListener` calls `onComplete` once |

Data-view states (loading skeleton, stale, offline, empty, error) don't apply: the page shows no remote data. Offline makes no difference to F2, because the permission flow is local. A city search while offline is Phase 6's concern.

### Location-access sheet (modal bottom sheet)
`showLocationAccessSheet(BuildContext, {required Failure failure}) → Future<ErrorAction?>` in `features/onboarding/presentation/widgets/location_access_sheet.dart`. It accepts only `LocationPermanentlyDeniedFailure` and `LocationServiceDisabledFailure` (an assert guards this).
- Shape, colour, scrim, drag handle and shadow come from `bottomSheetTheme` (`surface`, `radius-xl` top corners, `shadow-sheet`). Use `isScrollControlled: true`, `useSafeArea: true`, the same as `showOptionSheet`.
- Content is centred with horizontal padding `AppSpacing.s6`: the icon in a `surface-2` circle (canvas: 72 well, 36 icon, `ink-muted`), the `title-lg` title (`Semantics(header: true)`), the `body` text in `ink-muted`, then `AppButton.primary(expanded)` and `AppButton.secondary(expanded)` stacked with an `AppSpacing.s3` gap. It wraps in a `SingleChildScrollView` for large text.
- The icon, title, body and button labels/actions all come from `FailureCopy.of(failure, l10n)`, so this is not a second copy mapping.
- It pops with the tapped `ErrorAction` (`openAppSettings` / `enableLocationService` / `search`), or with `null` on dismissal.

### Search `/search` (route only in F2)
`SearchRoute({SearchPurpose purpose = SearchPurpose.browse})`, a root-level pushed route that returns `City?`. F2 registers the route. The page is Phase 6 (Open question 1).

## 6. Domain

All pure Dart, freezed where marked, no Flutter imports.

**New: location feature (`lib/features/location/domain/`)**
- `entities/city.dart`: `@freezed City({required String name, String? state, required String country, required double lat, required double lon})`. `country` is the ISO 3166 alpha-2 code that geocoding returns (for example `IN`), and `state` is nullable, matching the Drift tables (§11). F3 and F6 reuse this entity (Open question 16).
- `repositories/location_repository.dart`: `abstract interface class LocationRepository` with:
  - `Future<Result<bool>> isServiceEnabled();`
  - `Future<Result<LocationPermissionStatus>> requestPermission();`
  - `Future<Result<bool>> openAppSettings();`
  - `Future<Result<bool>> openLocationSettings();`
  - F3 adds `checkPermission()` and `getCurrentPosition()`.
- `usecases/request_location_permission_use_case.dart`: `@injectable class RequestLocationPermission { Future<Result<void>> call(); }`. This is the pure logic to cover at 100%:
  1. `isServiceEnabled()`: `Success(false)` → `Err(LocationServiceDisabledFailure)` **without** calling `requestPermission()`. `Err(f)` → `Err(f)`.
  2. `requestPermission()`: `granted` → `Success(null)`, `denied` → `Err(LocationPermissionDeniedFailure)`, `deniedForever` → `Err(LocationPermanentlyDeniedFailure)`, `Err(f)` → `Err(f)`.
  3. Use exhaustive `switch` on both `Result` and `LocationPermissionStatus`.
- `usecases/open_app_settings_use_case.dart`: `@injectable class OpenAppSettings { Future<Result<bool>> call(); }`. It forwards to the repository.
- `usecases/open_location_settings_use_case.dart`: `@injectable class OpenLocationSettings { Future<Result<bool>> call(); }`. It forwards to the repository.

**Changed: onboarding feature**
- `OnboardingRepository` gains `Future<Result<void>> complete();`. F1's doc comment already reserves it for F2.
- New `usecases/complete_onboarding_use_case.dart`: `@injectable class CompleteOnboarding { Future<Result<void>> call(); }`.

**Changed: settings feature**
- `SettingsRepository` gains `Future<Result<void>> setHomeCity(City city);`. This is a public contract change, flagged here; F1 noted that "Phase 4 adds the update methods".
- New `usecases/set_home_city_use_case.dart`: `@injectable class SetHomeCity { Future<Result<void>> call(City city); }`.

**New: search feature (contract only)**
- `features/search/domain/entities/search_purpose.dart`: `enum SearchPurpose { browse, pickHomeCity }`. `browse` saves a recent and opens City weather (F6); `pickHomeCity` returns the picked `City` to the caller (DESIGN.md §5.3). See Open questions 2 and 16.

**Existing, unchanged:** `Failure` (the reachable cases are the three location failures, `CacheFailure` and `UnknownFailure`), `LocationPermissionStatus` and `Coordinates` (core), and `GetOnboardingStatus`.

## 7. Data

There are no HTTP endpoints. F2 never touches the network.

**Location (`lib/features/location/data/`)**
- `repositories/location_repository_impl.dart`: `@LazySingleton(as: LocationRepository) LocationRepositoryImpl(LocationService)`. Each method is `guardResult(() => _service.x())`. A plugin `PlatformException` becomes `UnknownFailure` through `guardResult`. `LocationService` already acts as the device data source and throws typed `AppException`s, so there is no pass-through data source (Open question 7).

**Onboarding (`lib/features/onboarding/data/`)**
- `OnboardingLocalDataSource` gains `Future<void> complete() => _store.setBool(PreferenceKey.onboardingCompleted, value: true);`.
- `OnboardingRepositoryImpl.complete()` → `guardResult(_local.complete)`, so `CacheException` → `Err(CacheFailure)`.

**Settings (`lib/features/settings/data/`)**
- `models/home_city_dto.dart`: `@freezed` + `json_serializable` `HomeCityDto({required String name, String? state, required String country, required double lat, required double lon})` with `fromJson` / `toJson`. The stored JSON is `{"name":"Pune","state":"Maharashtra","country":"IN","lat":18.52,"lon":73.86}`. Settings data can't import location's data `CityDto` (CLAUDE.md), so it has its own DTO (Open question 16).
- `mappers/home_city_mapper.dart`: extensions `City.toHomeCityDto()` and `HomeCityDto.toEntity()`. Both directions, so F3/F8's `GetHomeCity` reuses them.
- `SettingsLocalDataSource` gains `Future<void> writeHomeCity(City city)`, which saves `jsonEncode(city.toHomeCityDto().toJson())` under `PreferenceKey.homeCity` through `PreferencesStore.setString`.
- `SettingsRepositoryImpl.setHomeCity(city)` → `guardResult(() => _local.writeHomeCity(city))`.
- Coordinates are stored as given. D7 rounding applies only to cache keys.

**SharedPreferences keys touched:** `onboardingCompleted` (write `true`) and `homeCity` (write JSON). Both are already in `PreferenceKey` and its allowlist, so no new key is added.

**Drift:** none. **Cache rules (D1, D7):** not applicable.

## 8. State management

**`OnboardingCubit`** (§10, `features/onboarding/presentation/cubit/onboarding_cubit.dart`, `@injectable`):
- Constructor: `RequestLocationPermission`, `CompleteOnboarding`, `SetHomeCity`, `OpenAppSettings`, `OpenLocationSettings`. Use cases only, with no repository, `LocationService` or logger.
- State (`onboarding_state.dart`, freezed sealed union):
  - `OnboardingState.idle()` (initial)
  - `OnboardingState.requestingLocation()`
  - `OnboardingState.locationBlocked(Failure failure)`, where `failure` is `LocationPermanentlyDeniedFailure` or `LocationServiceDisabledFailure`
  - `OnboardingState.completed()`
- Methods and emission sequences:

| Call | Outcome | Emits |
|---|---|---|
| `useMyLocation()` | permission granted (`Success`) → `CompleteOnboarding` (any result) | `[requestingLocation, completed]` |
| | `Err(LocationPermissionDeniedFailure)` | `[requestingLocation, idle]` |
| | `Err(LocationPermanentlyDeniedFailure)` | `[requestingLocation, locationBlocked(LocationPermanentlyDeniedFailure)]` |
| | `Err(LocationServiceDisabledFailure)` | `[requestingLocation, locationBlocked(LocationServiceDisabledFailure)]` |
| | any other `Err` (`UnknownFailure` from a plugin error, etc.) | `[requestingLocation, idle]` |
| | called while `requestingLocation` or `completed` | `[]` (ignored) |
| `homeCityPicked(City city)` | `SetHomeCity` (any result) → `CompleteOnboarding` (any result) | `[completed]` |
| | called while `completed` | `[]` |
| `openAppSettings()` | calls `OpenAppSettings`, ignores the bool and failures | `[]` |
| `openLocationSettings()` | calls `OpenLocationSettings`, ignores the bool and failures | `[]` |

- The failure handling is an exhaustive `switch` over `Failure`, with every case listed (no wildcard default). There is no `try/catch`.
- A repeat `locationBlocked` with the same failure always passes through `requestingLocation` first, so the listener fires every time and the sheet reopens on each tap.
- `useMyLocation` uses no event transformer: it's a Cubit, so the state guard replaces `droppable()`.

**Page wiring (`OnboardingPage`):** `BlocProvider(create: (_) => getIt<OnboardingCubit>())` → private `_OnboardingView`. It has two `BlocListener`s (or one, with `listenWhen`):
- `locationBlocked(failure)` → `await showLocationAccessSheet(context, failure: failure)`, then an exhaustive `switch` on the returned `ErrorAction?`: `openAppSettings` → `cubit.openAppSettings()`; `enableLocationService` → `cubit.openLocationSettings()`; `search` → `_pickHomeCity()`; `null` → nothing. `retry` and `requestLocationPermission` can't come from this sheet, so they do nothing.
- `completed` → `widget.onComplete()`.
- `_pickHomeCity()`: `final city = await context.router.push<City>(SearchRoute(purpose: SearchPurpose.pickHomeCity)); if (city != null) cubit.homeCityPicked(city);`. It checks `mounted` after the await.

No other Bloc. `AppSettingsCubit` is untouched: the home city isn't part of `AppSettings` (§8).

## 9. Navigation

- `OnboardingRoute` gains one non-serializable argument: `OnboardingPage({required VoidCallback onComplete})`. This changes F1's route contract (Open question 3).
- `OnboardingGuard.onNavigation`: the `Success(value: false)` and `Err` branches become `resolver.redirectUntil(OnboardingRoute(onComplete: resolver.next))`. The `Success(value: true)` branch is unchanged.
- New root route `AutoRoute(page: SearchRoute.page, path: '/search')`. `SearchPage({SearchPurpose purpose = SearchPurpose.browse})` returns `City?` through `context.router.maybePop<City>(city)`. In F2 the page is a placeholder (Open question 1).
- Entry: only through `OnboardingGuard` on first launch (and after a failed status read).
- Exits: `onComplete` → the guard's `resolver.next()` → `MainShellRoute`, with onboarding removed by auto_route. Android back on Onboarding (the only route in the stack) leaves the app, which is the platform default (§13).
- Generated `app_router.gr.dart` is regenerated and committed. `context.router` is the only navigation API.

## 10. Copy and localization

| Key | EN | HI | New? |
|---|---|---|---|
| `onboardingTitle` | Weather for where you are | जहाँ आप हैं, वहाँ का मौसम | existing |
| `onboardingBody` | Allow location access to see the forecast for your current spot. You can always search for any city instead. | अपनी मौजूदा जगह का पूर्वानुमान देखने के लिए लोकेशन की अनुमति दें। आप चाहें तो कभी भी कोई और शहर खोज सकते हैं। *(needs native review)* | **new** |
| `onboardingPrivacyNote` | Your location is only sent to OpenWeather as coordinates to fetch weather. | मौसम लाने के लिए आपकी लोकेशन सिर्फ़ निर्देशांक के रूप में OpenWeather को भेजी जाती है। *(needs native review)* | **new** |
| `onboardingUseLocation` | Use my location | मेरी लोकेशन इस्तेमाल करें | existing |
| `onboardingSearchInstead` | Search a city instead | इसके बजाय शहर खोजें | existing |
| `errorLocationPermanentlyDeniedTitle` | Location access is off | लोकेशन की अनुमति बंद है | existing (sheet, via `FailureCopy`) |
| `errorLocationPermanentlyDeniedBody` | Allow location for Weather in Settings, or search for a city. | सेटिंग्स में Weather को लोकेशन की अनुमति दें, या कोई शहर खोजें। | existing (Open question 9) |
| `errorLocationServiceDisabledTitle` | Location services are off | लोकेशन सेवाएँ बंद हैं | existing |
| `errorLocationServiceDisabledBody` | Turn on location to see weather where you are. | जहाँ आप हैं, वहाँ का मौसम देखने के लिए लोकेशन चालू करें। | existing (Open question 9) |
| `openSettings` | Open settings | सेटिंग्स खोलें | existing |
| `turnOnLocation` | Turn on location | लोकेशन चालू करें | existing |
| `searchCity` | Search a city | कोई शहर खोजें | existing |
| `loading` | Loading | लोड हो रहा है | existing (`AppButton` spinner label) |

- Each new key has an `@key` description in `app_en.arb`, and `test/core/l10n/arb_test.dart` must still pass (en and hi have the same keys). Run `flutter gen-l10n` and commit `lib/core/l10n/gen/`.
- The user is a native Hindi speaker and reviews `app_hi.arb`. List the two new Hindi strings in the summary.
- The system permission prompt text is native (`NSLocationWhenInUseUsageDescription`, English only by user decision). It is not an ARB string.
- Copy rules: sentence case, no exclamation marks.

## 11. Accessibility

- **Semantics:** the title and the sheet title are `Semantics(header: true)`. The illustration SVG uses `excludeFromSemantics: true` (decorative; the title carries the meaning). Buttons read their labels. While loading, the primary button reads "Use my location" plus "Loading" (`AppButton` keeps the label in the semantics tree). The sheet icon is decorative.
- **Traversal order:** title → body → "Use my location" → "Search a city instead" → privacy caption. In the sheet: title → body → primary → secondary. The modal route traps focus.
- **Tap targets:** buttons are 52 high (≥ 48). There are no icon-only buttons, so no tooltips are needed.
- **Contrast:** `ink` / `ink-muted` on `bg` and `surface` are ≥ 4.5:1 (DESIGN.md §3.1). The illustration has no text.
- **Text scale:** at 1.0 the phone layout fits without scrolling. At 1.3, 1.6 and 2.0 the illustration shrinks to its minimum, then the page scrolls. Button labels wrap inside the button (`AppButton` uses `Flexible` text) and never clip. The sheet scrolls at 2.0. DESIGN.md §7's 1.3 / 1.6 rules are for weather views and don't change this layout.
- **Reduce motion:** there is no Lottie (the SVG is static). When `MediaQuery.disableAnimations` is true, the sheet opens and closes with `AnimationStyle.noAnimation` (DESIGN.md §3.9: durations collapse to zero).
- **Focus/keyboard:** default Material focus ring from the theme (2 dp `primary`).

## 12. Decisions that apply

- **D1, D2, D5, D7:** not applicable. There is no weather fetch and no cache.
- **D3:** no OpenWeather call, and all copy comes from ARB.
- **D4:** not applicable. No times are shown.
- **D6:** not applicable.
- **CLAUDE.md, "Device/platform access only through abstractions":** geolocator stays behind `LocationService`, which is behind `LocationRepository`, which is behind the use cases. The cubit never sees `LocationService`.
- **"Blocs depend on use cases only":** `OnboardingCubit`'s constructor takes five use cases and nothing else.
- **"Domain is pure Dart":** `City`, `SearchPurpose` and the use cases import no Flutter, plugin or JSON code. `LocationPermissionStatus` and `Coordinates` come from `core/location` (pure).
- **"Features never import another feature's data/ or presentation/":** onboarding imports location's and settings' **domain** (`City`, the use cases) and search's **domain** (`SearchPurpose`) only. Settings data has its own `HomeCityDto`.
- **"Error handling":** `Result` everywhere, exhaustive switches, no `try/catch` in the cubit or widgets. Failure copy lives in one place (`FailureCopy`, used by `AppErrorView` and the sheet).
- **"Routing":** `OnboardingGuard` keeps `redirectUntil` and the page resolves it. Search is a typed route with a typed result. `context.router` only.
- **"DI":** `getIt` appears only in `BlocProvider(create:)`.
- **"No raw values in widgets":** every size is a token, or a named `static const` on the widget class (the sheet's 72/36 icon well, the 160 illustration icon), the same pattern `EmptyStateView` uses.
- **"Condition tint appears only in the hero, Day summary header and favourite icon wells":** conflicts with DESIGN.md §6.2's clear-day illustration (Open question 12).
- **"Flavor-only behaviour gated on `AppConfig.flavor`":** nothing in F2 is flavor-specific. The DEV ribbon comes from `App`.

## 13. Edge cases and errors

| Case | Behaviour |
|---|---|
| Location services off | Services are checked before the permission request → the "Location services are off" sheet, with no system prompt (US-5) |
| Declined at the prompt (`denied`) | Back to idle, silently (US-3, Open question 10) |
| `deniedForever` (iOS after the first decline; Android after the second decline or "Don't ask again") | "Location access is off" sheet (US-4). On iOS this shows straight after the user's first "Don't allow" (Open question 10) |
| Already granted before onboarding (reinstall with restored permission) | `requestPermission` returns `granted` with no prompt → complete at once |
| iOS "Allow once" | Counts as granted. On a later launch the permission may be `denied` again. Home (F3) handles that through its fallbacks, and onboarding is not shown again |
| Plugin throws (`PlatformException`) | `UnknownFailure` → idle. Nothing to show. The Bloc observer logs the state change |
| User returns from system settings | No automatic re-check. The user taps "Use my location" again (Open question 11) |
| `openAppSettings` / `openLocationSettings` returns `false` or fails | Ignored. The sheet is already closed, and the page stays in idle |
| Search popped without a city | Idle, nothing saved (AC-6.3) |
| Search picks a city while offline | Not reachable in F2: search results need the network (Phase 6) |
| `CompleteOnboarding` / `SetHomeCity` write fails | Continue to the main shell (US-8). Next launch may show onboarding again, or Home may have no home city, which leads to F3's "Where should we look?" empty state |
| Both buttons tapped in quick succession | `useMyLocation` while `requestingLocation` is ignored. `homeCityPicked` after `completed` is ignored |
| Android back on Onboarding | Exits the app (only route in the stack). The shell's pending navigation never resolves, and the next launch starts over |
| Rotation / tablet landscape | Single centred column. The illustration flexes with the height |
| Text scale 2.0 on a small phone (320 × 568) | The page scrolls, with no overflow (AC-9.2) |

**Failure → UI (DESIGN.md §8.3, through `FailureCopy`):**
- `LocationPermanentlyDeniedFailure` → sheet: "Location access is off" / §8.3 body / "Open settings" · "Search a city".
- `LocationServiceDisabledFailure` → sheet: "Location services are off" / §8.3 body / "Turn on location" · "Search a city".
- `LocationPermissionDeniedFailure` → no UI (idle).
- `CacheFailure`, `UnknownFailure` and the network failures → no UI. They can't block onboarding.

## 14. Testing requirements

**Unit: domain (100%)**
- `RequestLocationPermission`: services off → `Err(LocationServiceDisabledFailure)` and `requestPermission` never called (`verifyNever`); `isServiceEnabled` `Err` passed through; `granted` → `Success`; `denied` → `Err(LocationPermissionDeniedFailure)`; `deniedForever` → `Err(LocationPermanentlyDeniedFailure)`; `requestPermission` `Err` passed through.
- `CompleteOnboarding`, `SetHomeCity` (passes the same `City`), `OpenAppSettings`, `OpenLocationSettings`: each forwards `Success` and `Err`.
- `City`: value equality and a nullable `state`.

**Unit: data (≥ 90%)**
- `HomeCityDto`: `toJson` / `fromJson` round trip, with and without `state`. Fixture `test/fixtures/home_city.json`.
- `home_city_mapper`: `City` → DTO → `City` gives the same value.
- `SettingsLocalDataSource.writeHomeCity`: the stored string under `homeCity` equals the expected JSON (in-memory `SharedPreferencesWithCache`, as in F1); a failing store → `CacheException`.
- `SettingsRepositoryImpl.setHomeCity`: `Success`; `CacheException` → `Err(CacheFailure)`.
- `OnboardingLocalDataSource.complete`: `isCompleted()` is `true` afterwards; a failing store → `CacheException`.
- `OnboardingRepositoryImpl.complete`: `Success`; `Err(CacheFailure)`.
- `LocationRepositoryImpl` (mock `LocationService`): each method's `Success`, and a thrown `LocationServiceDisabledException` / `PlatformException` → the matching `Failure` / `UnknownFailure`.

**Bloc (≥ 90%)**, `bloc_test` for every row in the §8 table, named by behaviour, for example `'emits [requestingLocation, completed] when permission is granted'`, `'emits [requestingLocation, locationBlocked] when location services are off'`, `'emits [completed] and saves the home city when a city is picked'`, `'still completes when saving onboarding fails'`, `'ignores useMyLocation while a request is running'`, `'opens app settings without changing state'`.

**Unit: core**
- `FailureCopy.of`: icon, title, body, primary/secondary label and action for every `Failure` case (moved from `app_error_view_test.dart`). `AppErrorView` widget tests and goldens still pass **unchanged**, which proves the refactor is behaviour-neutral.

**Router**
- `onboarding_guard_test.dart` (updated): not completed / `Err` → `redirectUntil` with an `OnboardingRoute` whose `onComplete` calls `resolver.next()` when invoked (capture the argument); completed → `next()`.
- `app_router_test.dart` (updated): `SearchRoute` at `/search`; the root routes are now `OnboardingRoute`, `MainShellRoute` and `SearchRoute`.
- Router flow widget test (real `AppRouter`, fake `GetOnboardingStatus` → `false`): the first screen is onboarding; calling `onComplete` shows the main shell, and onboarding is no longer in `router.stack`.

**Widget**
- `OnboardingPage` / `_OnboardingView` (mock cubit via `MockCubit`, mock `StackRouter` through `StackRouterScope`):
  - renders every string in en and hi; there are no string literals (keys are checked through `context.l10n`);
  - `requestingLocation` → the primary button is loading and the secondary is enabled;
  - tapping primary → `useMyLocation()`; tapping secondary → `push<City>(SearchRoute(purpose: pickHomeCity))`;
  - push returns a `City` → `homeCityPicked(city)`; returns `null` → no call;
  - `locationBlocked(LocationPermanentlyDeniedFailure)` → the sheet shows the permanently-denied copy; "Open settings" → `openAppSettings()`; "Search a city" → the search push;
  - `locationBlocked(LocationServiceDisabledFailure)` → the services-off copy; "Turn on location" → `openLocationSettings()`;
  - `completed` → `onComplete` called once, and not again after a rebuild;
  - 390 × 844 at 1.0: no scrolling needed. At 2.0 on 390 × 844 and 320 × 568: no overflow exceptions, and both buttons can be scrolled into view;
  - 700 and 1194 wide: the content is ≤ 640 wide and centred;
  - dark theme pumps without errors and uses the dark clear-day container;
  - `disableAnimations: true` → the sheet is fully visible after a single pump.
- `LocationAccessSheet`: the semantics header is on the title; it pops with the right `ErrorAction`, and with `null` on dismissal; no overflow at 2.0.
- `injection_test.dart`: `OnboardingCubit`, `RequestLocationPermission`, `CompleteOnboarding`, `SetHomeCity`, `OpenAppSettings`, `OpenLocationSettings` and `LocationRepository` resolve.

**Golden:** none. DESIGN.md §9 lists no onboarding or sheet golden (Open question 17). The existing `AppErrorView` / `EmptyStateView` goldens must stay byte-identical after the `FailureCopy` refactor.

**Integration:** `first launch → onboarding via search → Home` is Phase 9 (§14). It needs the real Search page (Phase 6).

**Coverage:** domain 100%, data and cubit ≥ 90%, overall ≥ 80% (`very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`).

## 15. Definition of done

- [x] AC-1.1–1.3: onboarding page matches DESIGN.md §6.2 in en and hi, tokens only, decorative illustration
- [x] AC-2.1–2.4: "Use my location" grants → completes → main shell; loading state; double tap ignored; no home city, no GPS fix
- [x] AC-3.1–3.2: plain denial returns to idle
- [x] AC-4.1–4.4: permanently-denied sheet, "Open settings", "Search a city", dismissal
- [x] AC-5.1–5.2: services-off sheet with no system prompt, "Turn on location"
- [x] AC-6.1–6.4: search path pushes `SearchRoute(pickHomeCity)`, saves the home city and completes on a `City`, does nothing on `null`
- [x] AC-7.1–7.4: `OnboardingRoute(onComplete:)` resolves the guard's `redirectUntil`, exactly once; returning users skip onboarding
- [x] AC-8.1: write failures don't block completion
- [x] AC-9.1–9.4: fits at 1.0, scrolls without overflow at 2.0, centred ≤ 640 on tablets, dark theme from tokens
- [x] `City`, `LocationRepository` (+ impl), `RequestLocationPermission`, `OpenAppSettings`, `OpenLocationSettings`, `CompleteOnboarding`, `SetHomeCity`, `HomeCityDto` + mapper, `SearchPurpose`, `SearchRoute` added; `.gitkeep` removed from folders that now have files
- [x] `FailureCopy` extracted; `AppErrorView` behaviour and goldens unchanged
- [x] ARB: `onboardingBody`, `onboardingPrivacyNote` in en + hi (Hindi flagged for review), `flutter gen-l10n` run, generated files committed (generated and in the tree; commit pending, not requested yet)
- [x] `dart run build_runner build --delete-conflicting-outputs` produces no diff (freezed, json_serializable, injectable, `app_router.gr.dart`)
- [x] `dart format --set-exit-if-changed lib test integration_test` passes
- [x] `flutter analyze`: 0 issues
- [x] `very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random` passes; domain 100%, data and cubit ≥ 90%
- [x] `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json` still builds
- [x] `project-overview.md` §9 / §11 and DESIGN.md updated for any default below that the user accepts (new use cases, `LocationRepository`, the tint rule, sheet copy)

## 16. Open questions

1. **[blocking] The Search screen doesn't exist yet (Phase 6), but F2's second path depends on it.** "Search a city instead" must open Search in pick mode and come back with a city. *Default assumed:* follow the F1 precedent. F2 adds `SearchRoute` at `/search` with a `SearchPurpose` argument and a `City?` result, backed by a blank `@RoutePage() SearchPage` placeholder that Phase 6 fills in place. F2 implements and tests the onboarding side against a mocked router. Until Phase 6 lands, the search path can't be completed on a device: the placeholder can only be backed out of, which AC-6.3 handles. The alternative is to defer the search path (US-6, AC-4.3, AC-5.2) to Phase 6 and ship F2 with "Use my location" only. Needs explicit approval either way.
   - **Answer (user, 2026-12-03):** Use the placeholder route. Add `SearchRoute` at `/search` (`SearchPurpose` arg, `City?` result) with a blank placeholder `SearchPage` that Phase 6 fills in.
2. **[blocking] Who saves the home city when a city is picked in pick mode?** Overview F6 says Search "sets the home city instead", and DESIGN.md §6.7 says Search "sets home city in pick mode, then pops to Home". F2 says "the selected city becomes the home city, onboarding completes". *Default assumed:* Search in `pickHomeCity` mode only **returns** the picked `City` (and saves it as a recent, Phase 6). The caller persists it: `OnboardingCubit` calls `SetHomeCity` then `CompleteOnboarding`, and Settings (F8) calls `SetHomeCity`. This keeps Search unaware of onboarding and lets F2 be finished and tested before Phase 6. It fixes the Phase 6 contract, so it needs a yes. If the user prefers Search to save it, `OnboardingCubit` drops `SetHomeCity` and completes on any non-null result.
   - **Answer (user, 2026-12-03):** Caller saves it. Search only returns the `City`; `OnboardingCubit` calls `SetHomeCity` then `CompleteOnboarding`. Update the overview (F6) and DESIGN.md §6.7 wording to match.
3. **[non-blocking] How the pending `redirectUntil` is resumed.** F1 left the guard's resolver pending with nothing to resolve it. *Default:* `OnboardingRoute` gains a required, non-serializable `VoidCallback onComplete`, and the guard passes `resolver.next`, which is auto_route's documented pattern (`LoginRoute(onResult: …)`). This changes F1's route arguments (CLAUDE.md: flag route-arg changes). Deep links to `/onboarding` aren't in v1, so a required callback is safe.
4. **[non-blocking] Whether onboarding takes a GPS fix.** DESIGN.md §6.2 says the button loads "while the permission dialog / GPS fix runs", but F2 only needs the permission, and there is no preference key to keep a position in. *Default:* no fix in onboarding. The loading state covers the services check and the permission dialog, and Home (F3) gets the position with `GetCurrentPosition`. If a fix is wanted (for example, to warm the location cache), it adds `GetCurrentPosition` to F2 and a timeout state.
5. **[non-blocking] How the "services off" case is detected.** F2 lists only "permission granted" and "permanently denied". DESIGN.md §6.2 adds a services-off sheet. On iOS, a permission request with services off may not show a prompt and may report a misleading status. *Default:* `RequestLocationPermission` checks `isServiceEnabled()` first and returns `Err(LocationServiceDisabledFailure)` without prompting. It returns `Result<void>`, with the three location failures as `Err`, so the cubit reads one `Result`.
6. **[non-blocking] Use cases and a repository not in the §9 table.** F2 needs to open system settings from the sheet, but §9 has no use case for it, and §11 names only `GeocodingRepository` for location. *Default:* add `OpenAppSettings`, `OpenLocationSettings` and `LocationRepository` (device location, separate from `GeocodingRepository`) to the location feature, and update §9 / §11. `CheckLocationPermission` and `GetCurrentPosition` stay with F3, where they are first used.
7. **[non-blocking] No pass-through data source for device location.** The `LocationService` doc says "data sources use it", and the feature template has a `datasources/` layer. *Default:* `LocationRepositoryImpl` takes `LocationService` directly. It is already the device-side source, and it already throws typed `AppException`s, so a wrapper would only forward calls. If the template must always show a data source, add `DeviceLocationDataSource` as a thin forwarder.
8. **[non-blocking] Failure copy must live in one place, but the sheet needs it too.** CLAUDE.md says the §8.3 mapping "lives in one place (`AppErrorView`)", and the sheet shows the same copy and actions in a different layout. *Default:* move the private `_ErrorCopy` out of `app_error_view.dart` into a public `FailureCopy` (`lib/core/widgets/failure_copy.dart`). `AppErrorView` and `LocationAccessSheet` both read it, `AppErrorView`'s output is unchanged, and CLAUDE.md's wording becomes "lives in `FailureCopy`".
9. **[non-blocking] The sheet body copy disagrees between sources.** DESIGN.md §6.2 and the canvas say "Allow location for Weather in Settings, or search for a city **instead**.", but §8.3 / ARB omit "instead". The canvas services-off body is "Turn on location to see weather where you are, or search for a city instead.", while §8.3 / ARB say "Turn on location to see weather where you are.". *Default:* reuse the existing §8.3 keys (one source of copy, already approved in Hindi) and flag the canvas for an update. If the sheet should keep its own wording, that means two new key pairs plus a sheet-specific copy branch.
10. **[non-blocking] Plain denial, and the iOS first decline.** F2 doesn't say what happens on a plain `denied`, and on iOS the first "Don't allow" is already `deniedForever`. *Default:* `denied` → back to idle silently (there is no copy for it). `deniedForever` → the sheet every time, including straight after the first iOS decline, as F2 reads literally. The gentler alternative is to show the sheet only when the permission was already blocked **before** the tap (a `CheckLocationPermission` call first).
11. **[non-blocking] Re-checking when returning from system settings.** *Default:* no lifecycle listener. The user taps "Use my location" again. Auto-continuing on `AppLifecycleState.resumed` is nicer, but it adds a lifecycle abstraction that isn't in the docs.
12. **[non-blocking] The condition tint on onboarding conflicts with CLAUDE.md.** CLAUDE.md says the condition tint appears **only** in the hero, Day summary header and favourite icon wells. DESIGN.md §6.2 specifies a clear-day tinted illustration. *Default:* follow DESIGN.md §6.2 (`.claude/docs` outranks CLAUDE.md's defaults, and it is the more specific rule), and add "onboarding illustration" to CLAUDE.md's list.
13. **[non-blocking] Illustration size.** DESIGN.md §6.2 says "Top 55 %" and a 160 dp icon. The canvas draws a 330 px container (about 45 % with the status bar) and a 180 px icon. A literal 55 % overflows 390 × 844 with the two-line title. *Default:* 160 dp icon (DESIGN.md wins). The illustration takes the leftover height, with a minimum of the icon plus `s8` padding on each side, and the page scrolls below that. The result is about the canvas proportions at 390 × 844.
14. **[non-blocking] Sheet details only on the canvas.** DESIGN.md §6.2 gives the icon, title style, body and buttons. The canvas adds a 72 well with a 36 icon (unlike `EmptyStateView`'s 120 / 56) and leading icons on the sheet buttons (gear, my-location). *Default:* use the canvas sizes as named `static const`s on the sheet, and **no** leading button icons, because `FailureCopy` has none and DESIGN.md doesn't ask for them. Add them later if wanted, through `FailureCopy`.
15. **[non-blocking] What happens when a write fails.** None of the docs cover `CompleteOnboarding` / `SetHomeCity` failing. *Default:* continue to the main shell. `PreferencesStore` keeps the value in memory for the session. The cubit has no logger (use cases only), so the failure is not surfaced. The worst case is onboarding again on the next launch, or Home's "Where should we look?" state.
16. **[non-blocking] Where the shared types live.** *Default:* `City` → `features/location/domain/entities/city.dart` (`country` = ISO alpha-2 code). `SearchPurpose` → `features/search/domain/entities/search_purpose.dart` (DESIGN.md §5.3 names it, and onboarding may import another feature's domain but not its presentation). The home-city JSON uses settings' own `HomeCityDto`, because settings data can't import location's `CityDto`.
17. **[non-blocking] No goldens for onboarding.** DESIGN.md §9 lists none, and §14 lists only weather, favourite and state widgets. *Default:* no new goldens, with layout covered by widget tests. Add `OnboardingPage` / `LocationAccessSheet` goldens (light + dark, phone + tablet) if the user wants them.
18. **[non-blocking] F2 lands on a blank shell.** "The user goes to Home" can't be seen until the Phase 4 shell slice and F3 exist. *Default:* F2 is done when the router reaches `MainShellRoute`. Build F2 before or alongside the shell slice of Phase 4.
19. **[non-blocking] New Hindi strings.** `onboardingBody` and `onboardingPrivacyNote` are drafts marked "needs native review". The user reviews `app_hi.arb` before merge.
20. **[non-blocking] Pick-mode helper copy (Phase 6, recorded here so it isn't lost).** DESIGN.md §5.3 says "This city will be used when location is off", while the `SearchPickHome` artboard says "This city is used when location is off.". *Default for Phase 6:* DESIGN.md wins.

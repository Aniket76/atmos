# Plan F2-onboarding: Onboarding and location permission

> Spec: .claude/specs/F2-onboarding.md · Written: 2026-12-03 · Status: done

## Summary
F2 replaces F1's blank `OnboardingPage` with the real screen and finishes the `redirectUntil` flow. The two blocking questions are answered. Search is a **placeholder `SearchRoute`** (`SearchPurpose` argument, `City?` result) that Phase 6 fills in place. The **caller saves the home city**: `OnboardingCubit` calls `SetHomeCity`, then `CompleteOnboarding`. Every non-blocking default in spec §16 (Q3–Q20) is taken as written. The build goes bottom-up: shared domain types (`City`, `SearchPurpose`) → location domain + data → onboarding `complete()` → settings `setHomeCity()` → `FailureCopy` extraction → ARB → `OnboardingCubit` → routes and guard → sheet → page → DI → docs → gates. It reuses `Result`/`guardResult`, `PreferencesStore`, `LocationService`, `AppButton`, the `_ErrorCopy` table (made public), `pumpApp`, and F1's router, guard and `app_test` harness.

**Main risks.** (1) Once `OnboardingPage` resolves `getIt<OnboardingCubit>()`, F1's `app_test.dart` breaks unless it registers a mock cubit (T12). (2) `OnboardingRoute` gets a required, non-serializable `onComplete`, so every `const OnboardingRoute()` in tests stops compiling (T10). (3) The page must fit with no scrolling at 1.0 and still scroll without overflow at 2.0. The flexible-illustration layout in T12 needs its own tests. (4) The plan adds one guard the spec table doesn't list: `useMyLocation` must not leave `completed` if a city was picked while the request was running (T9, Notes).

## Open points to confirm before or during the build (flagged, not silently decided)
1. **Non-blocking defaults Q3–Q20 are assumed accepted.** This includes the `OnboardingRoute(onComplete:)` contract change (Q3), no GPS fix (Q4), the services check first (Q5), the new use cases and `LocationRepository` (Q6), no pass-through data source (Q7), `FailureCopy` (Q8), §8.3 sheet copy (Q9), a silent `denied` (Q10), the tint exception (Q12) and no goldens (Q17). T14 edits `CLAUDE.md` (Q8 and Q12 wording) and the overview and DESIGN tables. **Ask the user once before T14 edits `CLAUDE.md`.** The Q2 doc edits (overview F6, DESIGN.md §6.7) are already approved.
2. **`FailureCopy` tests.** Spec §14 says the copy tests are "moved from `app_error_view_test.dart`", and also that `AppErrorView` tests stay "**unchanged**". **Plan default:** leave `app_error_view_test.dart` exactly as it is, because it proves the refactor is behaviour-neutral. Add a new `failure_copy_test.dart` that covers the table at unit level. The two files overlap a little, and that's accepted.
3. **Placeholder `SearchPage` body.** F1's placeholders are a bare `Scaffold()`. A bare scaffold on Search gives no visible way back on a device. **Plan default:** `Scaffold(appBar: AppBar())`. It has no strings, the back button and its tooltip come from Material, and it makes AC-6.3 reachable by hand. Use a bare `Scaffold()` if the user prefers the exact F1 precedent.
4. **Race guard (beyond the §8 table).** `homeCityPicked` can emit `completed` while `useMyLocation` is still waiting for the permission request. **Plan default:** after its awaits, `useMyLocation` emits nothing if the state is already `completed`. This adds one `bloc_test` (T9).
5. **Shared failing-preferences fake.** The new data-source write tests need a store whose writes fail. **Plan default:** add a public `FailingPreferences` in `test/helpers/failing_preferences.dart`. Leave the private copy in `preferences_store_test.dart` alone: one of its tests checks the stack trace for the name `_FailingPreferences`.

## File map
| Path | Create / Edit | Purpose |
|---|---|---|
| `lib/features/location/domain/entities/city.dart` (+ `.freezed.dart`) | Create | `City` entity (§8) |
| `lib/features/search/domain/entities/search_purpose.dart` | Create | `enum SearchPurpose { browse, pickHomeCity }` |
| `lib/features/location/domain/repositories/location_repository.dart` | Create | Device-location contract |
| `lib/features/location/domain/usecases/request_location_permission_use_case.dart` | Create | `RequestLocationPermission` (services check → request) |
| `lib/features/location/domain/usecases/open_app_settings_use_case.dart` | Create | `OpenAppSettings` |
| `lib/features/location/domain/usecases/open_location_settings_use_case.dart` | Create | `OpenLocationSettings` |
| `lib/features/location/data/repositories/location_repository_impl.dart` | Create | `@LazySingleton(as: LocationRepository)` over `LocationService` |
| `lib/features/onboarding/domain/repositories/onboarding_repository.dart` | Edit | Add `complete()` |
| `lib/features/onboarding/domain/usecases/complete_onboarding_use_case.dart` | Create | `CompleteOnboarding` |
| `lib/features/onboarding/data/datasources/onboarding_local_data_source.dart` | Edit | Add `complete()` |
| `lib/features/onboarding/data/repositories/onboarding_repository_impl.dart` | Edit | Add `complete()` |
| `lib/features/settings/data/models/home_city_dto.dart` (+ `.freezed.dart`, `.g.dart`) | Create | Stored home-city JSON |
| `lib/features/settings/data/mappers/home_city_mapper.dart` | Create | `City` ↔ `HomeCityDto` |
| `lib/features/settings/domain/repositories/settings_repository.dart` | Edit | Add `setHomeCity(City)` (public contract change, spec §6) |
| `lib/features/settings/domain/usecases/set_home_city_use_case.dart` | Create | `SetHomeCity` |
| `lib/features/settings/data/datasources/settings_local_data_source.dart` | Edit | Add `writeHomeCity(City)` |
| `lib/features/settings/data/repositories/settings_repository_impl.dart` | Edit | Add `setHomeCity` |
| `lib/core/widgets/failure_copy.dart` | Create | Public `FailureCopy` (the §8.3 table, moved) |
| `lib/core/widgets/app_error_view.dart` | Edit | Read `FailureCopy`; drop `_ErrorCopy` |
| `lib/core/error/failures.dart` | Edit | Doc: the copy lives in `FailureCopy` |
| `lib/core/l10n/arb/app_en.arb`, `app_hi.arb` | Edit | `onboardingBody`, `onboardingPrivacyNote` |
| `lib/core/l10n/gen/*` | Regenerated | `flutter gen-l10n` |
| `lib/features/onboarding/presentation/cubit/onboarding_state.dart` (+ `.freezed.dart`) | Create | Sealed state union |
| `lib/features/onboarding/presentation/cubit/onboarding_cubit.dart` | Create | `@injectable OnboardingCubit` |
| `lib/features/search/presentation/pages/search_page.dart` | Create | Placeholder `@RoutePage<City>() SearchPage` |
| `lib/app/router/app_router.dart` (+ `app_router.gr.dart`) | Edit / Regenerated | Add `SearchRoute` at `/search` |
| `lib/app/router/guards/onboarding_guard.dart` | Edit | `redirectUntil(OnboardingRoute(onComplete: resolver.next))` |
| `lib/features/onboarding/presentation/widgets/location_access_sheet.dart` | Create | `showLocationAccessSheet` + `LocationAccessSheet` |
| `lib/features/onboarding/presentation/pages/onboarding_page.dart` | Edit (rewrite) | Real page with `onComplete` |
| `lib/app/theme/extensions/condition_colors.dart` | Edit | Doc: add the onboarding illustration to the tint uses (Q12) |
| `lib/core/di/injection.config.dart` | Regenerated | New registrations |
| `.gitkeep` in `lib/features/location/{domain,data}/`, `lib/features/search/{domain,presentation}/`, `test/fixtures/` | Delete | The folders now have files (`search/data/.gitkeep` stays) |
| `test/features/location/domain/entities/city_test.dart` | Create | |
| `test/features/location/domain/usecases/request_location_permission_use_case_test.dart` | Create | |
| `test/features/location/domain/usecases/open_app_settings_use_case_test.dart` | Create | |
| `test/features/location/domain/usecases/open_location_settings_use_case_test.dart` | Create | |
| `test/features/location/data/repositories/location_repository_impl_test.dart` | Create | |
| `test/features/onboarding/domain/usecases/complete_onboarding_use_case_test.dart` | Create | |
| `test/features/onboarding/data/datasources/onboarding_local_data_source_test.dart` | Edit | `complete()` cases |
| `test/features/onboarding/data/repositories/onboarding_repository_impl_test.dart` | Edit | `complete()` cases |
| `test/helpers/failing_preferences.dart` | Create | Public store whose writes fail |
| `test/fixtures/home_city.json` | Create | Stored JSON example |
| `test/features/settings/data/models/home_city_dto_test.dart` | Create | |
| `test/features/settings/data/mappers/home_city_mapper_test.dart` | Create | |
| `test/features/settings/domain/usecases/set_home_city_use_case_test.dart` | Create | |
| `test/features/settings/data/datasources/settings_local_data_source_test.dart` | Edit | `writeHomeCity` cases |
| `test/features/settings/data/repositories/settings_repository_impl_test.dart` | Edit | `setHomeCity` cases |
| `test/core/widgets/failure_copy_test.dart` | Create | |
| `test/features/onboarding/presentation/cubit/onboarding_cubit_test.dart` | Create | |
| `test/features/search/presentation/pages/search_page_test.dart` | Create | Placeholder coverage |
| `test/app/router/guards/onboarding_guard_test.dart` | Edit | Capture `onComplete` |
| `test/app/router/app_router_test.dart` | Edit | `SearchRoute`, three root routes |
| `test/features/onboarding/presentation/widgets/location_access_sheet_test.dart` | Create | |
| `test/features/onboarding/presentation/pages/onboarding_page_test.dart` | Create | |
| `test/app/app_test.dart` | Edit | Mock `OnboardingCubit` in `getIt`, `OnboardingRoute(onComplete:)`, end-to-end completion test |
| `test/core/di/injection_test.dart` | Edit | F2 registrations |
| `.claude/docs/project-overview.md`, `.claude/docs/DESIGN.md`, `CLAUDE.md` | Edit | T14 (see Open point 1) |

## Packages and codegen
- **No new packages.** Everything F2 needs is installed and listed in tech-stack.md: `freezed`/`freezed_annotation`, `json_serializable`/`json_annotation`, `injectable`, `auto_route` 11.2.0 + `auto_route_generator` 10.6.0, `flutter_bloc`, `flutter_svg` (through flutter_gen), `bloc_test` 10.0.1, `mocktail` 1.0.5, `shared_preferences_platform_interface`.
- Run `dart run build_runner build --delete-conflicting-outputs` after T1 (freezed `City`), T3 (injectable: location), T4 (injectable), T5 (freezed + json `HomeCityDto`), T6, T9 (freezed state + injectable cubit), T10 (`app_router.gr.dart`), and once more at the end. Commit all generated output.
- Run `flutter gen-l10n` in T8 and commit `lib/core/l10n/gen/`.
- `very_good` lives at `~/.pub-cache/bin/very_good` and isn't on PATH.

## Tasks

### T1. Add the `City` entity and the `SearchPurpose` enum  · layer: domain
- **Files:** `lib/features/location/domain/entities/city.dart` (+ `city.freezed.dart`), `lib/features/search/domain/entities/search_purpose.dart`, `test/features/location/domain/entities/city_test.dart`. Delete `lib/features/location/domain/.gitkeep` and `lib/features/search/domain/.gitkeep`.
- **Do:**
  - Write `City` in the same style as `lib/core/location/coordinates.dart`: `@freezed abstract class City with _$City { const factory({required String name, String? state, required String country, required double lat, required double lon}) = _City; }`. Doc each field: `country` is the ISO 3166 alpha-2 code from geocoding (for example `IN`), and `state` is null when geocoding has none. Add a class doc saying F3 and F6 reuse it. Pure Dart: freezed_annotation only, no JSON.
  - Write `enum SearchPurpose` with `///` docs. `browse`: save a recent and open City weather (F6). `pickHomeCity`: pop with the picked `City` and let the **caller** save it (spec Q2 answer). No imports.
  - Run build_runner.
- **Tests:** `'two cities with the same values are equal'`, `'state can be null'` (and the result differs from the same city with a state), `'copyWith changes one field and keeps the others'`.
- **Covers:** spec §6 (City, SearchPurpose), DoD entity list
- **Done when:** `flutter test test/features/location/domain` passes.
- [x] done

### T2. Add the `LocationRepository` contract and the three location use cases  · layer: domain
- **Files:** `lib/features/location/domain/repositories/location_repository.dart`, `lib/features/location/domain/usecases/{request_location_permission,open_app_settings,open_location_settings}_use_case.dart`, and their three tests.
- **Do:**
  - `abstract interface class LocationRepository` with `Future<Result<bool>> isServiceEnabled();`, `Future<Result<LocationPermissionStatus>> requestPermission();`, `Future<Result<bool>> openAppSettings();`, `Future<Result<bool>> openLocationSettings();`. Add a doc saying this is device location, separate from F3/F6's `GeocodingRepository`, and that F3 adds `checkPermission()` and `getCurrentPosition()`. Import `LocationPermissionStatus` from `core/location` (pure Dart).
  - `@injectable class RequestLocationPermission { const new(this._repository); Future<Result<void>> call() async {...} }`. Use exhaustive switches only, with no `is` checks:
    ```dart
    switch (await _repository.isServiceEnabled()) {
      case Success(value: false):
        return const Result<void>.err(Failure.locationServiceDisabled());
      case Err(:final failure):
        return Result<void>.err(failure);
      case Success(value: true):
        break;
    }
    return switch (await _repository.requestPermission()) {
      Success(value: LocationPermissionStatus.granted) => const Result<void>.success(null),
      Success(value: LocationPermissionStatus.denied) => const Result<void>.err(Failure.locationPermissionDenied()),
      Success(value: LocationPermissionStatus.deniedForever) => const Result<void>.err(Failure.locationPermanentlyDenied()),
      Err(:final failure) => Result<void>.err(failure),
    };
    ```
    The doc explains that services are checked first because, on iOS, a request with services off may not prompt and may report a misleading status (Q5). Always write explicit `<void>` (see the `result_guard.dart` note on `Result<Never>`).
  - `@injectable class OpenAppSettings { const new(this._repository); Future<Result<bool>> call() => _repository.openAppSettings(); }`. `OpenLocationSettings` is the same, forwarding to `openLocationSettings()`. Doc: "true when the settings page opened".
- **Tests (mocktail `_MockLocationRepository`):**
  - `RequestLocationPermission`: `'returns LocationServiceDisabledFailure without asking when location services are off'` (`verifyNever(() => repository.requestPermission())`), `'passes on the failure when the service check fails'`, `'succeeds when permission is granted'`, `'returns LocationPermissionDeniedFailure when permission is denied'`, `'returns LocationPermanentlyDeniedFailure when permission is denied forever'`, `'passes on the failure when the permission request fails'` (`Err(Failure.unknown())`).
  - `OpenAppSettings` / `OpenLocationSettings`: `'returns true when the settings opened'`, `'returns false when they did not open'`, `'passes on the failure'`.
- **Covers:** AC-2.1, AC-3.1, AC-4.1, AC-5.1 (no prompt when services are off), AC-4.2, AC-5.2 (domain side)
- **Done when:** `flutter test test/features/location/domain` passes with 100 % line coverage of `lib/features/location/domain`.
- [x] done

### T3. Add `LocationRepositoryImpl` over `LocationService`  · layer: data
- **Files:** `lib/features/location/data/repositories/location_repository_impl.dart`, `test/features/location/data/repositories/location_repository_impl_test.dart`. Delete `lib/features/location/data/.gitkeep`.
- **Do:** `@LazySingleton(as: LocationRepository) class LocationRepositoryImpl implements LocationRepository { new(this._service); final LocationService _service; }`. Each method is `guardResult(_service.x)`, for example `Future<Result<bool>> isServiceEnabled() => guardResult(_service.isServiceEnabled);`. The class doc says there is no pass-through data source because `LocationService` already is the device-side source and already throws typed `AppException`s (Q7). Run build_runner and check that `injection.config.dart` registers `LocationRepository`.
- **Tests (mocktail `_MockLocationService`):** for each of the four methods, `'returns Success with the service value'`. Then `'maps a thrown LocationServiceDisabledException to LocationServiceDisabledFailure'` (on `requestPermission`), `'maps a PlatformException from the plugin to UnknownFailure'` (on each method, or at least `isServiceEnabled` and `openAppSettings`).
- **Covers:** spec §7 (location), edge case "Plugin throws"
- **Done when:** `flutter test test/features/location` passes, with ≥ 90 % coverage of `lib/features/location/data` (aim for 100 %).
- [x] done

### T4. Add `complete()` to onboarding (contract, use case, data source, repository)  · layer: domain + data
Domain and data share one task here because adding an abstract method to `OnboardingRepository` doesn't compile until `OnboardingRepositoryImpl` implements it.
- **Files:** `lib/features/onboarding/domain/repositories/onboarding_repository.dart`, `lib/features/onboarding/domain/usecases/complete_onboarding_use_case.dart`, `lib/features/onboarding/data/datasources/onboarding_local_data_source.dart`, `lib/features/onboarding/data/repositories/onboarding_repository_impl.dart`, `test/helpers/failing_preferences.dart`, `test/features/onboarding/domain/usecases/complete_onboarding_use_case_test.dart`, and edits to the two existing onboarding data tests.
- **Do:**
  - Contract: add `/// Marks onboarding as finished, so it never shows again. Future<Result<void>> complete();`. Replace the class doc's "F2 adds…" line.
  - `@injectable class CompleteOnboarding { const new(this._repository); Future<Result<void>> call() => _repository.complete(); }`
  - Data source: `Future<void> complete() => _store.setBool(PreferenceKey.onboardingCompleted, value: true);`. The doc says a failed disk write throws `CacheException`, but the value is still readable for this session. Update the class doc ("Reads and writes…").
  - Repository: `Future<Result<void>> complete() => guardResult(_local.complete);`
  - `test/helpers/failing_preferences.dart`: `base class FailingPreferences extends InMemorySharedPreferencesAsync { new() : super.empty(); … }`. Copy the overrides from `_FailingPreferences` in `preferences_store_test.dart` (setString, setBool, clear and any others it overrides), each throwing `PlatformException(code: 'write_failed', message: 'disk full')`. Add a doc comment. Don't edit `preferences_store_test.dart` (Open point 5).
  - Run build_runner.
- **Tests:**
  - Use case: `'completes when the repository succeeds'`, `'returns the failure when the repository fails'` (`Err(Failure.cache())`).
  - Data source (add to the existing file): `'complete saves onboardingCompleted as true'` (`isCompleted()` is true afterwards, and also on a new store built over the same in-memory platform), `'complete throws a CacheException when the write fails'` (`SharedPreferencesAsyncPlatform.instance = FailingPreferences()`).
  - Repository (add): `'complete returns Success when the data source saves'` (`Result<void>.success(null)`), `'complete returns Err(CacheFailure) when the data source throws a CacheException'` (`when(local.complete).thenThrow(const CacheException('disk'))`).
- **Covers:** AC-2.1, AC-6.2 (save), AC-7.3 (data), AC-8.1 (Err path)
- **Done when:** `flutter test test/features/onboarding` passes, with 100 % coverage of onboarding domain and ≥ 90 % of onboarding data.
- [x] done

### T5. Add `HomeCityDto` and the home-city mapper  · layer: data
- **Files:** `lib/features/settings/data/models/home_city_dto.dart` (+ `.freezed.dart`, `.g.dart`), `lib/features/settings/data/mappers/home_city_mapper.dart`, `test/fixtures/home_city.json`, `test/features/settings/data/models/home_city_dto_test.dart`, `test/features/settings/data/mappers/home_city_mapper_test.dart`. Delete `test/fixtures/.gitkeep`.
- **Do:**
  - `@freezed abstract class HomeCityDto with _$HomeCityDto { const factory({required String name, String? state, required String country, required double lat, required double lon}) = _HomeCityDto; factory fromJson(Map<String, Object?> json) => _$HomeCityDtoFromJson(json); }`, with `part 'home_city_dto.freezed.dart'; part 'home_city_dto.g.dart';`. This is the **first** freezed + json DTO in the repo. If the new constructor syntax (`factory fromJson`) trips freezed 4.0.1 or json_serializable 6.15.2, fall back to `factory HomeCityDto.fromJson(...)` only for this factory, and say so in the summary. The class doc says settings data can't import location's data layer, so it has its own DTO (Q16), and that the field names are the stored JSON keys, so **never rename a field**.
  - Mapper: `extension CityToHomeCityDto on City { HomeCityDto toHomeCityDto() => HomeCityDto(name: name, state: state, country: country, lat: lat, lon: lon); }` and `extension HomeCityDtoToEntity on HomeCityDto { City toEntity() => City(...); }`. Coordinates are stored as given: D7 rounding is only for cache keys.
  - Fixture `test/fixtures/home_city.json`: `{"name":"Pune","state":"Maharashtra","country":"IN","lat":18.52,"lon":73.86}`.
  - Run build_runner. Check that `home_city_dto.g.dart` starts with `// coverage:ignore-file` (the `build.yaml` preamble).
- **Tests:** DTO: `'reads the stored home-city JSON'` (from the fixture, `File('test/fixtures/home_city.json').readAsStringSync()`), `'writes the same JSON it reads'` (round trip equals the decoded fixture), `'round-trips a city without a state'` (`state` is null after the round trip). Mapper: `'City to DTO and back gives the same City'` (with and without `state`).
- **Covers:** spec §7 (settings JSON shape), AC-6.2 (format)
- **Done when:** `flutter test test/features/settings/data` passes.
- [x] done

### T6. Add `setHomeCity` to settings (contract, use case, data source, repository)  · layer: domain + data
Same reason as T4: changing the contract and the impl together keeps the build green. This is a **public contract change**, flagged in spec §6.
- **Files:** `lib/features/settings/domain/repositories/settings_repository.dart`, `lib/features/settings/domain/usecases/set_home_city_use_case.dart`, `lib/features/settings/data/datasources/settings_local_data_source.dart`, `lib/features/settings/data/repositories/settings_repository_impl.dart`, `test/features/settings/domain/usecases/set_home_city_use_case_test.dart`, and edits to the two existing settings data tests.
- **Do:**
  - Contract: add `/// Saves [city] as the home city, used when location is off. Future<Result<void>> setHomeCity(City city);`. Update the class doc ("Reads and saves…; Phase 4 adds the rest of the update methods").
  - `@injectable class SetHomeCity { const new(this._repository); Future<Result<void>> call(City city) => _repository.setHomeCity(city); }`
  - Data source: `Future<void> writeHomeCity(City city) => _store.setString(PreferenceKey.homeCity, jsonEncode(city.toHomeCityDto().toJson()));`. Import `dart:convert` and the mapper. Update the class doc.
  - Repository: `Future<Result<void>> setHomeCity(City city) => guardResult(() => _local.writeHomeCity(city));`
  - Run build_runner.
- **Tests:**
  - Use case: `'saves the city it is given'` (`verify(() => repository.setHomeCity(pune)).called(1)`, returns `Success`), `'returns the failure when the repository fails'`.
  - Data source (add, reusing the file's in-memory store builder): `'writeHomeCity saves the city as JSON under homeCity'`. The stored string equals `'{"name":"Pune","state":"Maharashtra","country":"IN","lat":18.52,"lon":73.86}'` exactly (field order = DTO field order). Also `'writeHomeCity throws a CacheException when the write fails'` (`FailingPreferences`).
  - Repository (add): `'setHomeCity returns Success when the data source saves'`, `'setHomeCity returns Err(CacheFailure) when the data source throws a CacheException'`. Use `registerFallbackValue(const City(...))` if `any()` is used.
- **Covers:** AC-6.2 (save), AC-8.1 (Err path)
- **Done when:** `flutter test test/features/settings` passes, with 100 % coverage of settings domain and ≥ 90 % of settings data.
- [x] done

### T7. Extract `FailureCopy` from `AppErrorView`  · layer: core (presentation)
- **Files:** `lib/core/widgets/failure_copy.dart`, `lib/core/widgets/app_error_view.dart`, `lib/core/error/failures.dart` (doc only), `test/core/widgets/failure_copy_test.dart`.
- **Do:**
  - Move `_ErrorCopy` and `_Button` from `app_error_view.dart` into `failure_copy.dart` as a public `@immutable class FailureCopy` and `typedef FailureCopyAction = ({String label, ErrorAction action});`. Keep the constructor, the `factory of(Failure failure, AppLocalizations l10n)` (the same exhaustive switch, word for word), and the fields `icon`, `title`, `body`, `primary`, `FailureCopyAction? secondary`, `devHint`. Every public member gets a `///` doc. The class doc says: "The one place a `Failure` becomes user copy (DESIGN.md §8.3). `AppErrorView` and the onboarding location sheet both read it."
  - `AppErrorView.build` uses `FailureCopy.of(failure, context.l10n)`. Nothing else changes. Move the "one place" sentence in its doc over to `FailureCopy`.
  - In `failures.dart`, change the doc line "The copy for each case lives in `AppErrorView`" to "…in `FailureCopy`".
- **Tests:** `failure_copy_test.dart` uses `lookupAppLocalizations(const Locale('en'))` (exported via `core/l10n/l10n.dart`). Build a table over **every** `Failure` case with the same expected values as `app_error_view_test.dart` (icon, title, body, primary label + action, secondary label + action or null), plus `'only UnauthorizedFailure has a dev hint'` and `'uses Hindi strings under hi'` (one location case). Name each test `'maps $failure to its copy and actions'`. **Don't edit** `app_error_view_test.dart` or the goldens (Open point 2).
- **Covers:** spec §2 (FailureCopy), §14 core unit, DoD "AppErrorView behaviour and goldens unchanged"
- **Done when:** `flutter test test/core/widgets test/goldens/core/widgets` passes with **no** `--update-goldens`, and `git diff --stat test/goldens test/core/widgets/app_error_view_test.dart` is empty.
- [x] done

### T8. Add the two onboarding ARB keys  · layer: l10n
- **Files:** `lib/core/l10n/arb/app_en.arb`, `lib/core/l10n/arb/app_hi.arb`, `lib/core/l10n/gen/*` (generated).
- **Do:** after `onboardingSearchInstead` in both files, add:
  - `app_en.arb`: `"onboardingBody": "Allow location access to see the forecast for your current spot. You can always search for any city instead."` with `"@onboardingBody": { "description": "Onboarding body under the title: why the app asks for location." }`, and `"onboardingPrivacyNote": "Your location is only sent to OpenWeather as coordinates to fetch weather."` with `"@onboardingPrivacyNote": { "description": "Onboarding caption under the buttons: what happens to the user's location. 'OpenWeather' is a product name; don't translate it." }`.
  - `app_hi.arb`, with no metadata (`arb_test` forbids it): `"onboardingBody": "अपनी मौजूदा जगह का पूर्वानुमान देखने के लिए लोकेशन की अनुमति दें। आप चाहें तो कभी भी कोई और शहर खोज सकते हैं।"`, `"onboardingPrivacyNote": "मौसम लाने के लिए आपकी लोकेशन सिर्फ़ निर्देशांक के रूप में OpenWeather को भेजी जाती है।"`. Both need native review: list them in the final summary (Q19).
  - Run `flutter gen-l10n`.
- **Tests:** the existing `test/core/l10n/arb_test.dart` and `l10n_test.dart` must pass (same keys, no `!`, sentence case).
- **Covers:** AC-1.1 (copy), AC-1.3, spec §10
- **Done when:** `flutter test test/core/l10n` passes, and `flutter gen-l10n` produces no further diff.
- [x] done

### T9. Add `OnboardingState` and `OnboardingCubit`  · layer: presentation (state)
- **Files:** `lib/features/onboarding/presentation/cubit/onboarding_state.dart` (+ `.freezed.dart`), `lib/features/onboarding/presentation/cubit/onboarding_cubit.dart`, `test/features/onboarding/presentation/cubit/onboarding_cubit_test.dart`.
- **Do:**
  - State: `@freezed sealed class OnboardingState with _$OnboardingState { const factory idle() = OnboardingIdle; const factory requestingLocation() = OnboardingRequestingLocation; const factory locationBlocked(Failure failure) = OnboardingLocationBlocked; const factory completed() = OnboardingCompleted; }`, using the same constructor style as `failures.dart`, with a `///` doc per case. The `locationBlocked` doc says `failure` is always `LocationPermanentlyDeniedFailure` or `LocationServiceDisabledFailure`.
  - Cubit: `@injectable class OnboardingCubit extends Cubit<OnboardingState> { new(this._requestLocationPermission, this._completeOnboarding, this._setHomeCity, this._openAppSettings, this._openLocationSettings) : super(const OnboardingState.idle()); }`. Constructor arguments are use cases only: no repository, no `LocationService`, no logger (spec §8). Methods:
    - `Future<void> useMyLocation() async`:
      1. Guard with an exhaustive statement switch on `state`: `OnboardingRequestingLocation() || OnboardingCompleted()` → `return`. `OnboardingIdle() || OnboardingLocationBlocked()` → continue.
      2. `emit(const OnboardingState.requestingLocation())`.
      3. `final result = await _requestLocationPermission();`
      4. **Race guard (Open point 4):** if `state` is now `OnboardingCompleted`, return (write this as a switch too).
      5. Read `result` with an exhaustive switch. `Success()` → `await _completeOnboarding();` (ignore the result, US-8), then `emit(const OnboardingState.completed())`. `Err(:final failure)` → `emit(switch (failure) { LocationPermanentlyDeniedFailure() || LocationServiceDisabledFailure() => OnboardingState.locationBlocked(failure), LocationPermissionDeniedFailure() || NetworkFailure() || ServerFailure() || UnauthorizedFailure() || NotFoundFailure() || RateLimitFailure() || CacheFailure() || UnknownFailure() => const OnboardingState.idle() })`. List every case, with no wildcard.
    - `Future<void> homeCityPicked(City city) async`: if `state` is `OnboardingCompleted`, return (switch). Then `await _setHomeCity(city);` and `await _completeOnboarding();`, ignoring both results (US-8, Q15), then `emit(const OnboardingState.completed())`.
    - `Future<void> openAppSettings() async { await _openAppSettings(); }` and the same for `openLocationSettings()`. Both ignore the bool and any failure and emit nothing.
    - Add a doc comment on each method saying *why*: for example, that a write failure still completes because `PreferencesStore` keeps the value in memory for the session.
  - No `try/catch`, no event transformer, no `is` chains. Run build_runner.
- **Tests (`bloc_test`, mocktail mocks of the five use cases; `registerFallbackValue(const City(...))`):**
  - `'emits [requestingLocation, completed] and completes onboarding when permission is granted'` (verify `CompleteOnboarding` called once, `SetHomeCity` never: AC-2.3)
  - `'still completes when saving onboarding fails'` (granted + `CompleteOnboarding` → `Err(Failure.cache())`)
  - `'emits [requestingLocation, idle] when permission is denied'` (`CompleteOnboarding` never called)
  - `'emits [requestingLocation, locationBlocked] when permission is denied forever'`
  - `'emits [requestingLocation, locationBlocked] when location services are off'`
  - `'emits [requestingLocation, idle] when the permission request fails unexpectedly'` (`UnknownFailure`)
  - `'asks again on a later tap after a denial'` (`seed: idle`, two calls → the use case is called twice: AC-3.2)
  - `'passes through requestingLocation again when blocked twice in a row'` (`seed: locationBlocked(permanentlyDenied)` → `[requestingLocation, locationBlocked(permanentlyDenied)]`)
  - `'ignores useMyLocation while a request is running'` (`seed: requestingLocation` → `[]`, use case never called)
  - `'ignores useMyLocation once completed'`
  - `'emits [completed] and saves the home city when a city is picked'` (verify `SetHomeCity(pune)` and then `CompleteOnboarding`, in order, with `verifyInOrder`)
  - `'still completes when saving the home city fails'`
  - `'ignores a picked city once completed'`
  - `'stays completed when a city is picked while the permission request runs'` (use a `Completer` for `RequestLocationPermission`; call `useMyLocation()` without awaiting it, then `homeCityPicked`, then complete the request with `Err(LocationPermissionDeniedFailure)` → `[requestingLocation, completed]` and nothing after)
  - `'opens app settings without changing state'` / `'opens location settings without changing state'` (`expect: []`, verify the call), plus one each where the use case returns `Err` (still `[]`).
- **Covers:** AC-2.1, AC-2.2 (cubit guard), AC-2.3, AC-2.4 (no position use case in the constructor), AC-3.1, AC-3.2, AC-4.1, AC-4.2, AC-5.1, AC-5.2, AC-6.2, AC-8.1
- **Done when:** `flutter test test/features/onboarding/presentation/cubit` passes with ≥ 90 % coverage (aim for 100 %) of `onboarding_cubit.dart`.
- [x] done

### T10. Add `SearchRoute`, give `OnboardingRoute` an `onComplete`, and resolve the guard  · layer: presentation (routing)
- **Files:** `lib/features/search/presentation/pages/search_page.dart`, `lib/features/onboarding/presentation/pages/onboarding_page.dart` (constructor only, body stays a placeholder until T12), `lib/app/router/guards/onboarding_guard.dart`, `lib/app/router/app_router.dart`, `lib/app/router/app_router.gr.dart` (generated), `test/features/search/presentation/pages/search_page_test.dart`, `test/app/router/guards/onboarding_guard_test.dart`, `test/app/router/app_router_test.dart`, `test/app/app_test.dart` (compile fix only). Delete `lib/features/search/presentation/.gitkeep`.
- **Do:**
  - `@RoutePage<City>() class SearchPage extends StatelessWidget { const new({this.purpose = SearchPurpose.browse, super.key}); final SearchPurpose purpose; @override Widget build(BuildContext context) => Scaffold(appBar: AppBar()); }` (Open point 3). The doc says: "Placeholder until Phase 6 builds the screen (DESIGN.md §5.3, §6.7). In `SearchPurpose.pickHomeCity` it pops with the picked `City` through `context.router.maybePop<City>(city)`, and the caller saves it." Imports: location **domain** `City`, search **domain** `SearchPurpose`.
  - `OnboardingPage`: add `required this.onComplete` to the constructor, plus the field `final VoidCallback onComplete;`, documented as: "Called once when onboarding finishes. The guard passes `resolver.next`, which resumes the pending navigation to the main shell (F1 `redirectUntil`)." Drop `const` from the page constructor only if the generator needs it (it doesn't for a `VoidCallback` field).
  - Guard: both the `Success(value: false)` and `Err` branches become `resolver.redirectUntil(OnboardingRoute(onComplete: resolver.next));`. `resolver.next` has the type `void Function([bool])`, which is assignable to `VoidCallback`. Update the class doc: the page calls `onComplete`, auto_route removes `OnboardingRoute` and the shell navigation carries on.
  - Router: add `AutoRoute(page: SearchRoute.page, path: '/search')` as a root route with no guards. Update the class doc.
  - Run build_runner. In `app_router.gr.dart`, check that `OnboardingRoute` now takes `{Key? key, required VoidCallback onComplete}` and that `SearchRoute` takes `{Key? key, SearchPurpose purpose = SearchPurpose.browse}`.
  - `app_test.dart`: change `router.push(const OnboardingRoute())` to `router.push(OnboardingRoute(onComplete: () {}))` so it compiles. The real getIt changes come in T12.
- **Tests:**
  - Guard: `setUpAll(() => registerFallbackValue(OnboardingRoute(onComplete: () {})))`. Change the two redirect tests to capture the route: `final route = verify(() => resolver.redirectUntil(captureAny())).captured.single as OnboardingRoute;`, then `route.args!.onComplete();` and `verify(() => resolver.next()).called(1)`. Names: `'redirects until onboarding, which resumes the navigation when it completes'` and `'redirects to onboarding and logs when the status cannot be read, and resumes when it completes'`. Before `onComplete` is called, `next` was never called. The "completed" test is unchanged.
  - Router: `'has search at /search with no guard'`. Rename the count test to `'has exactly the onboarding, main shell and search root routes'` (three names).
  - Search page: `'defaults to the browse purpose'` (`const SearchPage().purpose`), `'renders a page with a back-capable app bar'` (pump it via `pumpApp`, `find.byType(AppBar)`).
- **Covers:** AC-6.1 (route contract), AC-7.1, AC-7.3 (unchanged branch), AC-7.4
- **Done when:** `flutter test test/app test/features/search` passes, and build_runner gives no further diff.
- [x] done

### T11. Add the location-access sheet  · layer: presentation (widget)
- **Files:** `lib/features/onboarding/presentation/widgets/location_access_sheet.dart`, `test/features/onboarding/presentation/widgets/location_access_sheet_test.dart`.
- **Do:**
  - `Future<ErrorAction?> showLocationAccessSheet(BuildContext context, {required Failure failure})`: assert that `failure` is `LocationPermanentlyDeniedFailure` or `LocationServiceDisabledFailure`. Write the check as `switch` → bool in a local function, not an `is` chain. Then call `showModalBottomSheet<ErrorAction>(context: context, isScrollControlled: true, useSafeArea: true, sheetAnimationStyle: MediaQuery.disableAnimationsOf(context) ? AnimationStyle.noAnimation : null, builder: (_) => LocationAccessSheet(failure: failure))`. Shape, colour, scrim and drag handle come from `bottomSheetTheme`, so set no styling here.
  - `class LocationAccessSheet extends StatelessWidget { const new({required this.failure, super.key}); static const double iconWellSize = 72; static const double iconSize = 36; final Failure failure; }`. The doc cites the canvas sizes (Q14). `build`: `final copy = FailureCopy.of(failure, context.l10n);` then `SafeArea(top: false, child: SingleChildScrollView(padding: EdgeInsets.fromLTRB(AppSpacing.s6, 0, AppSpacing.s6, AppSpacing.s6), child: Column(mainAxisSize: min, children: [ _IconWell(icon: copy.icon) (circle, `colorScheme.surfaceContainer`, icon `onSurfaceVariant`, decorative: wrap in `ExcludeSemantics`), SizedBox(height: AppSpacing.s4), Semantics(header: true, child: Text(copy.title, style: context.text.titleLarge, textAlign: center)), SizedBox(height: AppSpacing.s2), Text(copy.body, style: context.text.bodyMedium?.copyWith(color: onSurfaceVariant), textAlign: center), SizedBox(height: AppSpacing.s6), AppButton.primary(label: copy.primary.label, onPressed: () => Navigator.of(context).pop(copy.primary.action), expanded: true), if secondary: SizedBox(height: AppSpacing.s3) + AppButton.secondary(... pop(secondary.action), expanded: true) ])))`. The buttons have **no** leading icons (Q14). Pop with `Navigator.of(context).pop` as `OptionSheet` does: the sheet is a modal route, not an auto_route page. Add a short comment saying so.
  - Use only tokens and the named `static const`s: no raw numbers, colours or strings.
- **Tests (`pumpApp` + a button that calls `showLocationAccessSheet` and stores the result):**
  - `'shows the permanently-denied copy and pops with openAppSettings'`, `'pops with search from the secondary button'`
  - `'shows the services-off copy and pops with enableLocationService'`
  - `'pops with null when dismissed'` (tap the scrim: `tester.tapAt(const Offset(10, 10))`)
  - `'marks the title as a header'` (`tester.getSemantics(find.text(title))` `containsSemantics(isHeader: true)`)
  - `'does not overflow at text scale 2.0'` (`textScale: 2`, 390 × 844 and 320 × 568 via `tester.view`, `expect(tester.takeException(), isNull)`)
  - `'opens fully on the first frame when animations are disabled'` (`disableAnimations: true`; after a single `pump()`, the title is visible and the sheet's `AnimationController` value is 1, or `tester.getTopLeft(find.byType(LocationAccessSheet))` is unchanged after `pumpAndSettle`)
  - `'shows the Hindi copy under hi'`
- **Covers:** AC-4.1, AC-4.2 (action), AC-4.3 (action), AC-4.4 (null), AC-5.1, AC-5.2 (action), spec §11 (header, reduce motion, text scale)
- **Done when:** `flutter test test/features/onboarding/presentation/widgets` passes.
- [x] done

### T12. Build `OnboardingPage` and wire it to the cubit, sheet and router  · layer: presentation (page)
- **Files:** `lib/features/onboarding/presentation/pages/onboarding_page.dart`, `test/features/onboarding/presentation/pages/onboarding_page_test.dart`, `test/app/app_test.dart`.
- **Do:**
  - `OnboardingPage` (StatelessWidget, `@RoutePage()`): `build` → `BlocProvider(create: (_) => getIt<OnboardingCubit>(), child: _OnboardingView(onComplete: onComplete))`. That is the only `getIt` call.
  - `_OnboardingView` is a `StatefulWidget`, so `_pickHomeCity` can check `mounted`. Its state builds `BlocListener<OnboardingCubit, OnboardingState>(listener: _onState, child: Scaffold(body: SafeArea(child: LayoutBuilder(builder: …))))`.
    - `_onState(BuildContext context, OnboardingState state)` is an exhaustive statement switch. `OnboardingLocationBlocked(:final failure)` → `unawaited(_showSheet(failure))`. `OnboardingCompleted()` → `widget.onComplete()`. `OnboardingIdle() || OnboardingRequestingLocation()` → nothing. `BlocListener` fires only on state changes, so a rebuild never calls `onComplete` again (AC-7.2).
    - `Future<void> _showSheet(Failure failure)`: `final cubit = context.read<OnboardingCubit>();` **before** the await. Then `final action = await showLocationAccessSheet(context, failure: failure); if (!mounted) return;` then an exhaustive switch over `ErrorAction?`: `openAppSettings` → `unawaited(cubit.openAppSettings())`, `enableLocationService` → `unawaited(cubit.openLocationSettings())`, `search` → `await _pickHomeCity()`, `retry || requestLocationPermission || null` → nothing. Add a comment saying this sheet never offers those two actions.
    - `Future<void> _pickHomeCity()`: `final cubit = context.read<OnboardingCubit>(); final city = await context.router.push<City>(SearchRoute(purpose: SearchPurpose.pickHomeCity)); if (!mounted || city == null) return; unawaited(cubit.homeCityPicked(city));`
  - **Layout** (DESIGN.md §6.2, spec §5): `LayoutBuilder` → `final sizeClass = AppBreakpoints.windowSizeOf(constraints.maxWidth);` → horizontal padding from a private exhaustive switch: `compact` → `AppSpacing.s6` (onboarding uses 24, not the 16 default), `medium` → `AppSpacing.s6`, `expanded` → `AppSpacing.s8`. → `Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: AppBreakpoints.maxContentWidth), child: CustomScrollView(slivers: [SliverFillRemaining(hasScrollBody: false, child: Padding(padding: EdgeInsets.fromLTRB(h, AppSpacing.s6, h, AppSpacing.s8), child: Column(crossAxisAlignment: stretch, children: [const Expanded(child: _Illustration()), SizedBox(height: AppSpacing.s6), _Header(), SizedBox(height: AppSpacing.s6), _Actions()])))])))`. `SliverFillRemaining(hasScrollBody: false)` gives the column the full viewport when it fits, so the illustration takes the leftover height. When the content is taller (text scale ≥ 1.3, small phones), the sliver grows to the column's intrinsic height, the illustration drops to its minimum and the page scrolls. **Verify this with the T12 layout tests.** If `Expanded` plus intrinsic sizing misbehaves, fall back to `LayoutBuilder` → `SingleChildScrollView` → `ConstrainedBox(minHeight: constraints.maxHeight)` → `IntrinsicHeight` → the same `Column`, and say so in the summary.
    - `_Illustration`: `static const double iconSize = 160;` and `static const double minHeight = iconSize + AppSpacing.s8 * 2;`. Build `ConstrainedBox(constraints: const BoxConstraints(minHeight: minHeight), child: DecoratedBox(decoration: BoxDecoration(color: context.conditions.of(ConditionTintKey.clearDay).container, borderRadius: AppRadius.borderXl), child: Center(child: Assets.icons.weather.partlyCloudyDay.svg(width: iconSize, height: iconSize, excludeFromSemantics: true))))`. Add a doc noting the tint exception (DESIGN.md §6.2, Q12) and that Lottie comes in Phase 8.
    - `_Header`: `Semantics(header: true, child: Text(l10n.onboardingTitle, style: context.text.displaySmall))`, then `SizedBox(height: AppSpacing.s3)`, then `Text(l10n.onboardingBody, style: context.text.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant))`.
    - `_Actions`: a `BlocBuilder<OnboardingCubit, OnboardingState>` with `buildWhen` on a change of "is requesting". Inside: `AppButton.primary(label: l10n.onboardingUseLocation, icon: Icons.my_location_rounded, expanded: true, isLoading: <state is requestingLocation, via switch>, onPressed: () => unawaited(context.read<OnboardingCubit>().useMyLocation()))`, `SizedBox(height: AppSpacing.s3)`, `AppButton.secondary(label: l10n.onboardingSearchInstead, expanded: true, onPressed: () => unawaited(_pickHomeCity()))` (pass `_pickHomeCity` down as a `VoidCallback`), `SizedBox(height: AppSpacing.s3)`, `Text(l10n.onboardingPrivacyNote, style: context.text.bodySmall?.copyWith(color: onSurfaceVariant), textAlign: TextAlign.center)`.
    - Use small private widget classes, not helper methods. Use `const` wherever possible. No literals: every string comes from `context.l10n`, every size and colour from a token or a named `static const`.
  - Update the page's class doc (drop "Placeholder…").
- **Tests (`onboarding_page_test.dart`):** `class _MockOnboardingCubit extends MockCubit<OnboardingState> implements OnboardingCubit {}` and `class _MockStackRouter extends Mock implements StackRouter {}`. In `setUp`, `getIt.registerFactory<OnboardingCubit>(() => cubit)`, and `tearDown(getIt.reset)`. Stub `useMyLocation`, `homeCityPicked`, `openAppSettings` and `openLocationSettings` with `thenAnswer((_) async {})`, because unstubbed `Future` methods return null. Stub `router.push<City>(any())` with the **exact** type argument `<City>`, and `registerFallbackValue(SearchRoute())`. Pump with `tester.pumpApp(StackRouterScope(controller: router, stateHash: 0, child: OnboardingPage(onComplete: () => completeCalls++)), …)`. Drive states with `whenListen(cubit, Stream.fromIterable([...]), initialState: const OnboardingState.idle())`. Set sizes with `tester.view.physicalSize` / `devicePixelRatio = 1` and `addTearDown(tester.view.reset)`.
  - `'shows the title, body, both buttons and the privacy note'` (en, strings from `lookupAppLocalizations(const Locale('en'))`), plus the `my_location_rounded` icon
  - `'shows every string in Hindi under hi'` (strings from `lookupAppLocalizations(const Locale('hi'))`)
  - `'marks the title as a header and leaves the illustration out of semantics'`
  - `'shows the primary button loading and keeps the secondary enabled while requesting location'` (`AppButton.isLoading` true on primary; the secondary `onPressed` is not null)
  - `'asks the cubit to use the location when the primary button is tapped'`
  - `'opens search to pick a home city when the secondary button is tapped'` (capture the pushed route: `SearchRoute` with `args!.purpose == SearchPurpose.pickHomeCity`)
  - `'hands the picked city to the cubit'` / `'does nothing when search returns no city'` (`verifyNever(() => cubit.homeCityPicked(any()))`)
  - `'opens the sheet with the permanently-denied copy when location is blocked'`; `'opens app settings from the sheet'`; `'opens search from the sheet'`
  - `'opens the sheet with the services-off copy'`; `'opens location settings from the sheet'`
  - `'does nothing when the sheet is dismissed'` (no cubit calls, no push)
  - `'calls onComplete once when onboarding completes, even after a rebuild'` (emit `completed`, then pump again with a different theme or text scale → `completeCalls == 1`)
  - `'fits a 390 × 844 phone at text scale 1.0 without scrolling'` (`tester.state<ScrollableState>(find.byType(Scrollable)).position.maxScrollExtent == 0`)
  - for (390 × 844, 320 × 568) at text scale 2.0 (and 1.3, 1.6 on 390 × 844): `'does not overflow and both buttons can be scrolled into view at text scale $scale on $size'` (`tester.takeException()` is null; `await tester.scrollUntilVisible(find.text(searchInstead), 100)` succeeds)
  - for 700 and 1194 wide: `'keeps the content at most 640 wide and centred at $width'` (the `CustomScrollView` width ≤ `AppBreakpoints.maxContentWidth`; its centre x == width / 2)
  - `'uses the dark clear-day container in the dark theme'` (`theme: AppTheme.dark()`; find a `DecoratedBox` whose `BoxDecoration.color == ConditionColors.dark.clearDay.container`)
  - `'opens the sheet fully after one frame when animations are disabled'`
- **`app_test.dart` (edit):** in `setUp`, register `getIt.registerFactory<OnboardingCubit>(() => onboardingCubit)` with a `_MockOnboardingCubit` (`when(() => onboardingCubit.state).thenReturn(const OnboardingState.idle())`, and `whenListen` with an empty stream by default), so the existing "opens onboarding first…" tests still pump. Add to `'App start screen'`:
  - `'shows the main shell and removes onboarding when onboarding completes'`: status `false`; `whenListen(onboardingCubit, Stream.value(const OnboardingState.completed()), initialState: const OnboardingState.idle())`; `pumpAndSettle` → `find.byType(MainShellPage)` finds one, `find.byType(OnboardingPage)` finds nothing, and `router.stack.map((p) => p.name)` doesn't contain `OnboardingRoute.name`. This is the end-to-end proof of AC-7.1 through the real `AppRouter` and `OnboardingGuard`. If the cubit stream emits before the listener subscribes, use a `StreamController` and add `completed` after the first `pumpAndSettle`.
- **Covers:** AC-1.1, AC-1.2, AC-1.3, AC-2.1 (UI + hand-off), AC-2.2 (`isLoading`), AC-3.1 (no sheet on idle), AC-4.1–4.4, AC-5.1, AC-5.2, AC-6.1, AC-6.2 (hand-off), AC-6.3, AC-6.4 (search path never calls `useMyLocation`; assert `verifyNever`), AC-7.1, AC-7.2, AC-9.1–9.4
- **Done when:** `flutter test test/features/onboarding test/app` passes, and `grep -rn "Navigator.push\|Color(0x\|EdgeInsets.all([0-9]" lib/features/onboarding lib/features/search` finds nothing.
- [x] done

### T13. Update the DI tests  · layer: cross-cutting
- **Files:** `test/core/di/injection_test.dart`.
- **Do:** add a group `'F2 onboarding dependencies'`: `'resolve the onboarding use cases and the location repository'` (`RequestLocationPermission`, `CompleteOnboarding`, `SetHomeCity`, `OpenAppSettings`, `OpenLocationSettings` are each `isA<…>()`; `getIt<LocationRepository>()` is `isA<LocationRepositoryImpl>()` and the same instance twice). `'build a new OnboardingCubit each time, starting idle'` (two resolves are not `same`; `state == const OnboardingState.idle()`; close both with `addTearDown`). `'save the home city through SetHomeCity'` (empty in-memory prefs; `await getIt<SetHomeCity>()(pune)`; `getIt<PreferencesStore>().getString(PreferenceKey.homeCity)` equals the expected JSON). `'mark onboarding complete through CompleteOnboarding'` (then `await getIt<GetOnboardingStatus>()()` == `Success(true)`).
- **Covers:** spec §14 (`injection_test`), CLAUDE.md DI rule
- **Done when:** `flutter test test/core/di` passes.
- [x] done

### T14. Update the docs  · layer: docs
Ask first before editing `CLAUDE.md` (Open point 1). The Q2 edits are already approved.
- **Files:** `.claude/docs/project-overview.md`, `.claude/docs/DESIGN.md`, `CLAUDE.md`, `lib/app/theme/extensions/condition_colors.dart` (doc comment).
- **Do:**
  - **Overview §4 F2:** permission granted → complete → the main shell (Home GPS comes from F3). Add the services-off sheet. A plain denial returns to idle. Search pick mode returns a `City`, and onboarding saves it as the home city and then completes.
  - **Overview §4 F6, last bullet (Q2 answer):** "During onboarding or when changing the home city, it returns the picked city to the caller, which saves it as the home city."
  - **Overview §8:** `City` country = ISO 3166 alpha-2 code, `state` nullable.
  - **Overview §9:** location row gains `OpenAppSettings`, `OpenLocationSettings`.
  - **Overview §11:** a sentence that device location goes through `LocationRepository` (`LocationRepositoryImpl` over `LocationService`, with no data source), separate from `GeocodingRepository`. SharedPreferences: `homeCity` JSON shape `{name, state, country, lat, lon}`.
  - **Overview §13:** `core/widgets/` list gains `failure_copy`. `location/` gains `LocationRepository`.
  - **DESIGN.md §6.7 (Q2 answer):** "…or, in pick mode, pops with the picked city for the caller to save." **§5.3** pick-mode row: "returns the picked `City`; the caller saves it". **§6.2:** the loading state covers the services check and the permission dialog (no GPS fix, Q4). The sheet body uses the §8.3 copy (Q9). The sheet icon well is 72 / 36 (Q14). **§5.1** `AppErrorView` row: the copy comes from `FailureCopy`. **§11 Changelog:** add a `v1.5 (2026-12-03)` entry in the existing format that lists these.
  - **CLAUDE.md (after asking):** "lives in one place (`AppErrorView`)" → "lives in one place (`FailureCopy`, used by `AppErrorView` and the location sheet)". Condition tint "only in the hero, Day summary header, favourite icon wells **and the onboarding illustration**".
  - **`condition_colors.dart`** doc: add the onboarding illustration to the allowed uses.
  - Change nothing else.
- **Tests:** none.
- **Covers:** spec §15 DoD (docs), Q2 answer, Q6, Q8, Q9, Q12, Q14
- **Done when:** the docs match the code, and `flutter analyze` is still clean (the doc-comment edit).
- [x] done

### T15. Run the quality gates and write the summary  · layer: final
See the next section. Then tick the spec §15 checklist in this plan's summary, not in the spec. List the two Hindi strings for review, every `.gitkeep` removed, the outcome of each Open point, and whether the layout fallback in T12 or the DTO fallback in T5 was used.
- [x] done

## Quality gates (final task)
Run them in CI order. Every one must pass.
1. `dart run build_runner build --delete-conflicting-outputs`, then `flutter gen-l10n`, then `git status --porcelain lib test`. Nothing unexpected: `*.freezed.dart`, `home_city_dto.g.dart`, `injection.config.dart`, `app_router.gr.dart` and `lib/core/l10n/gen/*` are committed and stable.
2. `dart format --set-exit-if-changed lib test integration_test`
3. `flutter analyze` → 0 issues, with no new `// ignore:`.
4. `~/.pub-cache/bin/very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`. Targets: domain 100 % (`lib/features/{location,onboarding,settings}/domain`), data and cubit ≥ 90 %, overall ≥ 80 %. The project has been at or near 100 %, so investigate any uncovered line.
5. Goldens: **none new** (Q17). Don't run `--update-goldens`. The existing `AppErrorView` / `EmptyStateView` / `OfflineBanner` / `OptionSheet` goldens must pass byte-identical (`git diff --stat test/goldens` is empty).
6. Greps: `grep -rn "Navigator.push" lib` finds nothing. `grep -rn "getCurrentPosition\|Dio\|WeatherApi" lib/features/onboarding` finds nothing (AC-2.4). `grep -rn "kDebugMode" lib` finds nothing. `grep -rln "package:flutter" lib/features/*/domain` finds nothing.
7. Build: `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json`.
8. Integration test: **none in F2** (Phase 9 `app_flow_test.dart`; it needs the real Search page).
9. Manual (dev flavor, Android emulator and iOS simulator): fresh install → onboarding. "Use my location" → allow → blank shell. Reinstall → "Don't allow" (Android: back to idle; iOS: the sheet) → "Open settings" opens the app's settings page. Location services off → the services-off sheet with no prompt → "Turn on location". "Search a city instead" → placeholder Search → back → still on onboarding. Dark mode, text size at maximum and a tablet emulator → the layout scrolls with no overflow, centred ≤ 640.

## Spec coverage check
| Acceptance criterion | Task(s) |
|---|---|
| AC-1.1 Title, body, buttons with icon, caption | T8, T12 |
| AC-1.2 Clear-day `radius-xl` illustration, 160 dp SVG, excluded from semantics | T12 |
| AC-1.3 Hindi strings, no literals | T8, T12 (hi test, grep) |
| AC-2.1 Granted → loading → `onboardingCompleted = true` → main shell, onboarding gone | T2, T4, T9, T10, T12 (app_test end-to-end) |
| AC-2.2 Second tap ignored while loading | T9 (cubit guard), T12 (`isLoading`) |
| AC-2.3 No home city on this path | T9 (`verifyNever` `SetHomeCity`) |
| AC-2.4 No network call, no GPS fix | T9 (constructor), T15 (grep) |
| AC-3.1 `denied` → idle, no sheet, not completed | T2, T9, T12 |
| AC-3.2 A later tap asks again | T9 |
| AC-4.1 `deniedForever` → sheet with permanently-denied copy | T2, T7, T9, T11, T12 |
| AC-4.2 "Open settings" → `OpenAppSettings`, stays idle | T2, T3, T9, T11, T12 |
| AC-4.3 "Search a city" → home-city flow | T11, T12 |
| AC-4.4 Dismissal → idle, nothing else | T11, T12 |
| AC-5.1 Services off → sheet, no system prompt | T2 (`verifyNever` request), T9, T11, T12 |
| AC-5.2 "Turn on location" → `OpenLocationSettings`; search and dismissal as AC-4.3/4.4 | T2, T3, T9, T11, T12 |
| AC-6.1 `push<City>(SearchRoute(purpose: pickHomeCity))` | T1, T10, T12 |
| AC-6.2 City → `SetHomeCity` → `CompleteOnboarding` → main shell | T5, T6, T4, T9, T12 |
| AC-6.3 `null` → idle, nothing saved | T12 |
| AC-6.4 No permission request on the search path | T12 (`verifyNever` `useMyLocation`), T9 |
| AC-7.1 Guard passes `onComplete: resolver.next`; completion resolves and removes onboarding | T10 (guard test), T12 (app_test end-to-end) |
| AC-7.2 `onComplete` exactly once, even on rebuild | T9 (completed guard), T12 |
| AC-7.3 Completed → `next()`, onboarding not shown | T10 (unchanged guard test), existing app_test |
| AC-7.4 `context.router` / resolver only | T10, T12, T15 (grep) |
| AC-8.1 Write failure still completes | T4, T6, T9 |
| AC-9.1 Fits 390 × 844 at 1.0 without scrolling | T12 |
| AC-9.2 No overflow at 1.3 / 1.6 / 2.0, buttons reachable | T11, T12 |
| AC-9.3 Medium/expanded: one centred column ≤ 640, padding 24 / 32 | T12 |
| AC-9.4 Dark theme from tokens | T12 |

## Notes for the coder
- **Constructor syntax:** use the codebase's newer Dart syntax: `new(this._x);`, `const new(...)`, freezed `const factory({...}) = _X;` and `const factory idle() = OnboardingIdle;`. Copy from `coordinates.dart`, `failures.dart` and `get_onboarding_status_use_case.dart`.
- **`Result<void>`:** always write the type explicitly (`const Result<void>.success(null)`, `Result<void>.err(failure)`). A bare `Result.err(...)` infers `Result<Never>` and breaks equality in `bloc_test` and `expect`.
- **No `is` chains.** Write state guards, the failure mapping and the `ErrorAction?` handling as exhaustive `switch`es that list every case. Freezed 4 unions here have `map`/`when` off (`build.yaml`).
- **auto_route 11.2.0:** `redirectUntil` is `void` (don't await it). It removes the redirect route when the resolver completes, and `next()` **asserts** if called twice, so a double `onComplete` crashes in debug. That's why the cubit guards `completed` and the page calls `onComplete` only from `BlocListener`. `OnboardingRoute` now has a required non-serializable argument: deep links to `/onboarding` would throw, and that's acceptable because v1 has no deep links (Q3). Every `const OnboardingRoute()` must become `OnboardingRoute(onComplete: …)`, including `registerFallbackValue` in the guard test.
- **`getIt` in tests:** `very_good test` runs every file in one isolate. `onboarding_page_test.dart` and `app_test.dart` register `OnboardingCubit` in `getIt`, so both need `tearDown(getIt.reset)` (app_test already has it).
- **Mocking:** `MockCubit` from bloc_test already stubs `close`, so `BlocProvider` disposal is safe. Stub every cubit method that returns a `Future`. Stub `push<City>` with that exact type argument, or the returned future has the wrong type at runtime.
- **Bottom sheet popping:** use `Navigator.of(context).pop(action)` inside the sheet, as `OptionSheet` does. CLAUDE.md's "never `Navigator.push`" rule is about page navigation. Pages go through `context.router`.
- **Domain purity and imports:** `City` lives in location **domain**, and `SearchPurpose` in search **domain**. Onboarding presentation and settings domain/data may import them. No feature may import another feature's `data/` or `presentation/`. That is why settings has its own `HomeCityDto` and onboarding never imports `search_page.dart`: `SearchRoute` comes from `app_router.gr.dart`.
- **Decisions:** D1, D2, D5, D6 and D7 don't apply. Don't fetch weather, don't round the home-city coordinates (D7 is for cache keys only), and don't send `lang` (D3). F2 makes **no network call at all**.
- **Tint rule:** the clear-day tint on the onboarding illustration is a deliberate exception (DESIGN.md §6.2, Q12). Don't tint the scaffold, the sheet or the buttons.
- **Not in F2:** the real Search UI, `SearchBloc`, recents (Phase 6). `GetHomeCity` and the Settings home-city row (F8). `CheckLocationPermission`, `GetCurrentPosition`, reverse geocoding, Home's "Where should we look?" state (F3). The `AdaptiveScaffold` shell (Phase 4 shell slice). Lottie (Phase 8). Goldens for onboarding or the sheet (Q17). An app-lifecycle re-check after returning from settings (Q11). A Hindi `InfoPlist.strings`. Native flavor config: don't touch Gradle, xcconfigs, schemes or `Info.plist`.
- **Git:** small Conventional Commits per task, for example `feat(location): add City and LocationRepository`, `feat(onboarding): add CompleteOnboarding`, `feat(settings): save the home city`, `refactor(core): extract FailureCopy`, `feat(router): add SearchRoute and resume onboarding`, `feat(onboarding): build the onboarding page`, `docs: record F2 decisions`. Run the gates before each commit. Don't commit or push unless the user asks.

## Build notes (2026-12-03)
- **Fallbacks:** neither was needed. The new constructor syntax worked for `HomeCityDto` (T5), and the `SliverFillRemaining` layout passed every layout test (T12).
- **Deviations from the plan:**
  - `@RoutePage()` in auto_route 11.2.0 takes no type argument, so `SearchPage` is `@RoutePage()`. The `City` result type is set at the call site with `push<City>`.
  - The `always_put_required_named_parameters_first` lint required `state` to be the last field of `City` and `HomeCityDto`. The stored JSON is therefore `{"name","country","lat","lon","state"}`. The fixture and tests match, and reading doesn't depend on key order.
  - Added two tests beyond the plan: a cubit test for a city picked after location was blocked, and a sheet test that asserts on every non-blocked failure. Both were needed for full line coverage.
  - Used `isSemantics` instead of the deprecated `containsSemantics`.
- **Open points:** 1 (the user approved the CLAUDE.md edits), 2 (`app_error_view_test` left untouched, new `failure_copy_test`), 3 (`Scaffold(appBar: AppBar())`), 4 (race guard plus its test) and 5 (`FailingPreferences` helper) were all taken as written.
- **`.gitkeep` removed:** `lib/features/location/{domain,data}`, `lib/features/search/{domain,presentation}` and `test/fixtures`.
- **Hindi strings for native review:** `onboardingBody`, `onboardingPrivacyNote`.
- **Gates:** codegen and gen-l10n stable, format clean, analyze 0 issues, 603 tests pass, 100 % line coverage, goldens unchanged, dev APK builds. The manual device checks (plan gate 9) haven't been run.


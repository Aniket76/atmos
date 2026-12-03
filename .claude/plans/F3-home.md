# Plan F3-home: Home (current location weather)

> Spec: .claude/specs/F3-home.md · Written: 2026-12-03 · Status: done

## Summary
F3 is the first full vertical slice: the weather feature in all three layers, reverse geocoding, the home-city read path, `WeatherBloc`, the Home page with every designed state, and the minimal main shell (blocking Q1, answered: build it in F3). All non-blocking defaults Q2–Q29 are taken as written, apart from the plan-level points below. The build goes bottom-up: core `Clock` and `Units` → weather domain (entities, D5 aggregator, contract, use cases) → location and settings domain + data additions → `ResolveWeatherLocation` → JSON/codegen options → weather data (DTOs, mappers, cache key, Retrofit, remote, Drift, repository) → geocoding data → ARB → core formatters → `WeatherBloc` → shared widget changes → shell + routes (Home starts as a placeholder) → weather widgets → `WeatherView` → `HomePage` → goldens → DI → docs → gates. It reuses `Result`/`guardResult`/`guardRequest`, `createDio`, `AppDatabase.cachedWeather`, `PreferencesStore`, `LocationService`, `FailureCopy`, `AppErrorView`, `EmptyStateView`, `AppLoader`, `SectionHeader`, `AppIconButton`, `showAppSnackBar`, `WeatherIconMapper`, the theme extensions, `pumpApp` and `GoldenFrame`.

**Main risks.** (1) Once the shell hosts `HomePage`, `app_test.dart` needs a mock `WeatherBloc` in `getIt`, and its state must not be `initial`/`loading`: the skeleton shimmer never settles, so `pumpAndSettle` would time out (T29). (2) `NavigationRail(extended: true)` asserts when `labelType` isn't `none`, and the theme sets `all` (T22). (3) SVG weather icons may render blank in alchemist goldens because flutter_svg decodes asynchronously; this is the first golden with SVGs (T30). (4) The hero temperature (`temp-hero` 96 at 2.0× = 192 px) can overflow 320 wide (T27). (5) The `DateFormatter` tests need `initializeDateFormatting()` for `hi` outside widget tests (T19). (6) The decode paths must turn bad JSON into `CacheException`/`ServerException`, not a `TypeError` that `guardResult` would rethrow (T8, T15).

## Open points to confirm before or during the build (flagged, not silently decided)
1. **Non-blocking defaults Q2–Q29 are assumed accepted.** This includes the public contract changes: `LocationRepository.getCurrentPosition()`, `SettingsRepository.getHomeCity()`, `DayDetailRoute(day:, city:, utcOffset:)`, moving `Units` to `lib/core/utils/units.dart` (Q25), moving `showLocationAccessSheet` to `lib/core/widgets/` (Q9a), and the four extra `WeatherBloc` events (Q7). **Ask the user once before T32 edits `CLAUDE.md`** (the aggregator wording, Q4). The overview and DESIGN.md edits list what changed.
2. **`StateViewAction` is a record, so it can't take an optional `isLoading` (Q9b).** A record has no default values, so adding a field breaks every call site (`AppErrorView`, the golden test, the widget tests). **Plan default:** add `final bool isPrimaryLoading` (default `false`) to `EmptyStateView` and pass it to the primary `AppButton.isLoading`. The existing goldens stay byte-identical.
3. **Hero date format disagrees inside the spec.** AC-1.3 shows "Tue, 3 Dec", but §10 says `DateFormat.MMMEd(locale)`, which renders `en` as "Tue, Dec 3" (`hi` is "मंगल, 3 दिस॰"). **Plan default:** follow §10 (`MMMEd`, locale-aware) and write the tests against "Tue, Dec 3". If the user wants "3 Dec" in English, change only `DateFormatter.heroDate`. The hero date is the city-local date of `now` (the state's clock), not of `fetchedAt`.
4. **JSON codegen options and unreadable payloads (not in the spec, small core change).** `build.yaml` gains `json_serializable: options: { checked: true, explicit_to_json: true }`. `checked` makes every bad `fromJson` throw `CheckedFromJsonException` (an `Exception`) instead of a `TypeError` (an `Error`, which `guardResult` rethrows as a bug). `explicit_to_json` makes `WeatherPayloadDto.toJson()` produce a plain map for the cache. `guardRequest` also maps `CheckedFromJsonException` to `ServerException(message: 'Unreadable payload')`, so a malformed API body is a `ServerFailure` ("a payload we couldn't read", per `failures.dart`). `home_city_dto.g.dart` regenerates. Its behaviour is unchanged for valid data.
5. **Stale re-stamp and the Bloc's private `City` (spec §8).** The refresh-failure row needs "`b′` = `b` re-assembled with the current `now`", but the Bloc holds a bundle, not a snapshot. **Plan default:** add `WeatherBundle restampedAt(DateTime now)` (copy with `isStale` recomputed). It's pure domain logic with tests. The Bloc needs no private `City` field: every load resolves the location again, and the fallback bundle comes from the current state (exhaustive `switch`).
6. **"Then the `requested` pipeline" (`locationAccessRequested` granted, `homeCityPicked`).** **Plan default:** those handlers end with `add(const WeatherEvent.requested())`, so the load always goes through the one `restartable()` handler.
7. **AQI outside 1–5.** Mappers are pure and have no logger. **Plan default:** the mapper clamps the value, and `WeatherRepositoryImpl.fetch` logs a warning when the raw `aqi` was out of range.

## File map
| Path | Create / Edit | Purpose |
|---|---|---|
| `lib/core/utils/clock.dart`, `lib/core/utils/system_clock.dart` | Create | `Clock` + `@LazySingleton(as: Clock) SystemClock` (Q12) |
| `lib/core/utils/units.dart` | Move (from `features/settings/domain/entities/units.dart`) | `Units` in core (Q25) |
| `lib/features/settings/domain/entities/app_settings.dart`, `lib/features/settings/data/datasources/settings_local_data_source.dart` | Edit | `Units` import |
| `lib/features/weather/domain/entities/{condition_group,weather_condition,current_weather,forecast_slot,daily_forecast,air_quality,weather_snapshot,weather_bundle,location_source}.dart` (+ `.freezed.dart` where freezed) | Create | Weather entities (spec §6) |
| `lib/features/weather/domain/repositories/weather_repository.dart` | Create | `WeatherRepository` contract |
| `lib/features/weather/domain/usecases/{aggregate_daily_forecast,get_cached_weather,fetch_weather,resolve_weather_location}_use_case.dart` | Create | The four weather use cases |
| `lib/features/location/domain/repositories/location_repository.dart` | Edit | + `getCurrentPosition()` (contract change) |
| `lib/features/location/data/repositories/location_repository_impl.dart` | Edit | + `getCurrentPosition()` |
| `lib/features/location/domain/repositories/geocoding_repository.dart` | Create | `GeocodingRepository.cityAt` |
| `lib/features/location/domain/usecases/{get_current_position,get_city_from_coordinates}_use_case.dart` | Create | Location use cases |
| `lib/features/settings/domain/repositories/settings_repository.dart` | Edit | + `getHomeCity()` (contract change) |
| `lib/features/settings/domain/usecases/get_home_city_use_case.dart` | Create | `GetHomeCity` |
| `lib/features/settings/data/datasources/settings_local_data_source.dart`, `.../repositories/settings_repository_impl.dart` | Edit | `readHomeCity()`, `getHomeCity()` |
| `build.yaml` | Edit | json_serializable `checked`, `explicit_to_json` (Open point 4) |
| `lib/core/network/guard_request.dart` | Edit | `CheckedFromJsonException` → `ServerException` |
| `lib/features/settings/data/models/home_city_dto.g.dart` | Regenerated | `checked: true` |
| `lib/features/weather/data/models/*.dart` (+ `.freezed.dart`, `.g.dart`) | Create | Weather DTOs (list in T11) |
| `lib/features/weather/data/mappers/{weather_mapper,weather_city_mapper}.dart` | Create | DTO ↔ entity |
| `lib/features/weather/data/datasources/{weather_cache_key,weather_api,weather_remote_data_source,weather_local_data_source}.dart` (+ `weather_api.g.dart`) | Create | D7 key, Retrofit client, sources |
| `lib/features/weather/data/repositories/weather_repository_impl.dart` | Create | `WeatherRepositoryImpl` |
| `lib/features/location/data/models/city_dto.dart` (+ gen), `.../mappers/city_mapper.dart`, `.../datasources/{geocoding_api,geocoding_remote_data_source}.dart` (+ `geocoding_api.g.dart`), `.../repositories/geocoding_repository_impl.dart` | Create | Reverse geocoding |
| `lib/core/l10n/arb/app_en.arb`, `app_hi.arb`, `lib/core/l10n/gen/*` | Edit / Regenerated | Spec §10 keys |
| `lib/core/utils/{condition_label,condition_tint_mapper,compass_direction,unit_formatter,date_formatter}.dart` | Create | Presentation helpers |
| `lib/features/weather/presentation/bloc/{weather_event,weather_state,weather_bloc}.dart` (+ `.freezed.dart`) | Create | `WeatherBloc` |
| `lib/core/widgets/location_access_sheet.dart` | Move (from `features/onboarding/presentation/widgets/`) | Shared sheet (Q9a) |
| `lib/features/onboarding/presentation/pages/onboarding_page.dart` | Edit | Sheet import |
| `lib/core/widgets/empty_state_view.dart` | Edit | `isPrimaryLoading` (Open point 2) |
| `lib/app/view/adaptive_scaffold.dart` | Create | Bar ↔ rail |
| `lib/app/view/main_shell_page.dart` | Edit | `AutoTabsRouter` + `AdaptiveScaffold` |
| `lib/app/router/app_router.dart` (+ `app_router.gr.dart`) | Edit / Regenerated | Tab children, `/city/day` |
| `lib/features/favorites/presentation/pages/favorites_page.dart`, `lib/features/settings/presentation/pages/settings_page.dart` | Create | Blank tab placeholders |
| `lib/features/weather/presentation/pages/{home_page,day_detail_page}.dart` | Create | Home; Day detail placeholder |
| `lib/features/weather/presentation/widgets/{weather_view,weather_hero_card,hourly_forecast_strip,hourly_tile,air_quality_card,weather_details_grid,detail_tile,sunrise_sunset_tile,daily_forecast_list,daily_forecast_row,temperature_range_bar,last_updated_label}.dart` | Create | Weather widgets |
| `lib/core/di/injection.config.dart` | Regenerated | New registrations |
| `.gitkeep` in `lib/features/weather/{data,domain,presentation}/`, `lib/features/favorites/presentation/` | Delete | Folders now hold files |
| `test/fixtures/{current_weather,current_weather_missing_fields,forecast,forecast_missing_pop,air_pollution,air_pollution_empty,reverse_geocoding,reverse_geocoding_no_state,reverse_geocoding_empty}.json` | Create | OpenWeather fixtures |
| `test/helpers/weather_fixtures.dart` | Create | Entity builders (`pune`, `currentWeather()`, `slot(...)`, `bundle(...)`), shared by domain, Bloc, widget and golden tests |
| `test/core/utils/*_test.dart` (clock, condition_label, condition_tint_mapper, compass_direction, unit_formatter, date_formatter) | Create | |
| `test/features/weather/**` (mirrors `lib/`) | Create | |
| `test/features/location/**`, `test/features/settings/**` | Create / Edit | New use cases, impl methods |
| `test/core/network/guard_request_test.dart` | Edit | Unreadable payload |
| `test/core/widgets/location_access_sheet_test.dart` | Move (from `test/features/onboarding/presentation/widgets/`) | |
| `test/core/widgets/empty_state_view_test.dart` | Edit | `isPrimaryLoading` |
| `test/features/onboarding/presentation/pages/onboarding_page_test.dart` | Edit | Sheet import |
| `test/features/settings/**` that import `units.dart` | Edit | Import path |
| `test/app/view/adaptive_scaffold_test.dart` | Create | |
| `test/app/router/app_router_test.dart`, `test/app/app_test.dart` | Edit | Tabs, `/city/day`, mock `WeatherBloc` |
| `test/features/{favorites,settings}/presentation/pages/*_page_test.dart`, `test/features/weather/presentation/pages/day_detail_page_test.dart` | Create | Placeholder coverage |
| `test/goldens/features/weather/widgets/*_golden_test.dart` (+ `goldens/{ci,macos}/*.png`) | Create | Spec §14 goldens |
| `test/core/di/injection_test.dart` | Edit | F3 registrations |
| `.claude/docs/project-overview.md`, `.claude/docs/DESIGN.md`, `CLAUDE.md` | Edit | T32 (Open point 1) |

## Packages and codegen
- **No new packages.** Everything is installed and in tech-stack.md: `retrofit` 4.10 + `retrofit_generator` 10.3, `dio`, `freezed`/`freezed_annotation`, `json_serializable`/`json_annotation`, `drift`, `injectable`, `auto_route` 11.2 + generator, `bloc_concurrency`, `flutter_bloc`, `intl`, `skeletonizer`, `flutter_svg` (via flutter_gen), `bloc_test`, `mocktail`, `http_mock_adapter`, `alchemist`.
- Run `dart run build_runner build --delete-conflicting-outputs` after every task that adds or changes a freezed class, a DTO, a Retrofit client, an injectable annotation or a route: T1, T3, T4, T6, T7, T8, T9, T10, T11, T13, T15, T16, T20, T22, T29, and once more at the end. Commit all generated output.
- Run `flutter gen-l10n` in T17 and commit `lib/core/l10n/gen/`.
- No Drift schema change: don't run `make-migrations`.
- `very_good` is at `~/.pub-cache/bin/very_good` and isn't on PATH.

## Tasks

### T1. Add `Clock` and `SystemClock`  · layer: core
- **Files:** `lib/core/utils/clock.dart`, `lib/core/utils/system_clock.dart`, `test/core/utils/system_clock_test.dart`.
- **Do:** `abstract interface class Clock { /// The current time, in UTC. DateTime now(); }`. The doc says why: staleness, hourly filtering and "Updated X ago" need a fixed "now" in tests, and the stack has no clock package. `@LazySingleton(as: Clock) class SystemClock implements Clock { const new(); @override DateTime now() => DateTime.now().toUtc(); }`. Pure Dart, with `injectable` the only import in the impl. Run build_runner.
- **Tests:** `'returns the current time in UTC'` (`isUtc` true; the value lies between two `DateTime.now()` reads taken before and after).
- **Covers:** spec §6 Core, Q12
- **Done when:** `flutter test test/core/utils` passes.
- [x] done

### T2. Move `Units` to core  · layer: core (refactor)
- **Files:** `git mv lib/features/settings/domain/entities/units.dart lib/core/utils/units.dart`. Update imports in `app_settings.dart`, `settings_local_data_source.dart` and the three settings tests that import it (`app_settings_test`, `settings_local_data_source_test`, `app_settings_cubit_test`).
- **Do:** keep the enum and its values byte-identical, because saved settings use `name`. Update the doc to add: "Lives in core so `UnitFormatter` (core) and every feature can use it; core imports no feature." No behaviour change.
- **Tests:** the existing settings and app tests, unchanged apart from imports.
- **Covers:** Q25, spec §12 dependency rule
- **Done when:** `flutter analyze` is clean, `flutter test test/features/settings test/app` passes, and `grep -rn "entities/units.dart" lib test` finds nothing.
- [x] done

### T3. Add the weather condition, current, slot, air and daily entities  · layer: domain
- **Files:** `lib/features/weather/domain/entities/{condition_group,weather_condition,current_weather,forecast_slot,air_quality,daily_forecast}.dart` (+ freezed), tests under `test/features/weather/domain/entities/`, and `test/helpers/weather_fixtures.dart`. Delete `lib/features/weather/domain/.gitkeep`.
- **Do** (style of `city.dart`: freezed `const factory({...}) = _X;`, documented fields, no JSON, pure Dart):
  - `enum ConditionGroup { clear, clouds, rain, drizzle, thunderstorm, snow, atmosphere; static ConditionGroup fromCode(int code) => switch (code) { >= 200 && < 300 => thunderstorm, >= 300 && < 400 => drizzle, >= 500 && < 600 => rain, >= 600 && < 700 => snow, >= 700 && < 800 => atmosphere, 800 => clear, >= 801 && <= 804 => clouds, _ => clouds }; }`. The doc says the fallback matches `WeatherIconMapper`. Also add `int get severity` (thunderstorm 6 > snow 5 > rain 4 > drizzle 3 > atmosphere 2 > clouds 1 > clear 0) for D5 tie-breaks, as an exhaustive switch.
  - `WeatherCondition({required int code, required ConditionGroup group, required bool isDay})`. The `isDay` doc: from the icon suffix (current) or `sys.pod` (forecast) (Q5).
  - `CurrentWeather({required double temp, feelsLike, tempMin, tempMax, required int humidity, required int pressure, required double windSpeed, required int windDeg, required int clouds, required WeatherCondition condition, required DateTime sunrise, required DateTime sunset, required Duration timezoneOffset, int? visibility})`. Nullable fields go last (`always_put_required_named_parameters_first`, the F2 lesson). Docs give the units: °C, m/s, hPa, metres, UTC.
  - `ForecastSlot({required DateTime time, required double temp, required WeatherCondition condition, required double pop, required double windSpeed, required int humidity})`.
  - `AirQuality({required int aqi, required double pm25, pm10, o3, no2, so2, co})`. The doc says `aqi` is 1–5 (clamped by the mapper) and components are in µg/m³.
  - `DailyForecast({required DateTime date, required double min, required double max, required WeatherCondition dominantCondition, required List<ForecastSlot> slots, required bool isToday})`, with a private constructor so it can have the getter `double get pop => slots.isEmpty ? 0 : slots.map((s) => s.pop).reduce(math.max);`. The `date` doc: city-local calendar date as a UTC-midnight `DateTime`. Freezed 4 needs a private constructor for members: try the codebase syntax `const new _();` first, and if freezed rejects it, use `const DailyForecast._();` and record that in the build notes.
  - `test/helpers/weather_fixtures.dart`: `const pune = City(name: 'Pune', state: 'Maharashtra', country: 'IN', lat: 18.5204, lon: 73.8567)`, `WeatherCondition condition(int code, {bool isDay = true})`, `ForecastSlot slot(DateTime time, {double temp = 20, int code = 800, double pop = 0, bool isDay = true})`, `CurrentWeather currentWeather({...defaults})`. Every default is documented, and later tasks extend the file (T4).
  - Run build_runner.
- **Tests:** `ConditionGroup.fromCode` for every boundary in spec §14 (199 → clouds, 200, 232, 299 → thunderstorm, 300, 321, 499 → clouds, 500, 531, 600, 622, 701, 781, 799, 800, 801, 804, 805 → clouds); `'orders severity thunderstorm > snow > rain > drizzle > atmosphere > clouds > clear'`; equality for each entity; `'DailyForecast.pop is the highest slot pop'`, `'DailyForecast.pop is 0 with no slots'`.
- **Covers:** spec §6 entities, Q5, §14 domain
- **Done when:** `flutter test test/features/weather/domain` passes with 100 % line coverage of the new files.
- [x] done

### T4. Add `WeatherSnapshot`, `WeatherBundle` and `LocationSource`  · layer: domain
- **Files:** `lib/features/weather/domain/entities/{weather_snapshot,weather_bundle,location_source}.dart` (+ freezed), tests under `test/features/weather/domain/entities/`, and an edit to `test/helpers/weather_fixtures.dart`.
- **Do:**
  - `WeatherSnapshot({required City city, required CurrentWeather current, required List<ForecastSlot> forecast, required DateTime fetchedAt, AirQuality? airQuality})`. The doc says: "What the repository stores and returns, as fetched. `WeatherBundle.assemble` turns it into what the UI shows for a given `now`" (Q4).
  - `WeatherBundle({required City city, required CurrentWeather current, required List<ForecastSlot> hourly, required List<DailyForecast> daily, required DateTime fetchedAt, required bool isStale, AirQuality? airQuality})`, with a private constructor plus:
    - `static const staleAfter = Duration(minutes: 10); static const hourlyCount = 8; static const dailyCount = 5;`
    - `factory assemble(WeatherSnapshot s, {required DateTime now, required List<DailyForecast> daily})`: `hourly = (s.forecast.where((x) => x.time.isAfter(now)).toList()..sort((a, b) => a.time.compareTo(b.time))).take(hourlyCount).toList()`, with `isStale` from `_isStale(s.fetchedAt, now)`.
    - `WeatherBundle restampedAt(DateTime now) => copyWith(isStale: _isStale(fetchedAt, now));` (Open point 5)
    - `static bool _isStale(DateTime fetchedAt, DateTime now) => now.difference(fetchedAt) > staleAfter;` (strictly greater: AC-5.2)
    - `factory placeholder()`: fixed, plausible values (Pune, 28 °C, partly cloudy 802, 8 hourly slots, 5 days starting on a fixed UTC date, AQI 3, `fetchedAt` fixed, `isStale: false`). The doc says it's for `AppLoader` only (DESIGN.md §5.1): the values are drawn as bones and never read.
    - `({double high, double low}) get todayHighLow`: `daily.firstOrNull` with `isToday` true → `(high: d.max, low: d.min)`, else `(high: current.tempMax, low: current.tempMin)` (Q11). Write it as a `switch` on `daily.firstOrNull` with patterns.
  - `LocationSource` freezed sealed: `const factory device(Coordinates coordinates) = DeviceLocation; const factory homeCity(City city) = HomeCityLocation; const factory none() = NoLocation;` with a doc per case (Q6).
  - Fixtures: add `WeatherSnapshot snapshot({...})` and `WeatherBundle bundle({...})` builders.
  - Run build_runner.
- **Tests:** `assemble`: `'keeps only slots after now'` (a slot exactly at `now` is excluded: `>`), `'sorts the hourly slots by time'`, `'caps hourly at 8'`, `'is not stale at 9:59'`, `'is not stale at exactly 10:00'`, `'is stale at 10:00.001'`, `'copies city, current, air quality, daily and fetchedAt'`. `restampedAt`: `'marks a bundle stale once now passes 10 minutes'`, `'changes nothing else'`. `todayHighLow`: `'uses the Today row when the first day is today'`, `'falls back to current min and max when no day is today'`, `'falls back when there are no days'`. `'placeholder builds 8 hourly slots and 5 days, fresh'`. `LocationSource` equality for each case.
- **Covers:** AC-4.4 (placeholder), AC-5.1, AC-5.2, AC-1.3 (H/L), spec §6, Q4, Q6, Q11
- **Done when:** `flutter test test/features/weather/domain` passes with 100 % coverage of `lib/features/weather/domain/entities`.
- [x] done

### T5. Add `AggregateDailyForecast` (D5)  · layer: domain
- **Files:** `lib/features/weather/domain/usecases/aggregate_daily_forecast_use_case.dart`, `test/features/weather/domain/usecases/aggregate_daily_forecast_use_case_test.dart`.
- **Do:** `@injectable class AggregateDailyForecast { const new(); List<DailyForecast> call(List<ForecastSlot> slots, {required Duration utcOffset, required DateTime now, double? currentTemp}) }`. The class doc names it "D5's forecast aggregator (the `ForecastAggregator` of CLAUDE.md)" and lists rules 1–6 from spec §6. Implementation:
  1. `DateTime localDate(DateTime utc) { final l = utc.toUtc().add(utcOffset); return DateTime.utc(l.year, l.month, l.day); }`. Use UTC-flagged `DateTime`s throughout and never call `toLocal()`.
  2. `today = localDate(now)`. Group the slots with `localDate(slot.time) >= today` into a `SplayTreeMap<DateTime, List<ForecastSlot>>` (sorted keys), and take the first `WeatherBundle.dailyCount` keys.
  3. Per date: sort the slots by time; `min`/`max` over `temp`, folding in `currentTemp` only when `date == today`.
  4. Dominant: count `ConditionGroup` frequency, pick the highest count, and break ties with the highest `severity`. Within that group, count codes and pick the highest count, breaking ties with the highest code. `WeatherCondition(code:, group:, isDay: true)`.
  5. `isToday: date == today`.
  Keep the helpers private and pure. No Flutter imports.
- **Tests** (build slots with `weather_fixtures.slot`; fixed `now`): `'returns an empty list for no slots'`; `'builds 5 days from 40 slots spanning 6 local days'`; for offsets `+05:30`, `−08:00`, `+05:45`, `0`: `'puts a slot at local midnight on the new day ($offset)'` and `'groups by the city-local date ($offset)'`; `'drops days before the local today'`; `'keeps a partial today with one slot'`; `'folds currentTemp into today only'` (min and max both); `'computes min and max from slot temps'`; `'picks the most frequent group'`; `'breaks a group tie by severity'`; `'picks the most frequent code within the group, highest on a tie'`; `'always reports the dominant condition as day'`; `'pop is the highest slot pop'`; `'ignores input order'`; `'counts a slot exactly at now'`; `'marks only the local today as isToday'`; `'treats an after-midnight now before the first slot as no Today row'`.
- **Covers:** AC-1.6 (data), D5, spec §13 (late evening, after midnight, odd offsets)
- **Done when:** `flutter test test/features/weather/domain/usecases` passes with 100 % coverage of the file.
- [x] done

### T6. Add `WeatherRepository`, `GetCachedWeather` and `FetchWeather`  · layer: domain
- **Files:** `lib/features/weather/domain/repositories/weather_repository.dart`, `lib/features/weather/domain/usecases/{get_cached_weather,fetch_weather}_use_case.dart`, and their tests.
- **Do:**
  - The contract exactly as in spec §6 (`getCached(Coordinates)` → `Future<Result<WeatherSnapshot?>>`, `fetch(City)` → `Future<Result<WeatherSnapshot>>`), with those doc comments.
  - `@injectable class GetCachedWeather { const new(this._repository, this._aggregate, this._clock); Future<Result<WeatherBundle?>> call(Coordinates coordinates) async => switch (await _repository.getCached(coordinates)) { Success(value: null) => const Result<WeatherBundle?>.success(null), Success(value: final WeatherSnapshot s) => Result<WeatherBundle?>.success(_assemble(s)), Err(:final failure) => Result<WeatherBundle?>.err(failure) }; }`. `_assemble` reads `now = _clock.now()` once and calls `WeatherBundle.assemble(s, now: now, daily: _aggregate(s.forecast, utcOffset: s.current.timezoneOffset, now: now, currentTemp: s.current.temp))`.
  - `FetchWeather`: the same shape over `fetch(city)`, returning `Result<WeatherBundle>`. Don't share the assembly helper across files through a public function. Repeating the three lines is acceptable, or add a `@visibleForTesting`-free `WeatherBundle` factory if it reads better. Keep domain coverage at 100 %.
  - Run build_runner.
- **Tests** (mocktail `_MockWeatherRepository`, `_FakeClock implements Clock`, and the **real** `AggregateDailyForecast`): `GetCachedWeather`: `'returns null when nothing is cached'`, `'assembles the cached snapshot against the clock'` (stale when `fetchedAt` is 11 min old, daily from the aggregator), `'passes on the failure'`. `FetchWeather`: `'assembles the fetched snapshot as fresh'`, `'passes on the failure'`.
- **Covers:** AC-4.1, AC-4.3, D1, spec §6
- **Done when:** `flutter test test/features/weather/domain` passes with 100 % coverage.
- [x] done

### T7. Add `getCurrentPosition`, `GeocodingRepository` and the two location use cases  · layer: domain + data
Domain and data share this task because adding to `LocationRepository` won't compile until the impl implements it.
- **Files:** `lib/features/location/domain/repositories/location_repository.dart`, `lib/features/location/data/repositories/location_repository_impl.dart`, `lib/features/location/domain/repositories/geocoding_repository.dart`, `lib/features/location/domain/usecases/{get_current_position,get_city_from_coordinates}_use_case.dart`, their tests, and an edit to `location_repository_impl_test.dart`.
- **Do:**
  - Contract: `/// The device's approximate position. Never prompts; fails with a location failure when it can't be read. Future<Result<Coordinates>> getCurrentPosition();`. Update the class doc: remove "F3 adds `checkPermission()`" (Q8, not built).
  - Impl: `Future<Result<Coordinates>> getCurrentPosition() => guardResult(_service.getCurrentPosition);`. A `TimeoutException` with no last-known position is an `Exception`, so it becomes `UnknownFailure` (spec §13).
  - `abstract interface class GeocodingRepository { /// The place at [coordinates]; NotFoundFailure when geocoding knows none. Future<Result<City>> cityAt(Coordinates coordinates); }`. The doc says F6 adds `search`.
  - `@injectable GetCurrentPosition` (`call()` → `_repository.getCurrentPosition()`), `@injectable GetCityFromCoordinates` (`call(Coordinates c)` → `_repository.cityAt(c)`).
  - Run build_runner.
- **Tests:** use cases: `'returns the position'`, `'passes on the failure'` (each). Impl: `'getCurrentPosition returns Success with the service position'`, `'maps LocationServiceDisabledException to LocationServiceDisabledFailure'`, `'maps a TimeoutException to UnknownFailure'`.
- **Covers:** AC-1.1, AC-2.1 (fix fails), spec §6 location
- **Done when:** `flutter test test/features/location` passes; location domain is at 100 %.
- [x] done

### T8. Make bad JSON an `Exception`, and map unreadable payloads  · layer: core (data)
- **Files:** `build.yaml`, `lib/core/network/guard_request.dart`, `test/core/network/guard_request_test.dart`, `lib/features/settings/data/models/home_city_dto.g.dart` (regenerated).
- **Do:** (Open point 4)
  - `build.yaml`: add a `json_serializable` builder block with `options: { checked: true, explicit_to_json: true }` and a comment explaining why: bad JSON throws `CheckedFromJsonException` (an `Exception`, so it is mapped and not reported as a bug), and nested DTOs serialise to plain maps for the cache.
  - `guardRequest`: add `on CheckedFromJsonException catch (e, stackTrace) { Error.throwWithStackTrace(ServerException(message: 'Unreadable payload: ${e.key}'), stackTrace); }` and document it. Retrofit decodes inside the client call, so this is where a malformed body surfaces.
  - Run build_runner and check that `home_city_dto.g.dart` now uses `$checkedCreate`.
- **Tests:** `'turns an unreadable payload into a ServerException with no status code'`. The existing guard tests are unchanged. `test/features/settings/data` still passes.
- **Covers:** spec §13 (empty or broken payload), Open point 4
- **Done when:** `flutter test test/core/network test/features/settings` passes.
- [x] done

### T9. Add `getHomeCity` to settings  · layer: domain + data
- **Files:** `lib/features/settings/domain/repositories/settings_repository.dart`, `lib/features/settings/domain/usecases/get_home_city_use_case.dart`, `lib/features/settings/data/datasources/settings_local_data_source.dart`, `lib/features/settings/data/repositories/settings_repository_impl.dart`, `test/features/settings/domain/usecases/get_home_city_use_case_test.dart`, and edits to the two existing settings data tests.
- **Do:**
  - Contract: `/// The saved home city, or null when none is saved or it can't be read. Future<Result<City?>> getHomeCity();`
  - Data source: `City? readHomeCity()`. `final raw = _store.getString(PreferenceKey.homeCity); if (raw == null) return null;` then `try { if (jsonDecode(raw) case final Map<String, Object?> json) return HomeCityDto.fromJson(json).toEntity(); } on Exception { /* fall through */ }`, then `_logger.warning('Ignoring saved homeCity; it could not be read'); return null;`. Never log the raw value: it holds a location. `FormatException` and `CheckedFromJsonException` are both `Exception`s (T8).
  - Repository: `Future<Result<City?>> getHomeCity() => guardResult(() async => _local.readHomeCity());`
  - `@injectable class GetHomeCity { Future<Result<City?>> call() => _repository.getHomeCity(); }`
  - Run build_runner.
- **Tests:** data source: `'readHomeCity returns null when nothing is saved'`, `'readHomeCity reads the saved city'` (written with `writeHomeCity` or the `home_city.json` fixture), `'readHomeCity returns null and warns for text that is not JSON'`, `'… for JSON that is not an object'`, `'… for an object missing fields'` (verify `logger.warning` once each, and that the message doesn't contain the coordinates). Repository: `'getHomeCity returns Success with the city'`, `'getHomeCity returns Success(null) when none is saved'`. Use case: forwarding plus `Err`.
- **Covers:** AC-2.1, spec §7 settings
- **Done when:** `flutter test test/features/settings` passes; settings domain is at 100 % and data at ≥ 90 %.
- [x] done

### T10. Add `ResolveWeatherLocation`  · layer: domain
- **Files:** `lib/features/weather/domain/usecases/resolve_weather_location_use_case.dart`, its test.
- **Do:** `@injectable class ResolveWeatherLocation { const new(this._getCurrentPosition, this._getHomeCity); Future<LocationSource> call() async { switch (await _getCurrentPosition()) { case Success(:final value): return LocationSource.device(value); case Err(): break; } return switch (await _getHomeCity()) { Success(value: final City city) => LocationSource.homeCity(city), Success(value: null) || Err() => const LocationSource.none() }; } }`. The doc: GPS wins when it works (AC-2.2), otherwise the saved home city, otherwise none, and it never prompts. Run build_runner.
- **Tests** (mock both use cases): `'returns the device position when GPS works, without reading the home city'` (`verifyNever(getHomeCity)`); for each of `LocationPermissionDeniedFailure`, `LocationPermanentlyDeniedFailure`, `LocationServiceDisabledFailure`, `UnknownFailure`: `'falls back to the home city when GPS fails with $failure'`; `'returns none when GPS fails and no home city is saved'`; `'returns none when the home city cannot be read'`.
- **Covers:** AC-2.1, AC-2.2, AC-3.1 (source), Q6
- **Done when:** `flutter test test/features/weather/domain` passes at 100 %.
- [x] done

### T11. Add the weather DTOs and fixtures  · layer: data
- **Files:** `lib/features/weather/data/models/` (one public class per file, each freezed + `fromJson`, with `@JsonKey(name: …)` for snake_case keys):
  - `condition_dto.dart` `ConditionDto({required int id, required String icon})`
  - `main_dto.dart` `MainDto({temp, @JsonKey(name: 'feels_like') feelsLike, @JsonKey(name: 'temp_min') tempMin, @JsonKey(name: 'temp_max') tempMax (all double), required int pressure, required int humidity})`. Current and forecast both carry these.
  - `wind_dto.dart` `WindDto({required double speed, int? deg})`
  - `clouds_dto.dart` `CloudsDto({required int all})`
  - `current_sys_dto.dart` `CurrentSysDto({required int sunrise, required int sunset})`
  - `current_weather_dto.dart` `CurrentWeatherDto({required int dt, required String name, required MainDto main, required WindDto wind, required CloudsDto clouds, required CurrentSysDto sys, required List<ConditionDto> weather, required int timezone, int? visibility})`
  - `forecast_sys_dto.dart` `ForecastSysDto({required String pod})`
  - `forecast_item_dto.dart` `ForecastItemDto({required int dt, required MainDto main, required List<ConditionDto> weather, required WindDto wind, required ForecastSysDto sys, double? pop})`
  - `forecast_city_dto.dart` `ForecastCityDto({required int timezone})`
  - `forecast_response_dto.dart` `ForecastResponseDto({@JsonKey(name: 'list') required List<ForecastItemDto> items, required ForecastCityDto city})`
  - `air_main_dto.dart` `AirMainDto({required int aqi})`
  - `air_components_dto.dart` `AirComponentsDto({@JsonKey(name: 'pm2_5') required double pm25, pm10, o3, no2, so2, co})`
  - `air_pollution_item_dto.dart` `AirPollutionItemDto({required AirMainDto main, required AirComponentsDto components})`
  - `air_pollution_dto.dart` `AirPollutionDto({@JsonKey(name: 'list') required List<AirPollutionItemDto> items})`
  - `weather_payload_dto.dart` `WeatherPayloadDto({required CurrentWeatherDto current, required ForecastResponseDto forecast, AirPollutionDto? air})`. The doc: the cache's `payloadJson`, in the API's own shape, so **never rename a field**.
  - `weather_city_dto.dart` `WeatherCityDto({required String name, required String country, required double lat, required double lon, String? state})`. The doc: the cache's `cityJson`. Weather data can't import location's `CityDto` (the F2 precedent).
  
  Plus fixtures in `test/fixtures/`: `current_weather.json` (Pune, code 802, icon `02d`, `timezone` 19800, `visibility` 10000, `wind.deg` 300), `current_weather_missing_fields.json` (no `visibility`, no `wind.deg`), `forecast.json` (6–8 items over two local days with `pop` and `sys.pod` d/n, `city.timezone` 19800), `forecast_missing_pop.json`, `air_pollution.json` (aqi 3), `air_pollution_empty.json` (`{"list": []}`). Use only fields the real API returns; extra real fields (for example `gust`, `sea_level`) are welcome, because they prove that unknown keys are ignored. Delete `lib/features/weather/data/.gitkeep`.
- **Do:** class docs on every DTO; doubles typed `double` (json_serializable reads `num` → `toDouble()`, so `28` and `28.0` both parse). Run build_runner. Every `.g.dart` gets the coverage-ignore preamble.
- **Tests** (`test/features/weather/data/models/`, read fixtures with `File('test/fixtures/…').readAsStringSync()`): `'reads the current weather fixture'` (spot-check every mapped field), `'reads current weather without visibility or wind.deg'`, `'reads the forecast fixture'`, `'reads a forecast item without pop'`, `'reads the air pollution fixture'`, `'reads an empty air pollution list'`, `'WeatherPayloadDto round-trips through JSON'` (`fromJson(jsonDecode(jsonEncode(dto.toJson())))` equals `dto`, with and without `air`), `'WeatherCityDto round-trips with and without a state'`, `'throws CheckedFromJsonException for a missing required field'`.
- **Covers:** spec §7 models, §14 data (DTOs)
- **Done when:** `flutter test test/features/weather/data/models` passes.
- [x] done

### T12. Add the weather mappers and the D7 cache key  · layer: data
- **Files:** `lib/features/weather/data/mappers/{weather_mapper,weather_city_mapper}.dart`, `lib/features/weather/data/datasources/weather_cache_key.dart`, tests.
- **Do:**
  - `weather_mapper.dart` extensions:
    - `ConditionDto` → `WeatherCondition toEntity({required bool isDay})` (`group: ConditionGroup.fromCode(id)`).
    - `CurrentWeatherDto.toEntity()`: `weather.firstOrNull` → null → `throw const ServerException(message: 'No condition in current weather')`. `isDay: icon.endsWith('d')`. Unix seconds → `DateTime.fromMillisecondsSinceEpoch(s * 1000, isUtc: true)`. `timezoneOffset: Duration(seconds: timezone)`. `windDeg: wind.deg ?? 0`. `tempMin`/`tempMax`/`feelsLike` from `main`.
    - `ForecastItemDto.toEntity()`: `isDay: sys.pod == 'd'`, `pop: pop ?? 0`, an empty `weather` → `ServerException`.
    - `AirPollutionDto.toEntity()` → `AirQuality?` (`items.firstOrNull` → null). `aqi: main.aqi.clamp(1, 5)`.
    - `WeatherPayloadDto.toSnapshot({required City city, required DateTime fetchedAt})` → `WeatherSnapshot`.
    - A small `static const` or private helper for `_utc(int seconds)`.
  - `weather_city_mapper.dart`: `City.toWeatherCityDto()` and `WeatherCityDto.toEntity()`.
  - `weather_cache_key.dart`: `String weatherCacheKey(double lat, double lon)`. Format each value with `toStringAsFixed(2)`, replace `'-0.00'` with `'0.00'`, and join with `','`. The doc cites D7 and explains that rounding is for the key only, never for requests.
- **Tests:** mapper: `'converts unix seconds to UTC'`, `'turns the timezone into a Duration'` (19800 → 5 h 30 m, −28800 → −8 h), `'reads day from a d icon and night from an n icon'`, `'reads day and night from sys.pod'`, `'defaults wind.deg and pop to 0'`, `'keeps a missing visibility null'`, `'clamps AQI 0 to 1 and 7 to 5'`, `'returns null air quality for an empty list'`, `'throws ServerException for an empty weather list'` (current and forecast), `'builds a snapshot with the given city and fetchedAt'`; city mapper round trip with and without a state. Cache key: `'rounds to 2 decimals'` (`18.5204, 73.8567` → `"18.52,73.86"`), `'gives GPS jitter the same key'` (`18.52041` vs `18.52049`), `'keeps negative coordinates'`, `'writes -0.00 as 0.00'` (`-0.001`).
- **Covers:** AC-4.2, D4 (UTC + offset), D7, spec §13 (missing fields, AQI clamp, empty `weather[]`)
- **Done when:** `flutter test test/features/weather/data` passes, with 100 % coverage of these files.
- [x] done

### T13. Add `WeatherApi` and `WeatherRemoteDataSource`  · layer: data
- **Files:** `lib/features/weather/data/datasources/weather_api.dart` (+ `.g.dart`), `lib/features/weather/data/datasources/weather_remote_data_source.dart`, `test/features/weather/data/datasources/weather_remote_data_source_test.dart`.
- **Do:**
  - `@lazySingleton @RestApi() abstract class WeatherApi { @factoryMethod factory new(Dio dio) = _WeatherApi; @GET('/data/2.5/weather') Future<CurrentWeatherDto> current(@Query('lat') double lat, @Query('lon') double lon); @GET('/data/2.5/forecast') Future<ForecastResponseDto> forecast(...); @GET('/data/2.5/air_pollution') Future<AirPollutionDto> airPollution(...); }`. No base URL (it comes from core's `Dio`). The doc says the `appid` and `units=metric` come from `ApiKeyInterceptor`. If retrofit_generator 10.3 rejects the `factory new` syntax, use `factory WeatherApi(Dio dio) = _WeatherApi;` and record that in the build notes.
  - `@lazySingleton class WeatherRemoteDataSource { new(this._api); Future<CurrentWeatherDto> current(double lat, double lon) => guardRequest(() => _api.current(lat, lon)); … }` (three methods).
  - Run build_runner and check the registrations in `injection.config.dart`.
- **Tests:** build the real chain: `createDio(config: testConfig-like AppConfig, logger: AppLogger(Talker(settings: TalkerSettings(useConsoleLogs: false))), retryDelays: const [])`, then `DioAdapter(dio: dio, matcher: const UrlRequestMatcher())`, then `WeatherRemoteDataSource(WeatherApi(dio))`. Answer with the fixtures. Cases: `'requests /data/2.5/weather with lat, lon, appid and units=metric, and no lang'` (inspect the captured `RequestOptions.queryParameters` from a `replyCallback`), the same for forecast and air pollution, `'parses the current weather fixture'`, and for each of 401 / 404 / 429 / 500 / a connection error: `'throws ${Exception} for $case'` → `UnauthorizedException`, `NotFoundException`, `RateLimitException`, `ServerException(statusCode: 500)`, `NetworkException`. Also `'throws ServerException for an unreadable body'` (reply `{"cod":200}` to `/weather`).
- **Covers:** AC-4.5, spec §7 endpoints, CLAUDE.md data chain
- **Done when:** `flutter test test/features/weather/data/datasources` passes.
- [x] done

### T14. Add `WeatherLocalDataSource`  · layer: data
- **Files:** `lib/features/weather/data/datasources/weather_local_data_source.dart`, its test.
- **Do:** `@lazySingleton class WeatherLocalDataSource { new(this._db); Future<CachedWeatherRow?> read(String key); Future<void> write({required String key, required String cityJson, required String payloadJson, required DateTime fetchedAt}); }`. Read: `(_db.select(_db.cachedWeather)..where((t) => t.cacheKey.equals(key))).getSingleOrNull()`. Write: `_db.into(_db.cachedWeather).insertOnConflictUpdate(CachedWeatherCompanion.insert(...))`. Wrap both in a private `_guard` with `on Exception catch (e, st) → Error.throwWithStackTrace(CacheException('…: $e'), st)` (the `PreferencesStore._write` pattern). The class doc: only this class touches `cached_weather`.
- **Tests** (`AppDatabase(NativeDatabase.memory())`, closed in `tearDown`): `'returns null for a key that is not cached'`, `'reads back what it wrote'` (`fetchedAt` keeps UTC and milliseconds), `'overwrites the row for the same key'`, `'throws CacheException when the table is broken'` (`await db.customStatement('DROP TABLE cached_weather')`, then read → `CacheException`; the same for write).
- **Covers:** AC-4.3, spec §7 Drift
- **Done when:** `flutter test test/features/weather/data/datasources` passes.
- [x] done

### T15. Add `WeatherRepositoryImpl`  · layer: data
- **Files:** `lib/features/weather/data/repositories/weather_repository_impl.dart`, its test.
- **Do:** `@LazySingleton(as: WeatherRepository) class WeatherRepositoryImpl implements WeatherRepository { new(this._remote, this._local, this._clock, this._logger); }`
  - `getCached(c) => guardResult(() async { final row = await _local.read(weatherCacheKey(c.lat, c.lon)); if (row == null) return null; return _decode(row); })`. `_decode`: `try { if ((jsonDecode(row.cityJson), jsonDecode(row.payloadJson)) case (final Map<String, Object?> city, final Map<String, Object?> payload)) return WeatherPayloadDto.fromJson(payload).toSnapshot(city: WeatherCityDto.fromJson(city).toEntity(), fetchedAt: row.fetchedAt.toUtc()); } on Exception catch (e, st) { Error.throwWithStackTrace(CacheException('Unreadable cached weather: $e'), st); } throw const CacheException('Cached weather is not a JSON object');`. This catches `FormatException`, `CheckedFromJsonException` and the mapper's `ServerException` (T8), and no `Error` is caught.
  - `fetch(city) => guardResult(() async { … })`:
    1. Start `currentF = _remote.current(city.lat, city.lon)`, `forecastF = _remote.forecast(...)` and `airF = _airOrNull(city)` together.
    2. `final (current, forecast) = await (currentF, forecastF).wait;` inside `try … on ParallelWaitError<(CurrentWeatherDto?, ForecastResponseDto?), (AsyncError?, AsyncError?)> catch (e) { final first = e.errors.$1 ?? e.errors.$2!; Error.throwWithStackTrace(first.error, first.stackTrace); }`. The current call's error wins (spec §7). The record `.wait` attaches handlers to both futures, so neither error goes unhandled.
    3. `final air = await airF;` and `final fetchedAt = _clock.now();` then `payload = WeatherPayloadDto(current:, forecast:, air:)`, then `snapshot = payload.toSnapshot(city: city, fetchedAt: fetchedAt)`. Mapping before the write means a bad payload is never cached.
    4. Log a warning if the raw `air?.items.firstOrNull?.main.aqi` is outside 1–5 (Open point 7).
    5. `try { await _local.write(key: weatherCacheKey(city.lat, city.lon), cityJson: jsonEncode(city.toWeatherCityDto().toJson()), payloadJson: jsonEncode(payload.toJson()), fetchedAt: fetchedAt); } on CacheException catch (e) { _logger.warning('Could not cache weather: $e'); }`, then return `snapshot`.
  - `_airOrNull(city)`: `try { return await _remote.airPollution(...); } on AppException catch (e) { _logger.warning('Air quality unavailable: $e'); return null; }` (Q14).
  - Logs never contain the API key or full coordinates beyond the 2-dp cache key.
- **Tests** (mocktail sources and logger, fake `Clock`, DTOs from fixtures; `registerFallbackValue` for named args as needed):
  - `getCached`: `'returns null on a cache miss'`, `'reads the row under the D7 key for the coordinates'` (verify `read('18.52,73.86')`), `'returns the decoded snapshot with the row fetchedAt'`, `'returns CacheFailure for a row that is not JSON'`, `'… for a payload missing fields'`, `'… for an empty weather list'`, `'returns CacheFailure when the read throws'`.
  - `fetch`: `'returns the snapshot and writes the row with clock.now()'` (capture the `write` arguments; `payloadJson` decodes back to the same DTO; `cityJson` holds the city's exact coordinates), `'uses the exact coordinates for requests'`, `'returns null air quality and warns when air pollution fails'`, `'returns the current failure when current and forecast both fail'` (current 401, forecast 500 → `UnauthorizedFailure`), `'returns the forecast failure when only the forecast fails'`, `'still succeeds and warns when the cache write fails'`, `'warns when AQI is outside 1–5'`, `'returns ServerFailure and writes nothing for an empty weather list'`.
- **Covers:** AC-4.1, AC-4.2, AC-4.3, D1, D7, spec §13 (AQI failure, both fail, corrupt row, write failure)
- **Done when:** `flutter test test/features/weather/data` passes with ≥ 90 % coverage of `lib/features/weather/data` (aim for 100 %).
- [x] done

### T16. Add reverse geocoding (data)  · layer: data
- **Files:** `lib/features/location/data/models/city_dto.dart` (+ gen), `lib/features/location/data/mappers/city_mapper.dart`, `lib/features/location/data/datasources/{geocoding_api,geocoding_remote_data_source}.dart` (+ `geocoding_api.g.dart`), `lib/features/location/data/repositories/geocoding_repository_impl.dart`, fixtures `test/fixtures/{reverse_geocoding,reverse_geocoding_no_state,reverse_geocoding_empty}.json`, and tests.
- **Do:**
  - `CityDto({required String name, required String country, required double lat, required double lon, String? state})`. `local_names` is ignored (Q20). `extension CityDtoToEntity on CityDto { City toEntity() }`.
  - `@lazySingleton @RestApi() abstract class GeocodingApi { @factoryMethod factory new(Dio dio) = _GeocodingApi; @GET('/geo/1.0/reverse') Future<List<CityDto>> reverse(@Query('lat') double lat, @Query('lon') double lon, @Query('limit') int limit); }`. The doc says F6 adds `direct`.
  - `@lazySingleton class GeocodingRemoteDataSource { static const reverseLimit = 1; Future<CityDto> cityAt(double lat, double lon) async { final results = await guardRequest(() => _api.reverse(lat, lon, reverseLimit)); return results.firstOrNull ?? (throw const NotFoundException('No place at these coordinates')); } }`
  - `@LazySingleton(as: GeocodingRepository) class GeocodingRepositoryImpl { Future<Result<City>> cityAt(Coordinates c) => guardResult(() async => (await _remote.cityAt(c.lat, c.lon)).toEntity()); }`
  - Run build_runner.
- **Tests:** DTO from fixture with and without state; mapper; remote on the real `createDio` chain: `'requests /geo/1.0/reverse with lat, lon, limit=1, appid and no lang'`, `'returns the first place'`, `'throws NotFoundException for an empty list'`, plus 401 and a connection error. Repository: `'returns the city'`, `'returns NotFoundFailure when geocoding finds nothing'`, `'returns NetworkFailure offline'`.
- **Covers:** AC-1.1 (city name), AC-7.3 (data side), spec §7 location
- **Done when:** `flutter test test/features/location` passes; location data is at ≥ 90 %.
- [x] done

### T17. Add the F3 ARB keys  · layer: l10n
- **Files:** `lib/core/l10n/arb/app_en.arb`, `lib/core/l10n/arb/app_hi.arb`, `lib/core/l10n/gen/*`.
- **Do:** add every key in spec §10's "New keys" table with exactly that EN and HI text. In `app_en.arb`, give each an `@key` with a `description` and typed `placeholders` (`String` for preformatted values, `temp`, `city`, `time`, `day`, `label`, `direction`, `units`, `value`, `unit`, `country`, `date`, `speed`, `sunrise`, `sunset`, `feelsLike`, `high`, `low`, `condition`; `int` for `hours`, `days`, `aqi`, `percent`), each with an `example`. Add no metadata in `app_hi.arb` (`arb_test`). Group the keys after the existing weather labels with a comment-free layout like the existing file. If gen-l10n rejects the non-plural Hindi `updatedDaysAgo`, write it as `{days, plural, other{{days} दिन पहले अपडेट हुआ}}`. Run `flutter gen-l10n`.
- **Tests:** existing `test/core/l10n/arb_test.dart` (same keys, same top-level placeholders, no `!`; `homeNoLocationTitle` ends with `?`, which the title rule allows) and `l10n_test.dart`. Add to `l10n_test.dart`: `'formats the plural and select keys'`. Check `updatedDaysAgo(days: 1)` → "Updated 1 day ago" and `days: 3` → "Updated 3 days ago"; `compassShort(direction: 'nw')` → "NW"; `windSemanticLabel(speed: '12', units: 'metric', direction: 'north-west')` → "Wind 12 kilometres per hour from north-west", in en and hi.
- **Covers:** spec §10, AC-1.10 (strings exist), AC-3.1 copy
- **Done when:** `flutter test test/core/l10n` passes, and `flutter gen-l10n` gives no further diff.
- [x] done

### T18. Add `ConditionLabel`, `ConditionTintMapper` and `CompassDirection`  · layer: core (presentation helpers)
- **Files:** `lib/core/utils/{condition_label,condition_tint_mapper,compass_direction}.dart`, tests under `test/core/utils/`.
- **Do:**
  - `abstract final class ConditionLabel { static String of(int code, AppLocalizations l10n) => switch (code) { … }; }`, following spec §10's table exactly (771, 781 → `condThunderstorm`, Q23; unknown → `condCloudy`). The doc cites D3: never OpenWeather's `description`.
  - `abstract final class ConditionTintMapper { static ConditionTintKey keyFor({required int code, required bool isDay}) }`: 2xx thunder, 3xx drizzle, 5xx rain, 6xx snow, 7xx atmosphere, 800 `isDay ? clearDay : clearNight`, 801–804 and unknown → clouds. The doc cites DESIGN.md §3.2. It takes a code, not `ConditionGroup`, so core imports no feature.
  - `enum CompassDirection { n, ne, e, se, s, sw, w, nw; static CompassDirection fromDegrees(num degrees) => values[((degrees % 360) / 45).round() % 8]; }`. The doc says the `name` is the ARB select key (`compassShort`, `compassLong`).
- **Tests:** `ConditionLabel`: one case per row of §10 (200, 232, 300, 321, 500, 501, 502, 504, 511, 520, 521, 522, 531, 550, 600, 622, 701, 711, 721, 731, 741, 751, 761, 762, 771, 781, 800, 801, 802, 803, 804, 999) in en, plus one hi check. `ConditionTintMapper`: every group, clear day vs night, partly cloudy at night → clouds, unknown. `CompassDirection.fromDegrees`: 0 → n, 22.4 → n, 22.5 → ne, 337.5 → n (rounds to 8 → wraps), 359 → n, 360 → n, 315 → nw, 180 → s.
- **Covers:** AC-1.3, AC-1.4, AC-1.7 (compass), AC-1.10, D3
- **Done when:** `flutter test test/core/utils` passes at 100 % for these files.
- [x] done

### T19. Add `UnitFormatter` and `DateFormatter`  · layer: core (presentation helpers)
- **Files:** `lib/core/utils/{unit_formatter,date_formatter}.dart`, tests.
- **Do:**
  - `@immutable class UnitFormatter { const new({required this.units, required this.locale}); final Units units; final String locale; }`, where `locale` is `AppLocalizations.localeName`. All input is metric (D2). Methods return the number only. Labels come from ARB through `…Unit(l10n)`:
    - `String temperature(double celsius)`: convert (°F = c × 9/5 + 32), `round()`, and `-0` → `0` (`value == 0 ? 0 : value`), then `NumberFormat.decimalPattern(locale)`. `String temperatureUnit(AppLocalizations l10n)` → `unitCelsius` / `unitFahrenheit`.
    - `String windSpeed(double metresPerSecond)`: km/h = × 3.6, mph = × 2.236936, rounded. `windUnit(l10n)`.
    - `String pressure(int hectopascals)`: metric integer; imperial `hPa × 0.0295299830714`, 2 decimals (`NumberFormat('0.00', locale)`). `pressureUnit(l10n)`.
    - `String visibility(int metres)`: km or mi (`/ 1609.344`), 1 decimal when < 10, else integer. `visibilityUnit(l10n)`.
    - `String percent(num value)` (rounded integer) and `static int popPercent(double pop) => (pop * 100).round();`.
    - Every branch is an exhaustive `switch (units)`.
  - `abstract final class DateFormatter` (D4: **the only place** the offset shift happens):
    - `static DateTime cityTime(DateTime utc, Duration offset) => utc.toUtc().add(offset);`. The result is UTC-flagged, so `DateFormat` prints its fields unchanged. Never call `toLocal()`.
    - `static String time(DateTime utc, Duration offset, String locale) => DateFormat.Hm(locale).format(cityTime(utc, offset));` (Q28)
    - `static String weekdayShort(DateTime cityDate, String locale) => DateFormat.E(locale).format(cityDate);`. `cityDate` is already city-local (`DailyForecast.date`).
    - `static String dayLabel({required DateTime cityDate, required bool isToday, required AppLocalizations l10n})` → `l10n.today` or `weekdayShort(cityDate, l10n.localeName)`.
    - `static String heroDate(DateTime utc, Duration offset, String locale) => DateFormat.MMMEd(locale).format(cityTime(utc, offset));` (Open point 3)
    - `static String updated({required DateTime fetchedAt, required DateTime now, required AppLocalizations l10n})`: under 1 min → `updatedJustNow`, under 60 min → `updatedAgo(minutes:)`, under 24 h → `updatedHoursAgo(hours:)`, else `updatedDaysAgo(days:)` (floored). A negative difference (clock skew) counts as just now.
- **Tests** (`setUpAll(() => initializeDateFormatting())` from `package:intl/date_symbol_data_local.dart`; l10n from `lookupAppLocalizations`):
  - `UnitFormatter`: metric and imperial temperatures (28 → "28" / "82"; −0.4 → "0" in both; −0.6 °C → "-1"; 30.5 → "31"); wind 3.33 m/s → "12" km/h / "7" mph; pressure 1012 → "1012" / "29.88"; visibility 10000 → "10" km / "6.2" mi, 6500 → "6.5" km, 20000 → "20" km; percent; `popPercent(0.2)` → 20; unit labels for both systems.
  - `DateFormatter`: `'shifts by a +05:30 offset'`, `'shifts by a −03:30 offset across midnight'`, `'formats HH:mm in en and hi'` (18:00), `'formats the short weekday in en and hi'`, `'says Today for the city's today'`, `'formats the hero date'` ("Tue, Dec 3" en; record hi's output), and `updated` at 30 s, 59 s, 1 min, 25 min, 59 min, 60 min, 23 h, 24 h, 3 days, and −5 s.
- **Covers:** AC-1.3, AC-1.5 (times), AC-1.6 (weekday/Today), AC-1.7 (sunrise/sunset), AC-1.9, AC-5.1, AC-5.2, D2, D4, spec §10 formatting
- **Done when:** `flutter test test/core/utils` passes at 100 % for these files.
- [x] done

### T20. Add `WeatherBloc`  · layer: presentation (state)
- **Files:** `lib/features/weather/presentation/bloc/{weather_event,weather_state,weather_bloc}.dart` (+ freezed), `test/features/weather/presentation/bloc/weather_bloc_test.dart`. Delete `lib/features/weather/presentation/.gitkeep`.
- **Do:**
  - Events (freezed sealed, docs per case): `requested() = WeatherRequested`, `refreshed() = WeatherRefreshed`, `locationAccessRequested() = WeatherLocationAccessRequested`, `homeCityPicked(City city) = WeatherHomeCityPicked`, `appSettingsRequested() = WeatherAppSettingsRequested`, `locationSettingsRequested() = WeatherLocationSettingsRequested`.
  - States: `initial() = WeatherInitial`, `loading() = WeatherLoading`, `loaded({required WeatherBundle bundle, required DateTime now, @Default(false) bool isRefreshing, Failure? refreshFailure}) = WeatherLoaded`, `noLocation({@Default(false) bool isRequesting, Failure? blockedBy}) = WeatherNoLocation`, `error(Failure failure) = WeatherError`.
  - `@injectable class WeatherBloc extends Bloc<WeatherEvent, WeatherState>`, with the constructor exactly as in spec §8 (eight use cases + `Clock`). Register: `on<WeatherRequested>(_onRequested, transformer: restartable())`, `on<WeatherRefreshed>(_onRefreshed, transformer: droppable())`, `on<WeatherLocationAccessRequested>(_onLocationAccess, transformer: droppable())`, `on<WeatherHomeCityPicked>(_onHomeCityPicked)`, `on<WeatherAppSettingsRequested>((_, _) async { await _openAppSettings(); })`, and the same for location settings.
  - `_onRequested`: `emit(const WeatherState.loading()); await _load(emit, onScreen: null, showCache: true);`
  - `_onRefreshed`: `switch (state)`: `WeatherLoaded(:final bundle) && final current` → `emit(current.copyWith(isRefreshing: true, refreshFailure: null, now: _clock.now()))`, then `await _load(emit, onScreen: bundle, showCache: false)`; every other state → return (exhaustive, no wildcard).
  - `_load(Emitter emit, {required WeatherBundle? onScreen, required bool showCache})`, following spec §8 steps 1–6:
    - `switch (await _resolveLocation())`: `NoLocation()` → `emit(const WeatherState.noLocation())`; `HomeCityLocation(:final city)` → `coords = Coordinates(lat: city.lat, lon: city.lon)`, `cached = _cacheOrNull(await _getCachedWeather(coords))`, `target = city`; `DeviceLocation(:final coordinates)` → `cached = …`, then `target = cached?.city.copyWith(lat:, lon:)` or `switch (await _getCityFromCoordinates(coordinates)) { Success(:final value) => value.copyWith(lat: coordinates.lat, lon: coordinates.lon), Err(:final failure) → _fail(emit, failure, fallback: cached ?? onScreen); return; }`.
    - `_cacheOrNull`: `Success(:final value) => value`, `Err()` → null (a cache failure is a miss).
    - `if (showCache && cached != null) emit(WeatherState.loaded(bundle: cached, now: _clock.now(), isRefreshing: true));`
    - `switch (await _fetchWeather(target))`: `Success(:final value)` → `emit(loaded(bundle: value, now: _clock.now()))`; `Err(:final failure)` → `_fail(emit, failure, fallback: (showCache ? cached : null) ?? onScreen)`.
    - `_fail`: fallback null → `emit(WeatherState.error(failure))`; otherwise `final now = _clock.now(); emit(WeatherState.loaded(bundle: fallback.restampedAt(now), now: now, refreshFailure: failure));`.
  - `_onLocationAccess`: if `state` is not `WeatherNoLocation`, return (exhaustive switch). `emit(const WeatherState.noLocation(isRequesting: true));`, then `switch (await _requestLocationPermission())`: `Success()` → `add(const WeatherEvent.requested())` (Open point 6); `Err(failure: LocationPermanentlyDeniedFailure() || LocationServiceDisabledFailure())` → `emit(WeatherState.noLocation(blockedBy: failure))` (bind it with `Err(:final failure)` and an inner exhaustive switch listing **every** `Failure` case, no wildcard); every other failure → `emit(const WeatherState.noLocation())`.
  - `_onHomeCityPicked`: `await _setHomeCity(event.city);` (the result is ignored, as F2 does: the in-memory value still reads back this session), then `add(const WeatherEvent.requested())`.
  - No `try/catch`, no `is`. Every `Result`, `LocationSource`, `Failure` and `WeatherState` read is an exhaustive switch. Class and method docs explain *why* (D1 cache first, droppable refresh, restartable retry). Run build_runner.
- **Tests** (`bloc_test`; mocktail mocks of every use case; a fake `Clock` with a fixed `now`; `registerFallbackValue` for `Coordinates`, `City`; bundles from `weather_fixtures`). One `blocTest` per row of spec §8's table, named by behaviour, including:
  - `'emits [loading, noLocation] when there is no location source'`
  - `'emits [loading, loaded(fresh)] for the home city with no cache'`
  - `'emits [loading, loaded(cached, refreshing), loaded(fresh)] when a cache exists and the fetch succeeds'`
  - `'keeps the cached bundle with refreshFailure when the fetch fails after a cache hit'`
  - `'emits [loading, error] when the fetch fails with no cache'`
  - `'treats a CacheFailure as a miss'`
  - `'reuses the cached city name and skips reverse geocoding for a device location'` (`verifyNever(getCityFromCoordinates)`, and `fetchWeather` called with the cached name and the **device** coordinates)
  - `'geocodes the device position when there is no cache'`
  - `'emits [loading, error(NotFoundFailure)] and does not fetch when geocoding finds nothing'`
  - refresh: `'emits [loaded(refreshing), loaded(fresh)] on a successful refresh'`, `'keeps the content restamped with refreshFailure when a refresh fails offline'` (seed a bundle fetched 11 min before the clock → `isStale` true in the last state), `'emits noLocation when the source is gone on refresh'`, `'does nothing on refresh from a non-loaded state'` (one test per state: initial, loading, noLocation, error), `'drops a second refresh while one is running'` (a `Completer` holds `fetchWeather`; two `refreshed` events → `fetchWeather` called once), `'keeps the content when geocoding fails on refresh'`
  - `'restarts the load when requested again'` (the first `fetchWeather` is held by a `Completer`; the second `requested` wins and the first's result is never emitted)
  - location: `'loads after access is granted'` (`[noLocation(isRequesting: true), loading, loaded(fresh)]`), `'returns to noLocation when access is denied'`, `'emits noLocation with blockedBy when access is denied forever'`, `'emits noLocation with blockedBy when location services are off'`, `'returns to noLocation for any other failure'`, `'ignores locationAccessRequested outside noLocation'`, `'drops a second locationAccessRequested while one runs'`
  - `'saves the picked home city and loads it'` (`verifyInOrder([setHomeCity(city), resolve()])`), `'loads even when saving the home city fails'`
  - `'opens app settings and emits nothing'`, `'opens location settings and emits nothing'` (each also with an `Err` result)
  - `'emits nothing when no event is added'` (the Bloc has no settings dependency: AC-1.9 and AC-1.10 at the Bloc level)
- **Covers:** AC-2.1, AC-2.2, AC-3.2, AC-3.3 (state), AC-3.4 (state), AC-4.1, AC-6.1, AC-6.3, AC-6.4 (state), AC-7.1 (state), AC-7.2, AC-7.3 (state), D1, spec §8
- **Done when:** `flutter test test/features/weather/presentation/bloc` passes with ≥ 90 % coverage of the Bloc (aim for 100 %).
- [x] done

### T21. Share the location sheet and give `EmptyStateView` a loading primary  · layer: core (widgets)
- **Files:** `git mv lib/features/onboarding/presentation/widgets/location_access_sheet.dart lib/core/widgets/location_access_sheet.dart`, `git mv test/features/onboarding/presentation/widgets/location_access_sheet_test.dart test/core/widgets/location_access_sheet_test.dart`, `lib/features/onboarding/presentation/pages/onboarding_page.dart` (import), `test/features/onboarding/presentation/pages/onboarding_page_test.dart` (import), `lib/core/widgets/empty_state_view.dart`, `test/core/widgets/empty_state_view_test.dart`. Delete `lib/features/onboarding/presentation/widgets/` if it's now empty.
- **Do:**
  - The sheet moves unchanged. Update its doc: "Shared by onboarding and Home (F3), so it lives in core."
  - `EmptyStateView`: add `this.isPrimaryLoading = false` and the field `/// Shows the primary button's loading state, for example while the permission dialog is open. final bool isPrimaryLoading;`, and pass `isLoading: isPrimaryLoading` to `AppButton.primary` (Open point 2).
- **Tests:** moved sheet tests pass with only the import changed. Empty state: `'shows the primary button loading when isPrimaryLoading is set'` (`AppButton.isLoading` true, and a tap doesn't call `onPressed`). The existing `EmptyStateView` / `AppErrorView` goldens must pass **without** `--update-goldens`.
- **Covers:** AC-3.2 (loading), AC-3.3 (sheet), Q9
- **Done when:** `flutter test test/core/widgets test/features/onboarding test/goldens` passes, `git diff --stat test/goldens` is empty, and `grep -rn "onboarding/presentation/widgets" lib test` finds nothing.
- [x] done

### T22. Build the shell: `AdaptiveScaffold`, tab routes and placeholder pages  · layer: presentation (routing)
- **Files:** `lib/app/view/adaptive_scaffold.dart`, `lib/app/view/main_shell_page.dart`, `lib/app/router/app_router.dart` (+ `.gr.dart`), `lib/features/weather/presentation/pages/{home_page,day_detail_page}.dart` (placeholders for now), `lib/features/favorites/presentation/pages/favorites_page.dart`, `lib/features/settings/presentation/pages/settings_page.dart`, `test/app/view/adaptive_scaffold_test.dart`, `test/app/router/app_router_test.dart`, `test/app/app_test.dart`, and placeholder page tests. Delete `lib/features/favorites/presentation/.gitkeep`.
- **Do:**
  - `AdaptiveScaffold` (`StatelessWidget`): `const new({required this.selectedIndex, required this.onDestinationSelected, required this.child, super.key})`. `LayoutBuilder` → `switch (AppBreakpoints.windowSizeOf(width))`:
    - `compact` → `Scaffold(body: child, bottomNavigationBar: NavigationBar(selectedIndex:, onDestinationSelected:, destinations: [...]))`.
    - `medium || expanded` → `Scaffold(body: Row(children: [SafeArea(right: false, child: NavigationRail(selectedIndex:, onDestinationSelected:, extended: AppBreakpoints.isRailExtended(width), labelType: extended ? NavigationRailLabelType.none : null, destinations: [...])), Expanded(child: child)]))`. **Gotcha:** the theme sets `labelType: all`, and an extended rail asserts unless it is `none`. Pass `none` when extended, and null to use the theme otherwise.
    - Destinations from a private list: Home `home_rounded`, Favourites `star_rounded`, Settings `settings_rounded`, with labels `context.l10n.tabHome/tabFavorites/tabSettings`. All styling comes from `navigationBarTheme` / `navigationRailTheme`. The class doc cites DESIGN.md §5.1 and §3.10.
  - `MainShellPage.build` → `AutoTabsRouter(routes: const [HomeRoute(), FavoritesRoute(), SettingsRoute()], builder: (context, child) { final tabs = AutoTabsRouter.of(context); return AdaptiveScaffold(selectedIndex: tabs.activeIndex, onDestinationSelected: tabs.setActiveIndex, child: child); })`. Update its doc.
  - Router: the `MainShellRoute` entry gains `children: [AutoRoute(page: HomeRoute.page, path: 'home', initial: true), AutoRoute(page: FavoritesRoute.page, path: 'favorites'), AutoRoute(page: SettingsRoute.page, path: 'settings')]`, and a root `AutoRoute(page: DayDetailRoute.page, path: '/city/day')` is added. Update the class doc.
  - Placeholders (`@RoutePage()`, `const` constructors, docs saying which feature fills them): `HomePage` → `const Scaffold()` (T29 replaces it), `FavoritesPage` → `const Scaffold()` (F7), `SettingsPage` → `const Scaffold()` (F8), `DayDetailPage({required this.day, required this.city, required this.utcOffset, super.key})` → `Scaffold(appBar: AppBar())` (F5; the doc explains `city` and `utcOffset`, Q3).
  - Run build_runner. In `.gr.dart`, check that `DayDetailRoute({required DailyForecast day, required City city, required Duration utcOffset, Key? key})` exists.
- **Tests:**
  - `adaptive_scaffold_test.dart` (pump inside `pumpApp` with `tester.view.physicalSize`; `addTearDown(tester.view.reset)`): `'shows a bottom NavigationBar under 600'` (390), `'shows a NavigationRail from 600'` (700, not extended), `'extends the rail from 1200'` (1280, `extended` true, no assertion), `'reports the tapped destination'`, `'labels the destinations in Hindi under hi'`, `'marks the selected destination'`.
  - Router: `'has Home (initial), Favourites and Settings under the shell'` (`routeNamed(MainShellRoute.name).children!.routes` names, paths `home`/`favorites`/`settings`, and `initial` on Home), `'has day detail at /city/day with no guard'`, and the root-route count test now lists four names.
  - `app_test.dart`: `'opens the main shell on the Home tab'` (`find.byType(HomePage)` finds one), `'switches to the Favourites and Settings tabs'` (tap the `NavigationBar` labels → `FavoritesPage` / `SettingsPage`). All existing tests still pass.
  - Placeholder pages: `'builds'` (and for `DayDetailPage`, `'keeps the day, city and offset it was given'`).
- **Covers:** AC-9.1, AC-8.2 (route contract), spec §5 shell, §9, Q1, Q3
- **Done when:** `flutter test test/app test/features` passes and build_runner gives no further diff.
- [x] done

### T23. Build the 5-day list widgets and `LastUpdatedLabel`  · layer: presentation (widgets)
- **Files:** `lib/features/weather/presentation/widgets/{temperature_range_bar,daily_forecast_row,daily_forecast_list,last_updated_label}.dart`, tests under `test/features/weather/presentation/widgets/`.
- **Do** (all `const` constructors, plain values or entities, no logic beyond formatting; sizes as named `static const`s with DESIGN.md citations; colours via `context.colors` / `colorScheme`):
  - `TemperatureRangeBar({required double min, required double max, required double rangeMin, required double rangeMax})`: `static const double height = 4;`. A track (`colorScheme.surfaceContainer`, `AppRadius.borderFull`) with a `primary` fill positioned by `LayoutBuilder`: `start = (min − rangeMin) / span`, `end = (max − rangeMin) / span`, where `span == 0` → full width (edge case). Clamp to 0..1. Decorative (`ExcludeSemantics`).
  - `DailyForecastRow({required DailyForecast day, required UnitFormatter units, required double rangeMin, required double rangeMax, required VoidCallback onTap})`: `static const double minHeight = 56, dayLabelWidth = 64, iconSize = 28, chevronSize = 20;`. Layout: day label (`titleMedium`, `DateFormatter.dayLabel`), icon (`WeatherIconMapper.iconFor(code: day.dominantCondition.code, isDay: true).svg(…, excludeFromSemantics: true)`), rain caption (`colors.rain`, only when `popPercent ≥ 10`), min (`bodyMedium` muted, tabular), the bar (`Expanded`), max (`titleMedium`, tabular), chevron. Wrap it in `Semantics(button: true, label: l10n.dailySemanticLabel(day:, high:, low:, condition: ConditionLabel.of(...)), excludeSemantics: true, child: InkWell(onTap:, child: ConstrainedBox(minHeight: minHeight, …)))`. Temperatures use `l10n.degreesValue(value: units.temperature(x))`. At text scale ≥ 2.0 the row must not overflow: let the label wrap and the row grow taller.
  - `DailyForecastList({required List<DailyForecast> days, required UnitFormatter units, required ValueChanged<DailyForecast> onDayTap})`: a `Card` with `SectionHeader(title: l10n.fiveDayForecast)` and the rows separated by `Divider(height: 1)` (theme colour). `rangeMin` / `rangeMax` over all the days.
  - `LastUpdatedLabel({required DateTime fetchedAt, required DateTime now, required bool isStale})`: `bodySmall`, centred. Fresh → `colors.inkFaint`; stale → `colors.warning` + `Icons.schedule_rounded` (size from a named constant). Text from `DateFormatter.updated`.
- **Tests:** range bar geometry: `'spans the day within the overall range'` (read the fill's `left`/`width` from `tester.getRect`), `'fills the track when the overall range is zero'`, `'draws a zero-width day at its position when min == max'`. Row: `'shows Today for today and the short weekday otherwise'`, `'hides the rain chance under 10 %'`, `'shows 10 % and above in the rain colour'`, `'shows °F values with imperial units'`, `'calls onTap'`, `'is at least 56 high'`, `'has one button label: "Wed, high 30, low 20, clear, opens details"'` (`isSemantics(isButton: true, label: …)`), `'excludes the icon from semantics'`, `'does not overflow at text scale 2.0 on 320 wide'`. List: `'shows up to 5 rows under the 5-day header'`. Label: `'says just now in ink-faint when fresh'`, `'shows minutes, hours and days'`, `'turns warning with a clock icon when stale'`.
- **Covers:** AC-1.6, AC-5.1, AC-5.2, AC-8.2 (tap), spec §11 (daily label)
- **Done when:** `flutter test test/features/weather/presentation/widgets` passes.
- [x] done

### T24. Build `HourlyTile` and `HourlyForecastStrip`  · layer: presentation (widgets)
- **Files:** `lib/features/weather/presentation/widgets/{hourly_tile,hourly_forecast_strip}.dart`, tests.
- **Do:**
  - `HourlyTile({required String timeLabel, required double temp, required int code, required bool isDay, required UnitFormatter units, required String semanticLabel, double? pop, bool isNow = false})`: `static const double width = 52, iconSize = 32;`. A column of time (`bodySmall`, muted), icon (`excludeFromSemantics`), temperature (`titleMedium`, tabular, `degreesValue`), and rain (`colors.rain`, when `pop` is non-null and `popPercent ≥ 10`). "Now" tile: `colorScheme.primaryContainer` background, `AppRadius.borderMd`. Wrap in `Semantics(label: semanticLabel, excludeSemantics: true)`. The **width is fixed; the height follows the content** (no fixed height), so text scale grows the tile vertically.
  - `HourlyForecastStrip({required CurrentWeather current, required List<ForecastSlot> slots, required UnitFormatter units})`: a `Card` with `SectionHeader(l10n.next24Hours)`. Tile 1 is "Now" from `current` (`timeLabel: l10n.now`, no pop, Q10). Tiles 2–8 are `slots.take(hourlyCount − 1)` with `DateFormatter.time(slot.time, current.timezoneOffset, l10n.localeName)`. Build the semantics labels here with `hourlySemanticLabel` / `hourlySemanticLabelWithRain`. Layout: a horizontal `SingleChildScrollView` + `IntrinsicHeight` + `Row` (8 fixed-width tiles, so intrinsic sizing is cheap), so the strip is as tall as the tallest tile and never clips. If the coder prefers a `ListView`, it must measure the height first; the `SingleChildScrollView` version is the default.
- **Tests:** `'labels the first tile Now from the current weather'`, `'shows 7 forecast tiles in city time'` (+05:30 offset → "18:00" for a 12:30 UTC slot), `'uses the night icon for a night slot'` (the `SvgPicture` asset is the night variant), `'hides rain under 10 %'`, `'gives each tile one merged label'` ("18:00, 27 degrees, partly cloudy, 20 percent chance of rain"), `'grows taller at text scale 1.3 without clipping'` (tile height at 1.3 > height at 1.0, width unchanged, no overflow), `'shows °F in imperial'`.
- **Covers:** AC-1.5, AC-1.9, D4, spec §11 (hourly label, text scale 1.3)
- **Done when:** `flutter test test/features/weather/presentation/widgets` passes.
- [x] done

### T25. Build `AirQualityCard`  · layer: presentation (widgets)
- **Files:** `lib/features/weather/presentation/widgets/air_quality_card.dart`, test.
- **Do:** `AirQualityCard({required AirQuality airQuality})`: `static const double activeSegmentHeight = 12, segmentHeight = 6;`. Header row: `Text(l10n.airQuality, titleMedium)` + a pill (`context.aqi.backgroundFor(aqi)` bg, `foregroundFor(aqi)` text, `AppRadius.borderFull`, "3 · Moderate"). The scale: 5 `Expanded` segments coloured `backgroundFor(i)`, the active one `activeSegmentHeight` tall, aligned to the bottom, gaps `AppSpacing.s1`, decorative. Pollutants: 4 columns (PM2.5, PM10, O₃, NO₂) with the label caption, the value (`titleMedium`, tabular, `NumberFormat.decimalPattern(locale)` rounded to an integer), and `unitMicrogramsPerCubicMetre` caption. Private `_aqiLabel(int aqi, l10n)` (1–4 explicit, otherwise `aqiVeryPoor`). Merged `Semantics(label: l10n.aqiSemanticLabel(aqi:, label:), excludeSemantics: true)` for the header and scale. The pollutant columns stay readable as `MergeSemantics` per column. At text scale 2.0, the pollutant row may wrap into 2 × 2 (use `Wrap` or a width check), with no overflow.
- **Tests:** for AQI 1–5: `'shows "$aqi · $label" on the AQI colour'` (the pill's `DecoratedBox` colour equals `AqiColors.light.backgroundFor(aqi)`), `'makes segment $aqi the tall one'`, `'reads "Air quality 3 of 5, moderate"'`, `'shows the four pollutants with µg/m³'`, `'does not overflow at text scale 2.0 on 320 wide'`, `'uses Hindi labels under hi'`.
- **Covers:** AC-1.8, spec §11 (AQI label)
- **Done when:** `flutter test test/features/weather/presentation/widgets` passes.
- [x] done

### T26. Build `DetailTile`, `SunriseSunsetTile` and `WeatherDetailsGrid`  · layer: presentation (widgets)
- **Files:** `lib/features/weather/presentation/widgets/{detail_tile,sunrise_sunset_tile,weather_details_grid}.dart`, tests.
- **Do:**
  - `DetailTile({required IconData icon, required String label, required String value, String? subValue, Widget? trailing, String? semanticLabel})`: `surface` (`colorScheme.surfaceContainerLowest`) with a `border`, `AppRadius.borderMd`, padding `AppSpacing.s4`, icon 20 `onSurfaceVariant` + caption label, then `static const TextStyle valueStyle = …` built from `AppTextStyles.tempLarge.copyWith(fontSize: 24, height: 30 / 24, fontWeight: FontWeight.w600, letterSpacing: 0)` (spec §5 says there's no TextTheme slot), then an optional caption `subValue`. `semanticLabel` null → `MergeSemantics`; otherwise `Semantics(label:, excludeSemantics: true)`.
  - Wind: the `DetailTile` value is `"12 km/h"` (`valueWithUnit`), with `subValue: l10n.compassShort(direction: dir.name)` and `trailing: Transform.rotate(angle: windDeg * π / 180, child: Icon(Icons.navigation_rounded))` (decorative), and the semantic label `windSemanticLabel(speed:, units: units.name, direction: compassLong)`. **Check the arrow convention:** `windDeg` is where the wind comes *from*. Rotate so the arrow points the way the wind blows (`windDeg + 180`) and confirm against the canvas. If unclear, keep `windDeg` and flag it in the build notes.
  - `SunriseSunsetTile({required DateTime sunrise, required DateTime sunset, required DateTime at, required Duration utcOffset})`: spans the full row. Sunrise and sunset times via `DateFormatter.time`, plus a small arc (`CustomPaint`, stroke `colorScheme.outlineVariant`, sun dot `context.colors.sun`). The dot is placed at `t = (at − sunrise) / (sunset − sunrise)` and hidden when `t` is outside 0..1 (night). The painter takes colours as fields (no theme lookups inside `paint`) and implements `shouldRepaint`. Semantics: `sunriseSunsetSemanticLabel`. Arc size is a named constant.
  - `WeatherDetailsGrid({required CurrentWeather current, required DateTime fetchedAt, required UnitFormatter units})`: `SectionHeader(l10n.details)`. Columns: `textScale ≥ oneColumnTextScale (1.6)` → 1, else `WindowSizeClass.expanded` → 3, else 2 (`LayoutBuilder` width; the text scale from `MediaQuery.textScalerOf(context).scale(1)`). Tiles: Humidity, Wind, Pressure, Visibility (**omitted when `visibility == null`**, Q16), Cloud cover. Then `SunriseSunsetTile` full width. Build rows by chunking into `Row`s of `Expanded` tiles with `AppSpacing.s3` gaps and `IntrinsicHeight`, so tiles in a row share a height. Don't use `GridView` with a fixed aspect ratio: it clips at large text.
- **Tests:** `'shows humidity, wind, pressure, visibility and cloud cover in metric'` ("64%" via `percentValue`, "12 km/h", "1012 hPa", "10 km"), `'shows imperial values'` ("7 mph", "29.88 inHg", "6.2 mi"), `'hides visibility when it is missing'`, `'uses 2 columns on a phone, 3 when expanded, and 1 at text scale 1.6'`, `'reads the wind as "Wind 12 kilometres per hour from north-west"'`, `'shows sunrise and sunset in city time'`, `'hides the sun dot at night'` (`at` after sunset → the painter's `showDot` is false), `'does not overflow at text scale 2.0 on 320 wide'`.
- **Covers:** AC-1.7, AC-1.9, D4, spec §11 (wind, sunrise/sunset labels), Q16
- **Done when:** `flutter test test/features/weather/presentation/widgets` passes.
- [x] done

### T27. Build `WeatherHeroCard`  · layer: presentation (widgets)
- **Files:** `lib/features/weather/presentation/widgets/weather_hero_card.dart`, test.
- **Do:** `WeatherHeroCard({required City city, required CurrentWeather current, required ({double high, double low}) highLow, required DateTime now, required DateTime fetchedAt, required bool isStale, required UnitFormatter units})`: `static const double iconSize = 96, pinSize = 18, iconBelowTextScale = 1.6;`.
  - Tint: `final tint = context.conditions.of(ConditionTintMapper.keyFor(code: current.condition.code, isDay: current.condition.isDay));`. Background via `AnimatedContainer(duration: AppDurations.resolve(context, AppDurations.slow), curve: AppDurations.slowCurve, decoration: BoxDecoration(color: tint.container, borderRadius: AppRadius.borderXl), padding: EdgeInsets.all(AppSpacing.s5))`. **All** text and icons use `tint.onContainer` / `onContainerMuted`, never `ink`.
  - Row 1: `Icons.location_on_rounded` (pin size) + city name (`headlineSmall`, `maxLines: 2`, `overflow: ellipsis`) and caption `heroCaption(country: city.country, date: DateFormatter.heroDate(now, current.timezoneOffset, l10n.localeName))`. The stale pill sits top-right when `isStale` (Q15): `colorScheme.surfaceContainerLowest` (surface) pill, `AppRadius.borderFull`, `colors.warning` text + clock icon, `DateFormatter.updated(...)`.
  - Row 2: the temperature `Text.rich` (`AppTextStyles.tempHero` value + `titleLarge` unit superscript via `WidgetSpan`/`Transform.translate`). Wrap it in `FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart)` so 2.0× on 320 wide never overflows (Risk 4). The 96 icon goes to the right, or below the temperature when the text scale is ≥ 1.6.
  - Row 3: `ConditionLabel.of(code, l10n)` (`titleMedium`), then `feelsLikeHighLow(feelsLike:, high:, low:)` (`bodyMedium`, muted on-container) using `degreesValue`.
  - Semantics: `Semantics(container: true, label: l10n.heroSemanticLabel(city:, temp:, condition:, feelsLike:, high:, low:), excludeSemantics: true)`. Temperatures here are the bare numbers ("28"), following the units. The stale pill's text stays readable **outside** the excluded subtree (put it in a `Stack` sibling) so the "Updated 25 min ago" pill is announced.
- **Tests:** `'uses the condition tint'` (rain → `ConditionColors.light.rain.container`), `'uses clearNight for clear at night'`, `'shows the city, caption, temperature with °C, condition and feels-like line'`, `'shows °F with imperial units'`, `'ellipsises a long city name after 2 lines'`, `'shows the stale pill only when stale'`, `'reads one merged label "Pune, 28 degrees, partly cloudy, feels like 30, high 31, low 21"'`, `'moves the icon below the temperature at text scale 1.6'` (the icon's top is below the temperature's bottom), `'does not overflow at text scale 2.0 on 390 × 844 and 320 × 568'`, `'animates the tint over the slow duration, or instantly with animations disabled'` (`AnimatedContainer.duration`), `'uses Hindi copy under hi'`.
- **Covers:** AC-1.3, AC-1.4, AC-1.9, AC-1.10, AC-5.1, spec §11 (hero label, contrast, reduce motion, text scale)
- **Done when:** `flutter test test/features/weather/presentation/widgets` passes.
- [x] done

### T28. Build `WeatherView`  · layer: presentation (widgets)
- **Files:** `lib/features/weather/presentation/widgets/weather_view.dart`, test.
- **Do:** `WeatherView({required WeatherBundle bundle, required Units units, required DateTime now, required ValueChanged<DailyForecast> onDayTap, Future<void> Function()? onRefresh})`. Build one `UnitFormatter(units:, locale: context.l10n.localeName)` in `build` and pass it down.
  - Sections in order (Q18): hero → hourly (only if `bundle.hourly.isNotEmpty`) → AQI (only if `airQuality != null`) → details → 5-day (only if `daily.isNotEmpty`) → `LastUpdatedLabel`. Gaps are `AppSpacing.s6`. Use private widget classes per pane, not helper methods.
  - `LayoutBuilder` → `AppBreakpoints.windowSizeOf(maxWidth)`:
    - compact / medium: `CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: [SliverPadding(padding: EdgeInsets.symmetric(horizontal: pagePadding, vertical: AppSpacing.s4), sliver: SliverToBoxAdapter(child: Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: medium ? AppBreakpoints.maxContentWidth : double.infinity), child: _Sections(...)))))])`.
    - expanded: the same scroll view, with the content a `Row(crossAxisAlignment: start, children: [Expanded(flex: 5, child: FocusTraversalGroup(child: _LeftPane)), SizedBox(width: AppBreakpoints.paneGutter), Expanded(flex: 7, child: FocusTraversalGroup(child: _RightPane))])` (left: hero + hourly; right: AQI + details + 5-day + footer; Q19).
  - `onRefresh != null` → wrap in `RefreshIndicator(onRefresh: onRefresh!, child: …)`. `AlwaysScrollableScrollPhysics` lets the pull work when the content is short (tablet).
  - Tap a row → `onDayTap(day)`.
- **Tests** (`pumpApp`; sizes via `tester.view`): `'stacks the sections in DESIGN order on a phone'` (vertical positions hero < hourly < AQI < details < daily < footer), `'keeps the content at most 640 wide and centred at 700'`, `'shows two panes at 1194: hero and hourly left, the rest right'` (x positions), `'stays single-column at 839'`, `'hides the hourly strip, the 5-day list and the AQI card when their data is empty'`, `'shows metric and imperial values without any other change'`, `'shows Hindi labels under hi'`, `'shows the stale pill and warning footer when stale'`, `'has no RefreshIndicator without onRefresh'`, `'calls onRefresh on pull'` (`tester.fling` down), `'calls onDayTap with the tapped day'`, `'does not overflow at text scale 2.0'` for 390 × 844 and 320 × 568 (scroll to the end; `takeException` is null), `'uses the dark tokens in the dark theme'` (smoke: pumps with `AppTheme.dark()` without exceptions), `'renders with animations disabled'`.
- **Covers:** AC-1.2, AC-1.9, AC-1.10, AC-6.1 (pull), AC-9.2, AC-9.3, spec §5 `WeatherView`, §11 (traversal, text scale), Q16, Q18, Q19
- **Done when:** `flutter test test/features/weather/presentation/widgets` passes.
- [x] done

### T29. Build `HomePage` and wire it to the Bloc, router and sheet  · layer: presentation (page)
- **Files:** `lib/features/weather/presentation/pages/home_page.dart` (replace the placeholder), `test/features/weather/presentation/pages/home_page_test.dart`, `test/app/app_test.dart`.
- **Do:**
  - `HomePage` (`@RoutePage()`): `BlocProvider(create: (_) => getIt<WeatherBloc>()..add(const WeatherEvent.requested()), child: const _HomeView())`. This is the only `getIt` call.
  - `_HomeView` is a `StatefulWidget` (for `mounted` after awaits). Build `MultiBlocListener([_refreshFailureListener, _blockedListener], child: Scaffold(appBar: AppBar(actions: [AppIconButton(icon: Icons.search_rounded, tooltip: l10n.searchHint, onPressed: () => context.router.push(SearchRoute()))]), body: BlocBuilder<WeatherBloc, WeatherState>(builder: …)))`. The app bar colours come from `appBarTheme`, so set no colours here.
  - Body: an exhaustive switch on state (spec §5 table):
    - `WeatherInitial() || WeatherLoading()` → `AppLoader(child: WeatherView(bundle: WeatherBundle.placeholder(), units: units, now: placeholder.fetchedAt, onDayTap: (_) {}))`, with no `onRefresh`.
    - `WeatherLoaded(:final bundle, :final now)` → `WeatherView(bundle:, units:, now:, onRefresh: _onRefresh, onDayTap: _openDay)`.
    - `WeatherNoLocation(:final isRequesting)` → `EmptyStateView(icon: Icons.location_off_rounded, title: l10n.homeNoLocationTitle, body: l10n.homeNoLocationBody, primaryAction: (label: l10n.enableLocation, onPressed: () => bloc.add(const WeatherEvent.locationAccessRequested())), secondaryAction: (label: l10n.searchCity, onPressed: _pickHomeCity), isPrimaryLoading: isRequesting)`.
    - `WeatherError(:final failure)` → `AppErrorView(failure:, onAction: _onErrorAction)`.
  - `units` = `context.select((AppSettingsCubit c) => c.state.units)`. A units or locale change rebuilds and sends no event (D2, D3).
  - `_onErrorAction(ErrorAction a)`: exhaustive switch. `retry` → `requested()`; `search` → `context.router.push(SearchRoute())`; `requestLocationPermission` → `locationAccessRequested()`; `enableLocationService` → `locationSettingsRequested()`; `openAppSettings` → `appSettingsRequested()`.
  - `_refreshFailureListener`: `listenWhen: (p, c) => switch ((p, c)) { (_, WeatherLoaded(refreshFailure: final f?)) when p != c => true, _ => false }` (or an equivalent exhaustive form). The listener shows `showAppSnackBar` with `l10n.noConnectionShowingSaved` for `NetworkFailure`, else `FailureCopy.of(f, l10n).title` (an exhaustive switch over `Failure`, Q13). The Bloc emits `isRefreshing: true, refreshFailure: null` before every refresh, so this fires once per failed refresh.
  - `_blockedListener`: `listenWhen` = current is `WeatherNoLocation(blockedBy: final f?)` and `p != c` → `_showSheet(f)`: grab the bloc **before** the await; `final action = await showLocationAccessSheet(context, failure: f); if (!mounted) return;`, then an exhaustive switch on `ErrorAction?`: `openAppSettings` → `appSettingsRequested`; `enableLocationService` → `locationSettingsRequested`; `search` → `await _pickHomeCity()`; `retry || requestLocationPermission || null` → nothing (comment: the sheet never offers those).
  - `_pickHomeCity()`: `final bloc = context.read<WeatherBloc>(); final city = await context.router.push<City>(SearchRoute(purpose: SearchPurpose.pickHomeCity)); if (city != null && mounted) bloc.add(WeatherEvent.homeCityPicked(city));`
  - `_openDay(DailyForecast day)` → `context.router.push(DayDetailRoute(day: day, city: bundle.city, utcOffset: bundle.current.timezoneOffset))`. Take the bundle from the current `WeatherLoaded` state, or pass it through the closure.
  - `_onRefresh()`: `final bloc = context.read<WeatherBloc>()..add(const WeatherEvent.refreshed()); await bloc.stream.firstWhere((s) => switch (s) { WeatherLoaded(:final isRefreshing) => !isRefreshing, WeatherInitial() || WeatherLoading() || WeatherNoLocation() || WeatherError() => true });`
  - No string literals, no raw sizes, no `Navigator.push`.
- **Tests** (`home_page_test.dart`): `_MockWeatherBloc extends MockBloc<WeatherEvent, WeatherState> implements WeatherBloc`, `_MockStackRouter`; `getIt.registerFactory<WeatherBloc>(() => bloc)` and `tearDown(getIt.reset)`. Pump `BlocProvider<AppSettingsCubit>(create: (_) => AppSettingsCubit(AppSettings.defaults), child: StackRouterScope(controller: router, stateHash: 0, child: const HomePage()))` via `pumpApp`. Stub `router.push(any())` and `router.push<City>(any())` with `thenAnswer`, and use `registerFallbackValue` for `SearchRoute()`, `DayDetailRoute(...)`, `WeatherEvent.requested()`, and `pune`. **Use `pump()`, not `pumpAndSettle()`, for the loading states** (shimmer never settles), or pass `disableAnimations: true`.
  - `'adds requested when it opens'`
  - `'shows the skeleton over placeholder data while loading'` (`AppLoader` enabled; the semantics label "Loading"; no `CircularProgressIndicator` at the centre) for `initial` and `loading`
  - `'shows the weather when loaded'`, `'shows the stale pill and warning footer for stale data'`
  - `'shows "Where should we look?" with both actions when there is no location source'`, `'shows the primary loading while requesting'`, `'adds locationAccessRequested from Enable location'`
  - `'pushes Search in pick mode from Search a city and loads the returned city'` (`homeCityPicked(pune)` added), `'does nothing when Search returns no city'`
  - `'opens the sheet when location is blocked'` (permanently denied and services off copy), and for each sheet action: `'opens app settings from the sheet'`, `'opens location settings from the sheet'`, `'picks a home city from the sheet'`, `'does nothing when the sheet is dismissed'`; `'opens the sheet again on a second block'`
  - `'shows AppErrorView for each failure'` (Network "You're offline", Unauthorized with the dev hint in dev, RateLimit, Server, NotFound "City not found"); `'adds requested on Retry'`; `'pushes browse Search on Search again'`
  - `'shows the no-connection snackbar once per failed refresh'` (states: loaded → refreshing → `refreshFailure: NetworkFailure` → finds the text once; a second failed refresh shows it again), `'shows the failure title for other refresh failures'` (RateLimit → "Too many requests")
  - `'adds refreshed on pull and completes when the refresh settles'` (`whenListen` emits refreshing → loaded; the `RefreshIndicator` disappears)
  - `'pushes SearchRoute from the search button'` (the tooltip is "Search for a city"; the button is 48 × 48)
  - `'pushes DayDetailRoute with the tapped day, city and offset'` (capture the route; `args!.day == bundle.daily[1]`)
  - `'rebuilds for a units change without adding an event'` (emit imperial on the `AppSettingsCubit` → "°F" appears; `verify(() => bloc.add(any())).called(1)` counts only the initial `requested`)
  - `'rebuilds for a locale change without adding an event'`
- **`app_test.dart`:** in `setUp`, register `getIt.registerFactory<WeatherBloc>(() => weatherBloc)` with a `_MockWeatherBloc` whose `whenListen` initial state is **`const WeatherState.noLocation()`** (static, so `pumpAndSettle` settles; Risk 1), and stub `add`. The existing tests and T22's tab tests must pass. Add `'shows Home inside the shell after onboarding'` if T22's test doesn't already cover it.
- **Covers:** AC-3.1–3.4, AC-4.4, AC-6.1–6.4, AC-7.1–7.3, AC-8.1–8.3, AC-1.9, AC-1.10, AC-9.1, spec §5 Home table, §11 (tap targets, tooltip)
- **Done when:** `flutter test test/features/weather test/app` passes, and `grep -rn "Navigator.push\|Color(0x\|EdgeInsets.all([0-9]\|Duration(milli" lib/features/weather lib/app/view` finds nothing.
- [x] done

### T30. Add the weather goldens  · layer: golden
- **Files:** `test/goldens/features/weather/widgets/{weather_hero_card,hourly_tile,daily_forecast_row,detail_tile,air_quality_card}_golden_test.dart`, and the generated `goldens/ci/*.png` and `goldens/macos/*.png`.
- **Do:** the same structure as `empty_state_view_golden_test.dart` (synchronous `main`, `unawaited(goldenTest(…))`, loop over `('light', AppTheme.light())`, `('dark', AppTheme.dark())`, scenarios in `GoldenFrame`). Data comes from `test/helpers/weather_fixtures.dart`, with fixed dates. File names are unique across the suite:
  - `weather_hero_card_{phone,tablet}_{light,dark}`: scenarios clear-day, clear-night, rain, thunder and atmosphere at text scale 1.0 and 2.0 (10 per file). Wrap the hero in `Scaffold(body: Padding(padding: EdgeInsets.all(AppSpacing.s4), child: …))`.
  - `hourly_tile_{light,dark}`: Now, day with rain, night without rain.
  - `daily_forecast_row_{light,dark}`: Today and a weekday, with and without rain, at 1.0 and 2.0.
  - `detail_tile_{light,dark}`: humidity, wind (with arrow), and sunrise/sunset.
  - `air_quality_card_{light,dark}`: AQI 1, 3 and 5.
  - **SVG check first (Risk 3):** generate one hero golden and open the `macos/` PNG. If the icons are blank, give these goldens a `pumpBeforeTest` that runs `await tester.runAsync(() => Future<void>.delayed(Duration.zero))` and then `pumpAndSettle` (or precaches each `SvgAssetLoader` with `svg.cache.putIfAbsent`), in a shared helper `test/helpers/golden_svg.dart`.
  - Run `flutter test --update-goldens test/goldens/features/weather` **only** for these new files.
- **Tests:** the golden tests themselves. The existing `AppErrorView`, `EmptyStateView`, `OfflineBanner` and `OptionSheet` goldens must pass unchanged.
- **Covers:** spec §14 goldens, DESIGN.md §9, AC-9.3
- **Done when:** `flutter test test/goldens` passes without `--update-goldens`, `git diff --stat test/goldens/core` is empty, and every new PNG has been viewed once (icons visible, no overflow stripes).
- [x] done

### T31. Update the DI tests  · layer: cross-cutting
- **Files:** `test/core/di/injection_test.dart`.
- **Do:** add a group `'F3 weather dependencies'` using the file's existing `configureDependencies` + fake path provider setup:
  - `'resolve the weather and location use cases'`: each `isA<…>()` for `AggregateDailyForecast`, `GetCachedWeather`, `FetchWeather`, `ResolveWeatherLocation`, `GetCurrentPosition`, `GetCityFromCoordinates` and `GetHomeCity`.
  - `'bind the repositories and data sources as singletons'`: `WeatherRepository` → `WeatherRepositoryImpl`, `GeocodingRepository` → `GeocodingRepositoryImpl`, plus `WeatherRemoteDataSource`, `WeatherLocalDataSource`, `GeocodingRemoteDataSource`, `WeatherApi` and `GeocodingApi`, each resolving to the same instance twice.
  - `'use the system clock'`: `getIt<Clock>()` `isA<SystemClock>()`.
  - `'build a new WeatherBloc each time, starting initial'` (two resolves are not `same`; close both).
  - `'read the saved home city through GetHomeCity'` (save one with `SetHomeCity`, then read it back).
- **Covers:** spec §14 (`injection_test`), CLAUDE.md DI
- **Done when:** `flutter test test/core/di` passes.
- [x] done

### T32. Update the docs  · layer: docs
Ask before editing `CLAUDE.md` (Open point 1).
- **Files:** `.claude/docs/project-overview.md`, `.claude/docs/DESIGN.md`, `CLAUDE.md`.
- **Do:**
  - **Overview §4 F3:** the GPS → home city → empty-state order; cache first then network; the offline banner is deferred to Phase 8 (Q2).
  - **§7 D5:** "…in a pure domain use case, `AggregateDailyForecast` (the forecast aggregator)".
  - **§8:** `WeatherCondition` + `isDay`; `DailyForecast` + `isToday` and the `pop` getter; `AirQuality` field names; new `WeatherSnapshot` (as fetched) and `LocationSource`; `WeatherBundle.assemble`/`restampedAt`.
  - **§9:** weather + `ResolveWeatherLocation`; location: drop `CheckLocationPermission` (Q8, or mark it "when needed").
  - **§10:** `WeatherBloc` events: + `locationAccessRequested`, `homeCityPicked`, `appSettingsRequested`, `locationSettingsRequested` (Home only); `requested` is restartable.
  - **§11:** `GeocodingApi.reverse` (`limit=1`); the cache rows hold `WeatherCityDto` + `WeatherPayloadDto` JSON; AQI is optional; a bad payload is `ServerFailure`, and a bad cached row is treated as a miss.
  - **§13:** `core/utils/` gains `clock`, `system_clock`, `units`, `condition_label`, `condition_tint_mapper`, `compass_direction`; `core/widgets/` gains `location_access_sheet`; `app/view/` gains `adaptive_scaffold`.
  - **DESIGN.md:** §8.2 lists the new keys (or points to `app_en.arb`); §5.2 `WeatherView` inputs (`units`, `now`, layout derived); hero stale pill = surface pill with `warning` text (Q15); the hourly "Now" tile comes from current weather (Q10); §5.1 `EmptyStateView.isPrimaryLoading`; the location sheet lives in core; the hero date format (Open point 3). Add a §11 changelog `v1.6 (YYYY-MM-DD)` entry in the existing format.
  - **CLAUDE.md (after asking):** "Pure logic like `ForecastAggregator` (D5)" → "Pure logic like `AggregateDailyForecast` (D5's forecast aggregator)". The "Blocs depend on use cases only" line gains "(and `Clock`)" if the user approves Q12's exception.
  - Change nothing else.
- **Tests:** none.
- **Covers:** spec §15 DoD (docs), Q2, Q4–Q8, Q10, Q12, Q15
- **Done when:** the docs match the code.
- [x] done

### T33. Run the quality gates and write the build notes  · layer: final
Run the gates below, then add a "Build notes" section to this plan (the F2 format): fallbacks used (freezed private constructor, Retrofit `factory new`, Hindi plural, golden SVG helper), deviations, the outcome of each Open point, `.gitkeep`s removed, the Hindi strings for native review (every §10 row marked "needs native review"), and the gate results. Tick the spec §15 checklist in the notes, not in the spec.
- [x] done

## Quality gates (final task)
Run in CI order. Every one must pass.
1. `dart run build_runner build --delete-conflicting-outputs`, then `flutter gen-l10n`, then `git status --porcelain lib test`: nothing unexpected. All `*.freezed.dart`, `*.g.dart` (DTOs, Retrofit, `home_city_dto.g.dart`), `injection.config.dart`, `app_router.gr.dart` and `lib/core/l10n/gen/*` are committed and stable.
2. `dart format --set-exit-if-changed lib test integration_test`
3. `flutter analyze`: 0 issues, and any new `// ignore:` has a reason.
4. `~/.pub-cache/bin/very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`. Targets: domain 100 % (`lib/features/{weather,location,settings}/domain`), data ≥ 90 % (`lib/features/{weather,location,settings}/data`), `WeatherBloc` ≥ 90 %, overall ≥ 80 %. The project has been at 100 %, so investigate every uncovered line.
5. Goldens: the new F3 goldens from T30 are intended new visuals (`--update-goldens` was used for those files only). Existing goldens are unchanged: `git diff --stat test/goldens/core` is empty.
6. Greps, each finding nothing: `grep -rn "Navigator.push" lib`; `grep -rln "package:flutter\|package:dio\|package:drift" lib/features/*/domain`; `grep -rn "kDebugMode" lib`; `grep -rn "'lang'" lib/features`; `grep -rn "features/.*/data/\|features/.*/presentation/" lib/core lib/features/weather/domain`; `grep -rn "Color(0x\|EdgeInsets.all([0-9]\|BorderRadius.circular\|fontSize:" lib/features/weather/presentation lib/app/view` (the `DetailTile.valueStyle` named constant is the one allowed `fontSize`, via `copyWith`).
7. Build: `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json`.
8. Integration test: **none in F3** (Phase 9).
9. Manual (dev flavor, emulator/simulator and one device): GPS on → Home shows the device city, and a relaunch shows the cache instantly and then refreshes. Location off with a home city → home-city weather. Location off with no home city → "Where should we look?" → Enable location (allow / deny / deny forever → sheet → Open settings), then Search a city → placeholder Search → back. Airplane mode with a cache → content + stale after 10 min + the snackbar on pull. Airplane mode with no cache (clear app data, skip GPS) → "You're offline" → Retry. Units/language change → instant, no request in the Talker log. Dark mode, maximum text size, a 700-wide and a 1194-wide emulator (rail, two panes). A 5-day row → the Day detail placeholder.

## Spec coverage check
| Acceptance criterion | Task(s) |
|---|---|
| AC-1.1 GPS → device coords, reverse-geocoded name | T7, T10, T16, T20 |
| AC-1.2 Section order and footer | T28 |
| AC-1.3 Hero content and on-container text | T4 (H/L), T18, T19, T27 |
| AC-1.4 Hero tint via `ConditionTintMapper` | T18, T27 |
| AC-1.5 Hourly: Now + 7 slots, city time, night icons, rain ≥ 10 % | T4, T19, T24 |
| AC-1.6 5-day list from D5, Today, range bar | T5, T19, T23 |
| AC-1.7 Details grid, compass, sun arc, columns by width and text scale | T18, T19, T26 |
| AC-1.8 AQI card, pill, scale, pollutants, hidden when null | T12, T15, T25, T28 |
| AC-1.9 Units follow settings, no request | T2, T19, T23–T29 (imperial tests), T20 (no settings dependency) |
| AC-1.10 Language change rebuilds, no request | T17, T18, T19, T29 |
| AC-2.1 Fallback to the home city | T9, T10, T20 |
| AC-2.2 GPS wins over the home city | T10, T20 |
| AC-3.1 "Where should we look?" empty state | T10, T17, T20, T29 |
| AC-3.2 Enable location → request, loading, granted loads, denied returns | T20, T21, T29 |
| AC-3.3 Blocked → shared sheet and its actions | T20, T21, T29 |
| AC-3.4 Search a city → save and load; null → nothing | T20, T29 |
| AC-4.1 Cache shown before network; fetch follows | T6, T15, T20 |
| AC-4.2 D7 key, `-0.00` → `0.00` | T12, T15 |
| AC-4.3 Fetch replaces the row | T14, T15 |
| AC-4.4 Skeleton over placeholder data | T4, T29 |
| AC-4.5 Metric, no `lang` | T13, T16 |
| AC-5.1 Stale pill and warning footer at > 10 min | T4, T19, T23, T27, T28 |
| AC-5.2 Not stale at exactly 10 min; fresh footer | T4, T19, T23 |
| AC-6.1 Pull to refresh, droppable | T20, T28, T29 |
| AC-6.2 Success → fresh; indicator completes | T20, T29 |
| AC-6.3 Network failure keeps content + snackbar | T20, T29 |
| AC-6.4 Other failure keeps content + title snackbar | T20, T29 |
| AC-7.1 Errors without cache, §8.3 copy, dev hint | T20, T29 |
| AC-7.2 Retry reruns `requested` | T20 (restartable), T29 |
| AC-7.3 NotFound → "Search again" → browse Search | T16, T20, T29 |
| AC-8.1 App bar search action, tooltip, 48 dp | T29 |
| AC-8.2 5-day row → `DayDetailRoute(day:, city:, utcOffset:)` | T22, T23, T29 |
| AC-8.3 `context.router` only | T29, gates (grep) |
| AC-9.1 Shell: bar / rail / extended rail, Home initial | T22 |
| AC-9.2 Compact / medium / expanded layouts | T28 |
| AC-9.3 Tokens only, light and dark | T23–T28, T30, gates (grep) |

## Notes for the coder
- **Constructor syntax:** use the codebase's Dart syntax: `new(this._x);`, `const new(...)`, `factory of(...)`, freezed `const factory({...}) = _X;` and `const factory loaded({...}) = WeatherLoaded;`. Copy from `city.dart`, `failures.dart`, `failure_copy.dart` and `get_onboarding_status_use_case.dart`. Required named parameters come first, then the optional ones (the `always_put_required_named_parameters_first` lint).
- **`Result` typing:** always write the type argument (`Result<WeatherBundle?>.success(null)`, `Result<void>.err(f)`). A bare `Result.err` infers `Result<Never>` and breaks equality in `bloc_test`.
- **No `is` chains, no wildcard on sealed types.** `Result`, `Failure`, `LocationSource`, `WeatherState`, `WeatherEvent`, `ErrorAction?`, `Units` and `WindowSizeClass` are all read with exhaustive switches. Freezed `map`/`when` are off (`build.yaml`). The only `_ =>` allowed is on `int` codes (`ConditionGroup.fromCode`, `ConditionLabel`, `ConditionTintMapper`, AQI label).
- **D4 time zones:** every displayed time goes through `DateFormatter`, with `utc.add(offset)` on a UTC `DateTime`. Never call `toLocal()` or use `DateTime.now()` in widgets: "now" comes from `WeatherState.loaded.now` (the `Clock`). `AggregateDailyForecast` does the same shift for grouping. Test with +05:30, −08:00, +05:45 and −03:30.
- **D1:** always fetch after showing the cache (Q24). `GetCachedWeather` runs before `FetchWeather` in the same handler. A cache read failure is a miss, never an error screen.
- **D2 / D3:** the Bloc and repositories know nothing about units or locale. `ApiKeyInterceptor` already sends `units=metric` and strips `lang`, so don't add either in `WeatherApi`. The cache is locale-free.
- **D7:** round only for `weatherCacheKey`. Requests and the stored `City` keep the exact coordinates. For GPS, the stored city carries the **device** coordinates, so the next launch's lookup hits the same key.
- **Errors in data:** data sources throw only `AppException`s. Thanks to `checked: true` (T8), JSON problems are `Exception`s, so never catch `Error`/`TypeError`. If one still escapes, fix the source instead of catching it.
- **`ParallelWaitError`:** use the record `.wait` in `fetch` so neither failing future is left unhandled, and so the current call's failure wins. Don't use `Future.wait` (its winning error depends on timing).
- **Air quality is optional:** its failure is logged and gives `null`. Never fail the whole fetch on it.
- **Tests and getIt:** `very_good test` runs every file in one isolate. Every test that registers in `getIt` (`home_page_test`, `app_test`, `injection_test`) needs `tearDown(getIt.reset)`.
- **Skeleton shimmer never settles:** use `pump()` / `pump(duration)` for the `initial`/`loading` states, or `disableAnimations: true`. In `app_test`, the mock `WeatherBloc` starts in `noLocation`.
- **Mocking:** `MockBloc` stubs `close`. Stub `push<City>` with that exact type argument. Use `registerFallbackValue` for `SearchRoute()`, `DayDetailRoute(...)`, `WeatherEvent.requested()`, `Coordinates`, `City`, and `const WeatherState.initial()` where `any()` is used.
- **Navigation from a tab:** `context.router` inside `HomePage` resolves to the root `StackRouter` (tabs have no nested stack), so `push(SearchRoute())` and `push(DayDetailRoute(...))` work. Tab switches go through `AutoTabsRouter.of(context).setActiveIndex`. The location sheet pops with `Navigator.of(context).pop` inside the sheet (a modal route, as in F2); that is not page navigation.
- **NavigationRail:** `extended: true` needs `labelType: NavigationRailLabelType.none`, because the theme's `all` asserts.
- **Intl in unit tests:** call `initializeDateFormatting()` in `setUpAll` for `DateFormatter` tests. In the app and in widget tests, the Material localization delegate loads the symbols.
- **Tint rule:** condition tint only in `WeatherHeroCard` in F3. No tinted scaffold, app bar, nav or cards.
- **Layout:** branch on width only (`LayoutBuilder` + `AppBreakpoints`), never `Platform`. No `GridView` with a fixed aspect ratio (it clips at 2.0×). Use `IntrinsicHeight` rows instead.
- **Not in F3:** `ConnectivityCubit` and the shell `OfflineBanner` (Phase 8). City weather page, `FavoriteStarButton`, the city target in `WeatherBloc` (F4). Day detail content (F5). Search UI and `GeocodingApi.direct` (F6). Favourites and the Drift v2 migration (F7). The Settings tab, pickers and Clear cache (F8). Lottie and launcher icons (Phase 8). The integration test and CI (Phase 9). `CheckLocationPermission` (Q8). `local_names` (Q20). Cache eviction (Q17). A refresh on app resume (Q27). `getLastKnownPosition` for instant GPS start (Q26). Don't touch native flavor config, Drift tables or `schemaVersion`.
- **Git:** small Conventional Commits per task, for example `feat(core): add Clock`, `refactor(core): move Units to core`, `feat(weather): add weather entities`, `feat(weather): add AggregateDailyForecast`, `feat(location): add reverse geocoding`, `feat(weather): add the weather data layer`, `feat(l10n): add the Home strings`, `feat(weather): add WeatherBloc`, `feat(app): add the adaptive shell and tab routes`, `feat(weather): build the Home page`, `test(goldens): add weather widget goldens`, `docs: record F3 decisions`. Run the gates before each commit. Don't commit or push unless the user asks.

## Build notes (2026-12-03)
- **Fallbacks used:** the freezed private constructor is `const new _();` placed after the factory (`const DailyForecast._();` tripped lints). `WeatherApi` uses `factory(Dio dio) = _WeatherApi;` (the plan's `factory new(Dio dio)` is not valid Dart). `json_serializable` runs with `checked: true` (in `build.yaml`), so a wrong-typed field throws `CheckedFromJsonException`, which `guardRequest` maps to `ServerException`. The Hindi plural used a `plural`/`select` ICU form, covered in `l10n_test.dart`. Golden SVGs rendered on the first try, so no `golden_svg.dart` helper was needed.
- **Deviations:**
  - `WeatherRepositoryImpl` has one `// ignore: avoid_catching_errors` (with a reason) for `ParallelWaitError` from the parallel fetch.
  - `SunriseSunsetTile` shows its times in a full-width `Wrap`, so they stack at large text. A golden caught the first version collapsing them into the middle; there is a regression test.
  - `CLAUDE.md` was edited with the user's approval: the aggregator name, and the `Clock` exception to "Blocs depend on use cases only".
  - `.gitkeep`s removed in `favorites/presentation`, `weather/{data,domain,presentation}`.
- **Open points:** hero date is `DateFormat.MMMEd`; the shell was built inside F3; Q2–Q29 defaults accepted.
- **Unverified:** the wind arrow points `windDeg + 180` (where the wind blows); the canvas convention was not checked. The Home artboards were not compared with the screens pixel for pixel.
- **Hindi for native review:** every F3 key in `app_hi.arb` is a draft.
- **Gate results:** build_runner clean; format 0 changed; `flutter analyze` 0 issues; `very_good test` 1,021+ tests pass, line coverage 2384/2384 (domain, data and `WeatherBloc` all 100%); the new goldens are intended new visuals and `test/goldens/core` is unchanged; the six greps find nothing besides comments and generated DI imports; `flutter build apk --flavor dev` succeeds.

- **Not done:** the manual device check (GPS path, home-city path, airplane mode with and without cache) from spec §15 is left for the user.

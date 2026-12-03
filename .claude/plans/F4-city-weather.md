# Plan F4-city-weather: City weather (pushed)

> Spec: .claude/specs/F4-city-weather.md · Written: 2026-12-03 · Status: done

## Summary
F4 reuses the F3 weather slice for a pushed city. The work is: a minimal favourites slice against the **v1** `favorites` table (domain contract, `AddFavoriteOutcome`, four use cases, a Drift data source, the repository), a `WeatherTarget` `@factoryParam` that gives `WeatherBloc` a city pipeline, `FavoriteToggleCubit` and `FavoriteStarButton` under `weather/presentation`, an additive `onHeroVisibilityChanged` on `WeatherView`, a shared `WeatherStateView` pulled out of `HomePage`, and `CityWeatherPage` at `/city/:lat/:lon`. The build goes bottom-up: favourites domain → favourites data → ARB → Bloc → cubit → widgets → shared view → page → DI → docs → gates. It reuses `Result`/`guardResult`, `GetCachedWeather`, `FetchWeather`, `WeatherBundle.restampedAt`, `WeatherView` and its widgets, `AppIconButton`, `AppLoader`, `AppErrorView`, `FailureCopy`, `showAppSnackBar`, `AppDurations.resolve`, `pumpApp`, `FakeClock` and `weather_fixtures.dart`. Nothing in the running app pushes the route yet (Q7), so everything is checked through tests.

**Main risks.** (1) After the `@factoryParam` change, `getIt<WeatherBloc>()` with no param throws in the real container, so `injection_test.dart` must pass `param1` in the same task (T6). Mock registrations with `registerFactory` ignore params, so `app_test` keeps working. (2) The hero-visibility check must ignore the hourly strip's horizontal scroll notifications (`depth == 0` / vertical axis only), or the title flickers (T9). (3) Drift `watch()` streams emit asynchronously, and back-to-back writes can coalesce, so data tests must `await pumpEventQueue()` after each write (T3). (4) A closed Drift database throws `StateError` (an `Error`, which the data source doesn't map). Use `DROP TABLE favorites` for the `CacheException` test, as `weather_local_data_source_test.dart` does (T3). (5) Converting `WeatherView` to a `StatefulWidget` and extracting `WeatherStateView` must leave every existing Home and `WeatherView` test green without edits beyond the `WeatherTarget` param (T9, T10). (6) The skeleton shimmer never settles: use `pump()`, not `pumpAndSettle()`, in loading states.

## Open points to confirm before or during the build (flagged, not silently decided)
1. **Spec defaults Q1–Q18 are assumed accepted** (all non-blocking, none answered in the spec). This includes the public contract changes the spec flags: `WeatherBloc`'s constructor gains `@factoryParam WeatherTarget` (Q2), `HomePage` is refactored onto a shared view (Q3), `WeatherView` gains `onHeroVisibilityChanged` (Q4), `WatchFavoritesCount` is new versus overview §9 (Q5), and the cubit and star live in `weather/presentation` (Q6).
2. **`AppIconButton` has no colour input (not in the spec).** It hard-sets `foregroundColor: scheme.onSurface`, but the star needs `sun` / `inkFaint`. **Plan default:** add one optional `final Color? color;` (null keeps `onSurface`, so every existing call site and test is unchanged) and pass `foregroundColor: color ?? scheme.onSurface`. This is an additive change to a core widget, recorded in DESIGN.md §5.1 (T8, T14).
3. **"Scale bounce" with `AnimatedScale`.** An `AnimatedScale` with a fixed target doesn't bounce. **Plan default:** `FavoriteStarButton` is a `StatefulWidget` (still a `const` constructor). In `didUpdateWidget`, when `isFavorite` changes and `AppDurations.resolve(context, AppDurations.fast) != Duration.zero`, it sets `_scale = bounceScale` (`static const double bounceScale = 1.2`; DESIGN.md gives no amount). `AnimatedScale(onEnd:)` then returns it to 1. Under reduce motion `_scale` stays 1 (T8).
4. **Star semantics node.** A bare `Semantics(toggled:)` around `IconButton` can end up on a separate node. **Plan default:** `MergeSemantics(child: Semantics(toggled: isFavorite, child: AppIconButton(…)))`, so one node carries button + label + toggled. The test asserts this (T8).
5. **Stream errors (Q14).** **Plan default:** the repository's `handleError` logs and swallows only `Exception`s (`test: (e) => e is Exception`, with a comment). An `Error` is a bug and still reaches the global handler, the same rule as `guardResult` (T4).
6. **City refresh skips the cache read.** On `refreshed`, content is already on screen and the city target needs no cached name. **Plan default:** for the city target, `GetCachedWeather` runs only when `showCache` is true. There is a `verifyNever` test (T6).
7. **Back button.** `AppBar`'s implied leading calls `Navigator.maybePop`, and it doesn't appear under a mocked `StackRouter` in tests. **Plan default:** `leading: BackButton(onPressed: () => unawaited(context.router.maybePop()))` (AC-4.1, AC-7.2) (T11).
8. **Path-param assert (Q1).** A `const` constructor can't read `city.lat` in an initializer assert. **Plan default:** `assert(lat == city.lat && lon == city.lon, …)` as the first line of `build` (T11).
9. **Shared view name (Q3).** The spec's example is `WeatherStateBody`. **Plan default:** `WeatherStateView` in `weather/presentation/widgets/weather_state_view.dart`, so it fits CLAUDE.md's `_view` suffix list. It reads `WeatherBloc` and `AppSettingsCubit` from context, owns the refresh-failure listener, `_onRefresh` and the Day detail push, and takes `onErrorAction`, an optional `noLocationBuilder` (null renders the skeleton, which City uses) and an optional `onHeroVisibilityChanged` (T10).
10. **F7 `sortOrder` backfill.** The spec says to record it in F7's spec, which doesn't exist yet. **Plan default:** add the note to overview §11 (Drift table) so `/feature-spec 7` picks it up (T14).
11. **Artboards (Q13).** `.claude/docs/design/screens/` doesn't exist. If the canvas is reachable, compare `CityWeather`, `CityWeatherScrolled` and `CityFavLimit` before T12 and flag differences. Otherwise DESIGN.md §5.2 wins (no `primary-container` well behind the star).
12. **Hindi (Q18).** The three new `app_hi.arb` strings are drafts for native review before merge.

## File map
| Path | Create / Edit | Purpose |
|---|---|---|
| `lib/features/favorites/domain/repositories/favorites_repository.dart` | Create | `FavoritesRepository` contract (spec §6) |
| `lib/features/favorites/domain/entities/add_favorite_outcome.dart` | Create | `enum AddFavoriteOutcome { added, limitReached }` (Q11) |
| `lib/features/favorites/domain/usecases/{watch_is_favorite,watch_favorites_count,add_favorite,remove_favorite}_use_case.dart` | Create | The four use cases; `AddFavorite.maxFavorites = 10` (D6) |
| `lib/features/favorites/domain/.gitkeep`, `lib/features/favorites/data/.gitkeep` | Delete | Folders now hold files |
| `lib/features/favorites/data/datasources/favorites_local_data_source.dart` | Create | Drift reads, writes and watches on `favorites` |
| `lib/features/favorites/data/repositories/favorites_repository_impl.dart` | Create | `@LazySingleton(as: FavoritesRepository)` |
| `lib/core/l10n/arb/app_en.arb`, `app_hi.arb`, `lib/core/l10n/gen/*` | Edit / Regenerated | `addToFavorites`, `removeFromFavorites`, `favoritesLimitReached` |
| `lib/features/weather/presentation/bloc/weather_target.dart` (+ `.freezed.dart`) | Create | `WeatherTarget.currentLocation()` / `.city(City)` |
| `lib/features/weather/presentation/bloc/weather_bloc.dart` | Edit | `@factoryParam WeatherTarget`, city pipeline, Home-only events ignored for a city |
| `lib/features/weather/presentation/cubit/{favorite_toggle_cubit,favorite_toggle_state}.dart` (+ `.freezed.dart`) | Create | Star state, `FavoriteToggleNotice` |
| `lib/core/widgets/app_icon_button.dart` | Edit | + optional `color` (Open point 2) |
| `lib/features/weather/presentation/widgets/favorite_star_button.dart` | Create | DESIGN.md §5.2 star |
| `lib/features/weather/presentation/widgets/weather_view.dart` | Edit | `StatefulWidget`, + `onHeroVisibilityChanged` (Q4) |
| `lib/features/weather/presentation/widgets/weather_state_view.dart` | Create | Shared Home/City body (Q3, Open point 9) |
| `lib/features/weather/presentation/pages/home_page.dart` | Edit | `WeatherTarget.currentLocation()`; uses `WeatherStateView` |
| `lib/features/weather/presentation/pages/city_weather_page.dart` | Create | `CityWeatherPage` |
| `lib/app/router/app_router.dart` (+ `app_router.gr.dart`) | Edit / Regenerated | `/city/:lat/:lon` |
| `lib/core/di/injection.config.dart` | Regenerated | New registrations, `factoryParam` for `WeatherBloc` and `FavoriteToggleCubit` |
| `test/features/favorites/domain/usecases/*_test.dart` | Create | Use-case tests |
| `test/features/favorites/data/datasources/favorites_local_data_source_test.dart` | Create | In-memory Drift |
| `test/features/favorites/data/repositories/favorites_repository_impl_test.dart` | Create | Mocked data source |
| `test/features/weather/presentation/bloc/weather_bloc_test.dart` | Edit | `currentLocation()` param + city group |
| `test/features/weather/presentation/cubit/favorite_toggle_cubit_test.dart` | Create | Every §8 cubit sequence |
| `test/core/widgets/app_icon_button_test.dart` | Edit | `color` |
| `test/features/weather/presentation/widgets/{favorite_star_button,weather_state_view}_test.dart` | Create | Star; shared view |
| `test/features/weather/presentation/widgets/weather_view_test.dart` | Edit | Hero visibility cases |
| `test/features/weather/presentation/pages/home_page_test.dart` | Edit | `registerFactoryParam` + target test only |
| `test/features/weather/presentation/pages/city_weather_page_test.dart` | Create | Page states, app bar, star, layout |
| `test/app/router/app_router_test.dart` | Edit | City weather route |
| `test/core/di/injection_test.dart` | Edit | `WeatherBloc` with both targets; favourites registrations |
| `.claude/docs/project-overview.md`, `.claude/docs/DESIGN.md` | Edit | Spec §15 doc updates |

## Packages and codegen
- **No new packages.** Everything used is installed and in `tech-stack.md`: drift, flutter_bloc, bloc_concurrency, freezed, injectable, get_it, auto_route, mocktail, bloc_test. Don't import `package:async` (`StreamQueue`). It is only transitive and would trip `depend_on_referenced_packages`.
- `dart run build_runner build --delete-conflicting-outputs` after T4 (DI), T6 (`weather_target.freezed.dart`, DI), T7 (cubit freezed, DI), T11 (`app_router.gr.dart`) and before the gates.
- `flutter gen-l10n` after T5.
- No `drift_dev make-migrations`: the schema doesn't change (`schemaVersion` stays 1).

## Tasks

### T1. Add the favourites contract, `AddFavoriteOutcome` and the watch use cases  · layer: domain
- **Files:** `lib/features/favorites/domain/repositories/favorites_repository.dart`, `lib/features/favorites/domain/entities/add_favorite_outcome.dart`, `lib/features/favorites/domain/usecases/{watch_is_favorite,watch_favorites_count}_use_case.dart`, `test/features/favorites/domain/usecases/{watch_is_favorite,watch_favorites_count}_use_case_test.dart`. Delete `lib/features/favorites/domain/.gitkeep`.
- **Do:**
  - `abstract interface class FavoritesRepository` exactly as in spec §6: `Stream<bool> watchIsFavorite(City city)`, `Stream<int> watchCount()`, `Future<Result<int>> count()`, `Future<Result<void>> add(City city)`, `Future<Result<void>> remove(City city)`. Keep the spec's `///` docs and add a class doc: "Saved cities (F4 star, F7 list). F7 extends it." Pure Dart; import `City` from `features/location/domain/entities/city.dart`.
  - `enum AddFavoriteOutcome { added, limitReached }`, with docs per value (`added` also covers "was already saved").
  - `@injectable class WatchIsFavorite { const new(this._repository); Stream<bool> call(City city) => _repository.watchIsFavorite(city); }`, and `WatchFavoritesCount` → `Stream<int> call() => _repository.watchCount();`. Class docs explain *why*: the star updates live from the database (AC-5.3), and the count drives the limit look before a tap (Q5).
- **Tests:** mocktail `_MockFavoritesRepository`; `registerFallbackValue(pune)`.
  - `'passes the repository stream through for the city'` (a `StreamController<bool>`; `expectLater(useCase(pune), emitsInOrder([false, true, false]))`; `verify(() => repo.watchIsFavorite(pune))`)
  - `'passes the count stream through in order'` (`[0, 1, 10]`)
- **Covers:** AC-5.3 (domain), Q5, Q11, spec §6
- **Done when:** `flutter test test/features/favorites/domain` passes and `grep -rln "package:flutter\|package:drift" lib/features/favorites/domain` finds nothing.
- [x] done

### T2. Add `AddFavorite` (D6) and `RemoveFavorite`  · layer: domain
- **Files:** `lib/features/favorites/domain/usecases/{add_favorite,remove_favorite}_use_case.dart`, `test/features/favorites/domain/usecases/{add_favorite,remove_favorite}_use_case_test.dart`.
- **Do:**
  - `@injectable class AddFavorite`: `/// D6's single source: the ARB {max} and F7's counter read it. static const maxFavorites = 10;` and `Future<Result<AddFavoriteOutcome>> call(City city) async`:
    ```dart
    switch (await _repository.count()) {
      case Err(:final failure):
        return Result<AddFavoriteOutcome>.err(failure);
      case Success(:final value) when value >= maxFavorites:
        // Checked here, not only in the UI, so a stale count can't pass (D6).
        return const Result<AddFavoriteOutcome>.success(AddFavoriteOutcome.limitReached);
      case Success():
        break;
    }
    return switch (await _repository.add(city)) {
      Success() => const Result<AddFavoriteOutcome>.success(AddFavoriteOutcome.added),
      Err(:final failure) => Result<AddFavoriteOutcome>.err(failure),
    };
    ```
    Doc: a city that is already saved while at the limit also returns `limitReached`; the UI removes in that case instead (AC-6.3).
  - `@injectable class RemoveFavorite`: `Future<Result<void>> call(City city) => _repository.remove(city);`.
- **Tests:**
  - `'adds the city and returns added under the limit'` (count 3 → `add(pune)` called, `Success(added)`)
  - `'adds the 10th city at a count of 9'`
  - `'returns limitReached and writes nothing at 10'` (`verifyNever(() => repo.add(any()))`)
  - `'returns limitReached and writes nothing above 10'` (count 11, defensive)
  - `'returns the failure and writes nothing when counting fails'` (`Err(CacheFailure)`)
  - `'returns the failure when adding fails'`
  - `'exposes a limit of 10'` (`AddFavorite.maxFavorites == 10`)
  - Remove: `'removes the city through the repository'`, `'returns the repository failure'`
- **Covers:** AC-5.2 (domain), AC-6.2, AC-6.4 (outcome), D6, Q11
- **Done when:** `flutter test test/features/favorites/domain --coverage` shows 100 % of `lib/features/favorites/domain`.
- [x] done

### T3. Add `FavoritesLocalDataSource`  · layer: data
- **Files:** `lib/features/favorites/data/datasources/favorites_local_data_source.dart`, `test/features/favorites/data/datasources/favorites_local_data_source_test.dart`. Delete `lib/features/favorites/data/.gitkeep`.
- **Do:** `@lazySingleton class FavoritesLocalDataSource { new(this._db); final AppDatabase _db; }`, the only class that touches `favorites`. Copy the `_guard(action, run)` helper from `WeatherLocalDataSource` (`on Exception` → `Error.throwWithStackTrace(CacheException('Could not $action favourites: $e'), st)`).
  - `Stream<bool> watchIsFavorite(double lat, double lon) => (_db.select(_db.favorites)..where((t) => t.lat.equals(lat) & t.lon.equals(lon))).watch().map((rows) => rows.isNotEmpty).distinct();`
  - `Stream<int> watchCount()`: `final count = countAll(); return (_db.selectOnly(_db.favorites)..addColumns([count])).map((row) => row.read(count)!).watchSingle().distinct();`. Put the query in one private method that both `watchCount` and `count` use.
  - `Future<int> count() => _guard('count', () => <same query>.getSingle());`
  - `Future<void> insert({required String name, required String country, required double lat, required double lon, required DateTime addedAt, String? state})` → `_db.into(_db.favorites).insert(FavoritesCompanion.insert(name: name, country: country, lat: lat, lon: lon, addedAt: addedAt, state: Value(state)), mode: InsertMode.insertOrIgnore)`. Comment: a duplicate `(lat, lon)` is a no-op through the unique key (AC-6.4).
  - `Future<void> delete(double lat, double lon)` → `(_db.delete(_db.favorites)..where(...)).go()`.
  - Streams are not wrapped: the repository handles their errors (Q14). Doc this on each watch method.
- **Tests** (`AppDatabase(NativeDatabase.memory())`, `tearDown(db.close)`; collect stream values into a list, cancel the subscription before the end of each test, and `await pumpEventQueue()` after each write, Risk 3):
  - `'watchIsFavorite emits false, then true after insert, then false after delete'`
  - `'watchIsFavorite does not re-emit on an unrelated insert'` (insert Mumbai → the list stays `[false]`)
  - `'watchIsFavorite matches exact coordinates only'` (saved 18.52/73.86; watch 18.521/73.86 → false; Q15)
  - `'watchCount emits 0, 1, 0'`
  - `'count returns the number of rows'`
  - `'inserting the same lat/lon twice keeps one row'` (`db.select(db.favorites).get()` has length 1, first name kept)
  - `'stores a null state'`
  - `'stores addedAt as given'` (UTC round trip)
  - `'deleting a missing row does not throw'`
  - `'throws CacheException when the table is broken'` (`await db.customStatement('DROP TABLE favorites')`, then `count`, `insert` and `delete` each `throwsA(isA<CacheException>())`; Risk 4)
- **Covers:** AC-5.3 (data), AC-6.4, Q15, spec §7
- **Done when:** `flutter test test/features/favorites/data/datasources` passes with 100 % of the file covered.
- [x] done

### T4. Add `FavoritesRepositoryImpl`  · layer: data
- **Files:** `lib/features/favorites/data/repositories/favorites_repository_impl.dart`, `test/features/favorites/data/repositories/favorites_repository_impl_test.dart`, `lib/core/di/injection.config.dart` (regenerated).
- **Do:** `@LazySingleton(as: FavoritesRepository) class FavoritesRepositoryImpl implements FavoritesRepository { new(this._local, this._clock, this._logger); }`.
  - `count()` → `guardResult(_local.count)`.
  - `add(city)` → `guardResult<void>(() => _local.insert(name: city.name, state: city.state, country: city.country, lat: city.lat, lon: city.lon, addedAt: _clock.now()))`.
  - `remove(city)` → `guardResult<void>(() => _local.delete(city.lat, city.lon))`.
  - `watchIsFavorite(city)` → `_local.watchIsFavorite(city.lat, city.lon).handleError(_logStreamError, test: _isException)`, and the same for `watchCount()`. `void _logStreamError(Object e, StackTrace st) => _logger.error('Favourites stream failed', e, st);`. The comment says why: subscribers keep their last value, `Stream<T>` can't carry a `Result`, and an `Error` is a bug for the global handler (Open point 5).
  - Matching is on exact `lat`/`lon`, not the D7 rounding (doc, Q15).
  - Run build_runner and check `injection.config.dart` registers the data source, the repository and the four use cases.
- **Tests** (mocked data source and `AppLogger`, `FakeClock(DateTime.utc(2026, 12, 3, 6))`):
  - `'add writes the city fields with addedAt from the clock'` (`verify(() => local.insert(name: 'Pune', state: 'Maharashtra', country: 'IN', lat: 18.52, lon: 73.86, addedAt: clock.time))`)
  - `'add, remove and count return CacheFailure on CacheException'` (one test each, `Result<…>.err(const Failure.cache())`)
  - `'count returns the data source count'`
  - `'remove deletes by exact coordinates'`
  - `'watchIsFavorite passes values through for the city coordinates'`, `'watchCount passes values through'`
  - `'logs a stream exception and keeps the stream alive'` (controller adds `true`, then `addError(CacheException())`, then `false` → the listener gets `[true, false]` and no error; `verify(() => logger.error(any(), any(), any())).called(1)`)
  - `'lets a stream Error through'` (`addError(StateError('bug'))` → the listener's `onError` receives it; the logger isn't called)
- **Covers:** AC-5.3, AC-5.6 (data), AC-6.4, Q14, Q15, spec §7
- **Done when:** `flutter test test/features/favorites` passes, `lib/features/favorites/data` is at ≥ 90 % (aim for 100 %), and build_runner gives no further diff.
- [x] done

### T5. Add the F4 ARB keys  · layer: l10n
- **Files:** `lib/core/l10n/arb/app_en.arb`, `lib/core/l10n/arb/app_hi.arb`, `lib/core/l10n/gen/*` (regenerated).
- **Do:** add after `favoritesCount`, in both files (spec §10):
  - `"addToFavorites": "Add to favourites"`, `"@addToFavorites": { "description": "Tooltip and screen reader label of the outline star on City weather: saves the city." }`
  - `"removeFromFavorites": "Remove from favourites"`, with a description for the filled star.
  - `"favoritesLimitReached": "You can save up to {max} cities"`, `"@favoritesLimitReached": { "description": "Snackbar when the user taps the star with the maximum number of favourites saved (D6).", "placeholders": { "max": { "type": "int", "example": "10" } } }`
  - Hindi: `पसंदीदा में जोड़ें`, `पसंदीदा से हटाएँ`, `आप ज़्यादा से ज़्यादा {max} शहर सहेज सकते हैं`. All three are drafts for native review (Open point 12; list them in the build notes).
  - Run `flutter gen-l10n`.
- **Tests:** `test/core/l10n/arb_test.dart` passes unchanged (it checks every key, description and placeholder generically). Add to `test/core/l10n/l10n_test.dart` if it has per-key checks: `'formats favoritesLimitReached with the max'` (en → "You can save up to 10 cities"; hi contains "10").
- **Covers:** AC-5.1 (copy), AC-6.1 (copy), spec §10
- **Done when:** `flutter gen-l10n` gives no diff after a second run and `flutter test test/core/l10n` passes.
- [x] done

### T6. Give `WeatherBloc` a `WeatherTarget` and the city pipeline  · layer: presentation (state)
- **Files:** `lib/features/weather/presentation/bloc/weather_target.dart` (+ `.freezed.dart`), `lib/features/weather/presentation/bloc/weather_bloc.dart`, `lib/features/weather/presentation/pages/home_page.dart` (one line), `test/features/weather/presentation/bloc/weather_bloc_test.dart`, `test/features/weather/presentation/pages/home_page_test.dart`, `test/core/di/injection_test.dart`, `lib/core/di/injection.config.dart` (regenerated).
- **Do:**
  - `weather_target.dart`: `@freezed sealed class WeatherTarget with _$WeatherTarget { /// Home: GPS, else the home city (F3). const factory currentLocation() = CurrentLocationTarget; /// City weather: one chosen city (F4). const factory city(City city) = CityTarget; }`. Class doc: "Fixed for the Bloc's life".
  - `WeatherBloc`: add `@factoryParam this._target` as the **last** constructor parameter, with the field `final WeatherTarget _target;`. Update the class doc: "Loads the weather for Home (F3) or one city (F4)…". Add `bool get _isCity => switch (_target) { CityTarget() => true, CurrentLocationTarget() => false };`.
  - Split `_load`: a new private `Future<({WeatherBundle? cached, City target})?> _locate(Emitter<WeatherState> emit, {required WeatherBundle? onScreen, required bool showCache})` returns null when it has already emitted (`noLocation` or a geocoding failure). It is an exhaustive `switch (_target)`:
    - `CurrentLocationTarget()` → the existing F3 `switch (await _resolveLocation())` body, moved unchanged.
    - `CityTarget(:final city)` → `final cached = showCache ? _cacheOrNull(await _getCachedWeather(Coordinates(lat: city.lat, lon: city.lon)))?.copyWith(city: city) : null;` (Open point 6; the route city's name wins, AC-1.3) → `return (cached: cached, target: city);`.
    - `_load` then runs F3's steps 5–6 unchanged (show the cache, fetch, `_fail`).
  - Home-only handlers return at once for a city target (no emit, no use case call): `_onLocationAccess` and `_onHomeCityPicked` start with `if (_isCity) return;`. Turn the two inline settings lambdas into `_onAppSettings` / `_onLocationSettings` methods with the same guard. Comment: "Home only; City weather never shows location UI (AC-3.4)".
  - `HomePage`: `getIt<WeatherBloc>(param1: const WeatherTarget.currentLocation())`.
  - Run build_runner and check `gh.factoryParam<WeatherBloc, WeatherTarget, dynamic>(…)`.
- **Tests:**
  - Bloc file: `build()` passes `const WeatherTarget.currentLocation()`, and every existing test stays green unchanged otherwise. Add `WeatherBloc buildCity([City city = pune])`. New `group('city target', …)`, one `blocTest` per spec §8 row:
    - `'emits [loading, loaded(fresh)] for a city with no cache'`
    - `'emits [loading, loaded(cached, refreshing), loaded(fresh)] for a city when a cache exists and the fetch succeeds'`
    - `'keeps the cached bundle restamped with refreshFailure when the city fetch fails after a cache hit'`
    - `'emits [loading, error] when the city fetch fails with no cache'`
    - `'treats a city cache CacheFailure as a miss'`
    - `'shows the route city name over a cached bundle saved under another name'` (cache returns a bundle with `City(name: 'Shivajinagar', …)` at the same key → the emitted `loaded` has `city == pune`)
    - `'reads the cache and fetches with the route city coordinates'` (`verify(() => cached(Coordinates(lat: pune.lat, lon: pune.lon)))`, `verify(() => fetch(pune))`)
    - `'never resolves the device location for a city target'` (`verifyNever(resolve.call)`, `verifyNever(() => geocode(any()))`, on both `requested` and `refreshed`)
    - `'emits [loaded(refreshing), loaded(fresh)] on a city refresh'` (seeded `loaded(b)`)
    - `'keeps the content restamped with NetworkFailure when a city refresh fails'` (seed a bundle fetched 11 min earlier → `isStale` true)
    - `'does not read the cache on a city refresh'` (`verifyNever(() => cached(any()))`)
    - `'drops a second refresh for a city while one is running'` (`Completer` on `fetch`; `fetch` called once)
    - `'does nothing on a city refresh from initial, loading or error'` (one each)
    - `'ignores locationAccessRequested for a city target'`, `'ignores homeCityPicked for a city target'` (`verifyNever(() => setHome(any()))`), `'ignores appSettingsRequested and locationSettingsRequested for a city target'` (`verifyNever(appSettings.call)` / `locationSettings.call`); each expects `[]`
    - `'restarts the city load when requested again'`
  - `home_page_test.dart`: replace `registerFactory<WeatherBloc>` with `getIt.registerFactoryParam<WeatherBloc, WeatherTarget, void>((target, _) { targets.add(target); return bloc; })`. Add `'creates the WeatherBloc for the current location'` (`targets == [const WeatherTarget.currentLocation()]`). Nothing else changes.
  - `injection_test.dart`: `'build a new WeatherBloc each time, starting initial'` passes `param1: const WeatherTarget.currentLocation()`. Add `'build a WeatherBloc for a city target'` (`param1: const WeatherTarget.city(pune)` → `state == initial`; close it). Risk 1.
- **Covers:** AC-1.1, AC-1.3, AC-2.1, AC-2.3 (state), AC-3.1, AC-3.2 (state), AC-3.3 (state), AC-3.4 (state), D1, D7, spec §8 `WeatherBloc`, Q2, Q8
- **Done when:** `flutter test test/features/weather test/core/di test/app` passes, `WeatherBloc` coverage stays at 100 %, and build_runner gives no further diff.
- [x] done

### T7. Add `FavoriteToggleCubit`  · layer: presentation (state)
- **Files:** `lib/features/weather/presentation/cubit/{favorite_toggle_state,favorite_toggle_cubit}.dart` (+ `favorite_toggle_state.freezed.dart`), `test/features/weather/presentation/cubit/favorite_toggle_cubit_test.dart`, `lib/core/di/injection.config.dart` (regenerated).
- **Do:**
  - `favorite_toggle_state.dart` (one file, freezed unions):
    - `@freezed sealed class FavoriteToggleNotice { const factory limitReached() = FavoriteLimitReachedNotice; const factory failed(Failure failure) = FavoriteFailedNotice; }` (one-shot feedback).
    - `@freezed sealed class FavoriteToggleState { const factory loading() = FavoriteToggleLoading; const factory ready({required bool isFavorite, required bool isAtLimit, @Default(false) bool isUpdating, FavoriteToggleNotice? notice}) = FavoriteToggleReady; }`. Document each field.
  - `@injectable class FavoriteToggleCubit extends Cubit<FavoriteToggleState>`: `new(this._watchIsFavorite, this._watchCount, this._addFavorite, this._removeFavorite, @factoryParam this._city) : super(const FavoriteToggleState.loading());`.
    - Fields `bool? _isFavorite; int? _count; StreamSubscription<bool>? _favoriteSub; StreamSubscription<int>? _countSub;`.
    - `void start()`: subscribes to both streams. Each `onData` stores its value and calls `_emitReady()`, which emits only when both are non-null: `FavoriteToggleState.ready(isFavorite: _isFavorite!, isAtLimit: _count! >= AddFavorite.maxFavorites, isUpdating: <current isUpdating if ready, else false>, notice: null)`. Read the current `isUpdating` with an exhaustive `switch (state)`. Doc: "called once by the page's `BlocProvider.create`".
    - `Future<void> toggle() async`: `switch (state)`: `FavoriteToggleLoading()` → return; `FavoriteToggleReady(isUpdating: true)` → return; `FavoriteToggleReady(isFavorite: true) && final s` → `emit(s.copyWith(isUpdating: true, notice: null))` → `switch (await _removeFavorite(_city))`: `Success()` → `_settle()`; `Err(:final failure)` → `_settle(FavoriteToggleNotice.failed(failure))`; `FavoriteToggleReady(isAtLimit: true) && final s` → `if (s.notice != null) emit(s.copyWith(notice: null)); emit(s.copyWith(notice: const FavoriteToggleNotice.limitReached()));` (no use case call; the clear makes the listener fire on every tap, AC-6.1); `FavoriteToggleReady() && final s` → `emit(s.copyWith(isUpdating: true, notice: null))` → `switch (await _addFavorite(_city))`: `Success(value: AddFavoriteOutcome.added)` → `_settle()`; `Success(value: AddFavoriteOutcome.limitReached)` → `_settle(const FavoriteToggleNotice.limitReached())`; `Err(:final failure)` → `_settle(FavoriteToggleNotice.failed(failure))`. Order the cases so the pattern switch stays exhaustive with no wildcard.
    - `_settle([FavoriteToggleNotice? notice])`: if `isClosed`, return; otherwise, from the **current** `FavoriteToggleReady` state (a stream emission may have landed meanwhile), `emit(s.copyWith(isUpdating: false, notice: notice))`.
    - `close()` cancels both subscriptions, then `super.close()`.
    - The icon flips only when the stream emits (AC-5.2), never optimistically. No `try/catch`.
  - Run build_runner (`gh.factoryParam<FavoriteToggleCubit, City, dynamic>`).
- **Tests** (`bloc_test`; mocked use cases; `StreamController<bool>.broadcast()` and `StreamController<int>.broadcast()` returned by the watch mocks; `registerFallbackValue(pune)`). One `blocTest` per spec §8 sequence:
  - `'starts loading'`
  - `'stays loading until both streams emit'` (only `isFavorite` emits → `[]`)
  - `'emits ready(false, false) once both streams emit'`
  - `'follows isFavorite from the stream'` (→ `ready(isFavorite: true, …)`)
  - `'marks isAtLimit at a count of 10, not 9'`
  - `'adds on toggle and flips only when the stream emits'` (`[ready(isUpdating: true), ready(isUpdating: false), ready(isFavorite: true)]`; `verify(() => add(pune))`)
  - `'removes on toggle when it is a favourite'`
  - `'shows limitReached without calling AddFavorite at the limit'`
  - `'sets limitReached again on a second tap at the limit'` (`[ready(notice: limitReached), ready(notice: null), ready(notice: limitReached)]`)
  - `'shows limitReached when AddFavorite reports it'` (race, AC-6.2)
  - `'shows failed with the failure when add fails'`, `'shows failed with the failure when remove fails'`, and the star stays unchanged (`isFavorite` as before)
  - `'ignores toggle while an update runs'` (`Completer` on `add`; two toggles → `add` called once)
  - `'ignores toggle while loading'`
  - `'clears the notice on the next stream update'`
  - `'removes at the limit when it is a favourite'` (count 10, `isFavorite` true → `remove` called; AC-6.3)
  - `'cancels both subscriptions on close'` (`controller.hasListener` false for both)
  - `'emits nothing after close when a use case completes late'`
- **Covers:** AC-5.1 (state), AC-5.2, AC-5.3, AC-5.5, AC-5.6 (state), AC-6.1 (state), AC-6.2, AC-6.3, spec §8 `FavoriteToggleCubit`, Q6
- **Done when:** `flutter test test/features/weather/presentation/cubit` passes with 100 % coverage of the cubit and state files' hand-written code.
- [x] done

### T8. Add a colour to `AppIconButton` and build `FavoriteStarButton`  · layer: presentation (widgets)
- **Files:** `lib/core/widgets/app_icon_button.dart`, `test/core/widgets/app_icon_button_test.dart`, `lib/features/weather/presentation/widgets/favorite_star_button.dart`, `test/features/weather/presentation/widgets/favorite_star_button_test.dart`.
- **Do:**
  - `AppIconButton`: add `this.color` (after `tonal`) and `/// The icon colour. Null uses `ink` (`onSurface`). final Color? color;`, then `foregroundColor: color ?? scheme.onSurface` (Open point 2).
  - `FavoriteStarButton extends StatefulWidget`: `const new({required this.isFavorite, required this.isAtLimit, required this.onPressed, super.key});` (`onPressed` is a nullable `VoidCallback?`; null while the state is unknown). `static const double bounceScale = 1.2;`.
  - State: `double _scale = 1;`. `didUpdateWidget`: if `oldWidget.isFavorite != widget.isFavorite` and `AppDurations.resolve(context, AppDurations.fast) != Duration.zero`, call `setState(() => _scale = FavoriteStarButton.bounceScale)` (Open point 3).
  - `build`: `final colors = context.colors; final l10n = context.l10n;` → `MergeSemantics(child: Semantics(toggled: widget.isFavorite, child: AnimatedScale(scale: _scale, duration: AppDurations.resolve(context, AppDurations.fast), curve: AppDurations.fastCurve, onEnd: () { if (_scale != 1) setState(() => _scale = 1); }, child: AppIconButton(icon: isFavorite ? Icons.star_rounded : Icons.star_outline_rounded, tooltip: isFavorite ? l10n.removeFromFavorites : l10n.addToFavorites, color: isFavorite ? colors.sun : (isAtLimit ? colors.inkFaint : null), onPressed: widget.onPressed))))`. At the limit the button stays **enabled** (spec §11). No business logic. The class doc cites DESIGN.md §5.2 and §7 and says the colour isn't the only signal (shape + `toggled`, Q16).
- **Tests:**
  - `AppIconButton`: `'uses onSurface by default'` (existing behaviour), `'uses the given colour'` (the `IconButton` style's `foregroundColor` resolves to the colour).
  - Star (`pumpApp`, light and dark where colour matters):
    - `'shows an ink outline star with "Add to favourites" when not a favourite'`
    - `'shows a sun filled star with "Remove from favourites" when a favourite'` (`AppColors.light.sun`; dark uses `AppColors.dark.sun`)
    - `'shows an ink-faint outline star at the limit and stays enabled'` (`onPressed` fires)
    - `'is one semantics node: button, label and toggled'` (`tester.getSemantics(find.byType(FavoriteStarButton))` `matchesSemantics(isButton: true, hasToggledState: true, isToggled: …, label: …, hasTapAction: true, isEnabled: true, hasEnabledState: true, isFocusable: true)`; adjust flags to what Flutter reports, but the label and toggled state must be on the same node)
    - `'is disabled when onPressed is null'`
    - `'has a 48 × 48 hit area'` (`tester.getSize(find.byType(IconButton))`)
    - `'bounces when isFavorite changes'` (re-pump with the flipped value → `AnimatedScale.scale == 1.2`; after `pump(AppDurations.fast)` × 2 → 1.0)
    - `'does not bounce with animations disabled'` (`disableAnimations: true` → the scale stays 1.0)
    - `'uses Hindi tooltips under hi'`
- **Covers:** AC-5.1, AC-5.4, AC-6.1 (look), spec §5 `FavoriteStarButton`, §11 (star), Q16
- **Done when:** `flutter test test/core/widgets test/features/weather/presentation/widgets test/goldens` passes, and `git diff --stat test/goldens` is empty.
- [x] done

### T9. Let `WeatherView` report the hero's visibility  · layer: presentation (widgets)
- **Files:** `lib/features/weather/presentation/widgets/weather_view.dart`, `test/features/weather/presentation/widgets/weather_view_test.dart`.
- **Do:** (Q4; additive, Home passes nothing)
  - Convert `WeatherView` to a `StatefulWidget` with the same `const` constructor plus `this.onHeroVisibilityChanged`: `/// Called with whether any part of the hero is inside the scroll view, after the first layout and whenever that changes. City weather uses it for its app bar title. final ValueChanged<bool>? onHeroVisibilityChanged;`.
  - State holds `final _heroKey = GlobalKey();`, `final _scrollKey = GlobalKey();` and `bool? _lastReported`. Pass `_heroKey` down through `_Sections` / `_LeftPane` to `WeatherHeroCard(key: heroKey, …)` (both layouts render the hero in `_LeftPane`). Put `_scrollKey` on the `CustomScrollView`.
  - Wrap the `CustomScrollView` in a `NotificationListener<ScrollNotification>` (handle `ScrollUpdateNotification` and `ScrollEndNotification`) and a `NotificationListener<ScrollMetricsNotification>` (resize, rotation). Each one runs `_report()` only when `notification.depth == 0` (Risk 2: the hourly strip's horizontal scroll bubbles up), and returns `false`.
  - `_report()`: return if the callback is null. Read both render boxes with patterns (`if (_heroKey.currentContext?.findRenderObject() case final RenderBox hero when hero.hasSize)`, and the same for the scroll box), then `final bottom = hero.localToGlobal(Offset(0, hero.size.height), ancestor: scrollBox).dy; final visible = bottom > 0;`. If `visible != _lastReported`, store it and call the callback. No hard-coded offsets (spec §5).
  - `initState`: `WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) _report(); });` for the first value.
  - Rendering is unchanged when the callback is null.
- **Tests** (existing tests unchanged and green; add, at 390 × 844 so the content scrolls):
  - `'reports the hero visible after the first layout'` (callback values `[true]`)
  - `'reports hidden once the hero scrolls fully under the top, and visible again on scroll back'` (`tester.drag(find.byType(CustomScrollView), const Offset(0, -600))` → `[true, false]`; drag back → `[true, false, true]`)
  - `'does not report while part of the hero is still visible'` (a drag smaller than the hero → still `[true]`)
  - `'ignores the hourly strip scrolling sideways'` (drag the strip horizontally → no new value)
  - `'reports from the left pane in the two-pane layout'` (1194 × 600)
  - `'reports again after a resize changes the answer'` (scroll so the hero is just hidden, then resize wider → recomputed without a crash)
  - `'works without a callback'` (no exception while scrolling)
- **Covers:** AC-4.2 (detection), spec §5 collapsing title, Q4
- **Done when:** `flutter test test/features/weather/presentation/widgets test/goldens` passes, and `git diff --stat test/goldens` is empty.
- [x] done

### T10. Pull the shared Home/City body into `WeatherStateView`  · layer: presentation (widgets, refactor)
- **Files:** `lib/features/weather/presentation/widgets/weather_state_view.dart`, `lib/features/weather/presentation/pages/home_page.dart`, `test/features/weather/presentation/widgets/weather_state_view_test.dart`.
- **Do:** (Q3, Open point 9)
  - `class WeatherStateView extends StatelessWidget`: `const new({required this.onErrorAction, this.noLocationBuilder, this.onHeroVisibilityChanged, super.key});`, with `final ValueChanged<ErrorAction> onErrorAction; final Widget Function(BuildContext context, WeatherNoLocation state)? noLocationBuilder; final ValueChanged<bool>? onHeroVisibilityChanged;`. Doc: "The body Home and City weather share: skeleton, content with pull to refresh, the refresh-failure snackbar and the error view. Reads `WeatherBloc` and `AppSettingsCubit` from context. `noLocationBuilder` null renders the skeleton (a city target never reaches `noLocation`)."
  - Move these **unchanged** from `_HomeViewState`: the refresh-failure `BlocListener` (`listenWhen` + `_onRefreshFailure` with the exhaustive `Failure` switch), `_onRefresh` (the completer on `bloc.stream.firstWhere`), `_openDay` (`context.router.push(DayDetailRoute(day:, city: bundle.city, utcOffset: bundle.current.timezoneOffset))`), the `units` select and the `_Skeleton` private class. Body: `BlocListener(…, child: BlocBuilder<WeatherBloc, WeatherState>(builder: (context, state) => switch (state) { WeatherInitial() || WeatherLoading() => const _Skeleton(…), WeatherLoaded(:final bundle, :final now) => WeatherView(bundle:, units:, now:, onRefresh: () => _onRefresh(context), onDayTap: (day) => _openDay(context, bundle, day), onHeroVisibilityChanged: onHeroVisibilityChanged), final WeatherNoLocation s => noLocationBuilder?.call(context, s) ?? const _Skeleton(…), WeatherError(:final failure) => AppErrorView(failure: failure, onAction: onErrorAction) }))`. Use private top-level or static helpers that take `BuildContext`, not widget-returning methods.
  - `HomePage`: `_HomeView` keeps the blocked-location listener, `_showSheet`, `_pickHomeCity`, `_onErrorAction` (all five actions) and the app bar search action. Its body becomes `WeatherStateView(onErrorAction: _onErrorAction, noLocationBuilder: (context, state) => EmptyStateView(…same as today, isPrimaryLoading: state.isRequesting…))`. Its `MultiBlocListener` keeps only the blocked listener. Remove the imports it no longer uses.
- **Tests:**
  - **All existing `home_page_test.dart` tests pass with no edits** (beyond T6's param). This is the refactor's proof.
  - `weather_state_view_test.dart` (mock `WeatherBloc`, real `AppSettingsCubit`, mock `StackRouter`): `'renders the skeleton for noLocation when no builder is given'`, `'uses the noLocation builder when given'`, `'passes onHeroVisibilityChanged to WeatherView'` (find `WeatherView` → its field is the given callback), `'calls onErrorAction from the error view'`.
- **Covers:** AC-1.2, AC-2.2, AC-3.1, AC-3.2, AC-3.3, AC-7.1 (shared), Q3
- **Done when:** `flutter test test/features/weather test/app` passes and `HomePage` no longer declares `_onRefresh`, `_onRefreshFailure`, `_openDay` or `_Skeleton`.
- [x] done

### T11. Build `CityWeatherPage` (body, back, route)  · layer: presentation (page + routing)
- **Files:** `lib/features/weather/presentation/pages/city_weather_page.dart`, `lib/app/router/app_router.dart` (+ `app_router.gr.dart`), `test/features/weather/presentation/pages/city_weather_page_test.dart`, `test/app/router/app_router_test.dart`.
- **Do:**
  - `@RoutePage() class CityWeatherPage extends StatelessWidget`: `const new({@PathParam('lat') required this.lat, @PathParam('lon') required this.lon, required this.city, super.key});` with docs: path params fill `/city/:lat/:lon`, and `city` carries the name, country and state (no deep links in v1, Q1).
  - `build`: `assert(lat == city.lat && lon == city.lon, 'path and city disagree');` (Open point 8) → `MultiBlocProvider(providers: [BlocProvider(create: (_) => getIt<WeatherBloc>(param1: WeatherTarget.city(city))..add(const WeatherEvent.requested())), BlocProvider(create: (_) => getIt<FavoriteToggleCubit>(param1: city)..start())], child: _CityWeatherView(city: city))`. These are the only `getIt` calls.
  - `_CityWeatherView` (`StatefulWidget`; T12 adds the title state): `Scaffold(appBar: AppBar(leading: BackButton(onPressed: () => unawaited(context.router.maybePop()))), body: WeatherStateView(onErrorAction: _onErrorAction))`. Pass no `noLocationBuilder`, so `noLocation` renders the skeleton.
  - `_onErrorAction`: exhaustive switch: `retry` → `context.read<WeatherBloc>().add(const WeatherEvent.requested())`; `search` → `unawaited(context.router.push(SearchRoute()))` (Q9); `requestLocationPermission || enableLocationService || openAppSettings` → `break` with the comment "a city target never produces location failures".
  - Router: add `AutoRoute(page: CityWeatherRoute.page, path: '/city/:lat/:lon')` after `SearchRoute`, and update the class doc (City weather receives a typed `City`). Run build_runner and check `CityWeatherRoute({required double lat, required double lon, required City city, Key? key})` with `rawPathParams: {'lat': lat, 'lon': lon}`.
- **Tests:**
  - Router: `'has city weather at /city/:lat/:lon with no guard'`; `'carries the typed City and fills the path params'` (`final r = CityWeatherRoute(lat: pune.lat, lon: pune.lon, city: pune); r.args!.city == pune; r.rawPathParams == {'lat': pune.lat, 'lon': pune.lon}`); the root-route list test now has five names; `'has day detail at /city/day with no guard'` still passes.
  - Page (`city_weather_page_test.dart`): register `getIt.registerFactoryParam<WeatherBloc, WeatherTarget, void>` (record the target) and `registerFactoryParam<FavoriteToggleCubit, City, void>` (record the city), returning `MockBloc` / `MockCubit` (`_MockFavoriteToggleCubit extends MockCubit<FavoriteToggleState> implements FavoriteToggleCubit`, start state `ready(false, false)`, `when(cubit.start).thenReturn(null)`). Wrap the page in `BlocProvider<AppSettingsCubit>.value` and `StackRouterScope(controller: router, stateHash: 0, child: CityWeatherPage(lat:, lon:, city: pune))` through `pumpApp`. `tearDown(getIt.reset)`. Use `pump()` for loading states.
    - `'creates the WeatherBloc for the route city and adds requested'` (`targets == [WeatherTarget.city(pune)]`)
    - `'creates the FavoriteToggleCubit for the route city and starts it'`
    - `'shows the skeleton over placeholder data while initial or loading'` (`AppLoader`; no centred spinner; no `RefreshIndicator`)
    - `'renders noLocation as the skeleton'`
    - `'shows the weather for the route city when loaded'`, `'shows the stale pill and warning footer for stale data'`
    - `'shows AppErrorView for each failure'` (Network, Unauthorized + dev hint in dev, RateLimit, Server, NotFound "City not found")
    - `'adds requested on Retry'`, `'pushes browse Search on Search again'` (`SearchRoute()` with the default purpose)
    - `'never shows the no-location empty state or the location sheet'` (`noLocation(blockedBy: LocationPermanentlyDeniedFailure())` → no "Where should we look?", no `LocationAccessSheet`)
    - `'shows the no-connection snackbar once per failed refresh'` and `'shows the failure title for other refresh failures'`
    - `'adds refreshed on pull and completes when the refresh settles'`
    - `'pushes DayDetailRoute with the tapped day, the bundle city and offset'`
    - `'pops with the router from the back button'` (`verify(() => router.maybePop()).called(1)`; stub it `thenAnswer((_) async => true)`)
    - `'rebuilds for a units or locale change without adding an event'`
- **Covers:** AC-1.1, AC-1.2, AC-2.1–2.3 (UI), AC-3.1–3.4, AC-4.1 (back), AC-7.1, AC-7.2, spec §5 table, §9, Q1, Q7, Q9, Q10
- **Done when:** `flutter test test/features/weather test/app` passes, build_runner gives no further diff, and `grep -rn "Navigator\." lib/features/weather` finds nothing.
- [x] done

### T12. Add the collapsing title, the star and the favourites snackbars  · layer: presentation (page)
- **Files:** `lib/features/weather/presentation/pages/city_weather_page.dart`, `test/features/weather/presentation/pages/city_weather_page_test.dart`.
- **Do:**
  - `_CityWeatherViewState`: `bool _heroVisible = true;`. Pass `WeatherStateView(onHeroVisibilityChanged: (visible) => setState(() => _heroVisible = visible))`.
  - App bar `title: BlocBuilder<WeatherBloc, WeatherState>(builder: (context, state) => _CollapsingTitle(name: widget.city.name, visible: switch (state) { WeatherInitial() || WeatherLoading() || WeatherNoLocation() => false, WeatherLoaded() => !_heroVisible, WeatherError() => true }))` (AC-4.2, AC-4.3). The title always shows the **route** city's name (AC-1.3).
  - `_CollapsingTitle` (private `StatelessWidget`): `AnimatedOpacity(opacity: visible ? 1 : 0, duration: AppDurations.resolve(context, AppDurations.fast), curve: AppDurations.fastCurve, child: ExcludeSemantics(excluding: !visible, child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis)))`. The style comes from `appBarTheme` (`title-lg`). No colours set; no tint (AC-4.4).
  - `actions: [BlocBuilder<FavoriteToggleCubit, FavoriteToggleState>(builder: (context, state) => switch (state) { FavoriteToggleLoading() => const FavoriteStarButton(isFavorite: false, isAtLimit: false, onPressed: null), FavoriteToggleReady(:final isFavorite, :final isAtLimit) => FavoriteStarButton(isFavorite: isFavorite, isAtLimit: isAtLimit, onPressed: () => unawaited(context.read<FavoriteToggleCubit>().toggle())) })]`. It stays enabled while `isUpdating`: the cubit ignores those taps (AC-5.5).
  - Wrap the `Scaffold` in a `BlocListener<FavoriteToggleCubit, FavoriteToggleState>` with `listenWhen: (p, c) => p != c && switch (c) { FavoriteToggleReady(:final notice) => notice != null, FavoriteToggleLoading() => false }`. The listener does `showAppSnackBar(context, switch (notice) { FavoriteLimitReachedNotice() => l10n.favoritesLimitReached(AddFavorite.maxFavorites), FavoriteFailedNotice(:final failure) => FailureCopy.of(failure, l10n).title })`. Bind `notice` with an `if (state case FavoriteToggleReady(notice: final notice?))` pattern.
  - Weather presentation imports only favourites **domain** (`AddFavorite`); no `favorites/data` or `favorites/presentation` import.
- **Tests** (same file; pump at 390 × 844 so the page scrolls):
  - Title: `'hides the title at the top and keeps it out of semantics'` (opacity 0; `find.bySemanticsLabel('Pune')` finds only the hero's merged label, not an app bar node), `'shows the title after scrolling past the hero and hides it on scroll back'` (drag up → opacity 1 after `pump(AppDurations.fast)`; drag down → 0), `'hides the title while loading'`, `'shows the title in the error state'`, `'uses a zero fade with animations disabled'` (`AnimatedOpacity.duration == Duration.zero`), `'shows the route city name in the title over a cached bundle with another name'`, `'keeps the title to one line with an ellipsis at text scale 2.0'` (a long name; no overflow)
  - Star: `'disables the star while the favourite state loads'`, `'shows the outline star when not a favourite and the filled star when it is'` (state switch via `whenListen`), `'calls toggle on tap'`, `'shows "You can save up to 10 cities" for a limitReached notice'`, `'shows "Something went wrong" for a failed notice'`, `'shows a second limit snackbar for a second notice, replacing the first'` (emit `ready(notice: limitReached)` → `ready(notice: null)` → `ready(notice: limitReached)` → `find.text(...)` finds one, and the listener fired twice), `'keeps the app bar neutral'` (`AppBar` background equals `colorScheme.surface`, light and dark)
  - Layout: `'shows one column at 390 and 700 and two panes at 1194'`, `'does not overflow at text scale 2.0 on 390 × 844 and 320 × 568'` (scroll to the end; `tester.takeException()` is null), `'renders in the dark theme'`
  - Traversal smoke: `'reads back, star, then the hero in order'` (semantics order of the back tooltip, the star label and the hero label)
- **Covers:** AC-1.3 (title), AC-4.1–4.4, AC-5.1, AC-5.2 (wiring), AC-5.5, AC-5.6, AC-6.1, spec §5 collapsing title, §11, Q4, Q13, Q17
- **Done when:** `flutter test test/features/weather` passes and `grep -rn "favorites/data\|favorites/presentation" lib/features/weather` finds nothing.
- [x] done

### T13. Update the DI tests  · layer: cross-cutting
- **Files:** `test/core/di/injection_test.dart`.
- **Do:** add a group `'F4 favourites dependencies'` that reuses the file's `configureDependencies` + fake path provider setup:
  - `'resolve the four favourites use cases'` (`WatchIsFavorite`, `WatchFavoritesCount`, `AddFavorite`, `RemoveFavorite`)
  - `'bind FavoritesRepository and FavoritesLocalDataSource as singletons'` (`isA<FavoritesRepositoryImpl>()`, `same(...)` twice)
  - `'build a new FavoriteToggleCubit for a city, starting loading'` (`getIt<FavoriteToggleCubit>(param1: pune)` twice → not `same`; `state == const FavoriteToggleState.loading()`; close both)
  - `'save and watch a favourite through the real database'` (`AddFavorite()(pune)` → `Success(added)`; `WatchIsFavorite()(pune).first` → true; then `RemoveFavorite`). Close the database in `tearDown` if the group's setup doesn't already.
  - T6 already covers `WeatherBloc` with both targets.
- **Covers:** spec §14 (`injection_test`), CLAUDE.md DI
- **Done when:** `flutter test test/core/di` passes.
- [x] done

### T14. Update the docs  · layer: docs
- **Files:** `.claude/docs/project-overview.md`, `.claude/docs/DESIGN.md`.
- **Do** (only what the user approved; ask first if any Open point was rejected):
  - **Overview §5:** City weather row: "`/city/:lat/:lon` (typed `City` argument; path params filled from it; no deep links in v1)".
  - **§9 favorites:** add `WatchFavoritesCount` (F4, for the star's limit look); note `AddFavorite` returns `AddFavoriteOutcome` (`added` / `limitReached`) and owns `maxFavorites = 10` (D6).
  - **§10:** `WeatherBloc` takes a `WeatherTarget` (`currentLocation` for Home, `city` for City weather; Home-only events are ignored for a city). `FavoriteToggleCubit` lives in `weather/presentation/cubit/` and depends on favourites domain use cases only; star state comes from `WatchIsFavorite` + `WatchFavoritesCount`.
  - **§11 Drift:** "F4 writes v1 `favorites` rows; the v1 → v2 step (F7) must backfill `sortOrder` for existing rows (for example by `addedAt`)" (Open point 10).
  - **§13:** the weather folder line gains `cubit/` (`favorite_toggle_cubit`) and `widgets/weather_state_view`.
  - **DESIGN.md §5.1:** `AppIconButton` + optional `color`. **§5.2:** `FavoriteStarButton`: `inkFaint` outline at the limit (still enabled), `toggled` semantics on one merged node, scale bounce to 1.2 and back over `motion-fast`, none under reduce motion. `WeatherView` + `onHeroVisibilityChanged`. New row `WeatherStateView` (shared body). **§6.5:** the title appears once the hero is fully under the app bar, hidden while loading, always shown in the error state. **§8.2:** `addToFavorites`, `removeFromFavorites`, `favoritesLimitReached` (`{max}`). **§11 changelog:** a `v1.7 (<build date>)` entry in the existing format (the current last entry is v1.6).
  - Don't edit `CLAUDE.md` (nothing in it changes).
- **Tests:** none.
- **Covers:** spec §15 DoD (docs), Q1, Q2, Q5, Q6
- **Done when:** the docs match the code.
- [x] done

### T15. Run the quality gates and write the build notes  · layer: final
Run the gates below, then add a "Build notes (date)" section to this plan in the F3 format: fallbacks used, deviations, the outcome of each Open point, the `.gitkeep`s removed, the Hindi strings for native review, artboard comparison results (or "not checked"), and the gate results. Tick the spec §15 checklist in the notes, not in the spec.
- [x] done

## Quality gates (final task)
Run in CI order. Every one must pass.
1. `dart run build_runner build --delete-conflicting-outputs`, then `flutter gen-l10n`, then `git status --porcelain lib test`: only the expected files. `weather_target.freezed.dart`, `favorite_toggle_state.freezed.dart`, `injection.config.dart`, `app_router.gr.dart` and `lib/core/l10n/gen/*` are committed and stable. No change under `drift_schemas/` or `test/core/storage/database/app_database/generated/`.
2. `dart format --set-exit-if-changed lib test integration_test`
3. `flutter analyze`: 0 issues, and any new `// ignore:` has a reason.
4. `~/.pub-cache/bin/very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`. Targets: `lib/features/favorites/domain` 100 %; `lib/features/favorites/data` ≥ 90 %; `WeatherBloc` and `FavoriteToggleCubit` ≥ 90 %; overall ≥ 80 %. The project has been at 100 % line coverage, so investigate every uncovered line.
5. Goldens: **no new goldens and no `--update-goldens`** (Q12). `flutter test test/goldens` passes and `git diff --stat test/goldens` is empty.
6. Drift: `test/core/storage/database/app_database/migration_test.dart` passes and `schemaVersion` is still 1.
7. Greps, each finding nothing: `grep -rn "Navigator\.\(push\|pop\|maybePop\)" lib`; `grep -rln "package:flutter\|package:dio\|package:drift" lib/features/*/domain`; `grep -rn "kDebugMode" lib`; `grep -rn "favorites/data\|favorites/presentation" lib/features/weather`; `grep -rn "features/.*/data/\|features/.*/presentation/" lib/core lib/features/favorites/domain`; `grep -rn "Color(0x\|EdgeInsets.all([0-9]\|BorderRadius.circular\|fontSize:\|Duration(milli" lib/features/weather/presentation lib/core/widgets/app_icon_button.dart`; `grep -rn " is [A-Z]" lib/features/weather/presentation lib/features/favorites` (only the `e is Exception` stream filter is allowed).
8. Build: `flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json`.
9. Integration test: **none in F4** (Phase 9).
10. Manual device check: **deferred** until F6 or F7 adds an entry point (Q7). Say so in the build notes.

## Spec coverage check
| Acceptance criterion | Task(s) |
|---|---|
| AC-1.1 `WeatherView` for the route city; never GPS or the home city | T6, T11 |
| AC-1.2 Body identical to Home; no request on units or language | T9 (unchanged rendering), T10, T11, T12 (layout) |
| AC-1.3 Hero and title show the route city's name over another cached name | T6, T12 |
| AC-2.1 Cache shown before the network; fetch starts at once | T6, T11 |
| AC-2.2 Skeleton over placeholder data, no spinner | T10, T11 |
| AC-2.3 Fetch replaces the cache row; stale after > 10 min, not at 10 | T6 (reuses F3 `FetchWeather` / `restampedAt`), T11 (stale UI) |
| AC-3.1 Pull runs `refreshed` for the city; droppable | T6, T10, T11 |
| AC-3.2 Refresh snackbars: Network vs `FailureCopy` title | T10, T11 |
| AC-3.3 Error view with §8.3 copy; Retry; Search again | T6, T11 |
| AC-3.4 No empty state or location sheet | T6, T11 |
| AC-4.1 Back (router), one-line title, trailing star | T11, T12 |
| AC-4.2 Title hidden at top, fades in past the hero, hides on return; reduce motion | T9, T12 |
| AC-4.3 Title hidden in loading, shown in error | T12 |
| AC-4.4 Neutral app bar, no tint | T12 |
| AC-5.1 Star icons, colours, tooltips | T5, T8, T12 |
| AC-5.2 Add/remove through use cases; icon follows the stream | T2, T4, T7, T12 |
| AC-5.3 Live updates from changes elsewhere | T1, T3, T4, T7 |
| AC-5.4 Scale bounce; none under reduce motion | T8 |
| AC-5.5 Taps ignored while updating | T7, T12 |
| AC-5.6 Failure snackbar; star unchanged | T4, T7, T12 |
| AC-6.1 Limit look, snackbar on every tap (replaced, not queued) | T5, T7, T8, T12 |
| AC-6.2 Cap enforced in `AddFavorite` | T2, T7 |
| AC-6.3 Remove allowed at the limit; enabled after | T7, T3 (count stream) |
| AC-6.4 Idempotent add | T2, T3 |
| AC-7.1 5-day row → `DayDetailRoute(day:, city:, utcOffset:)` | T10, T11 |
| AC-7.2 `context.router` only | T11, gates (grep) |

## Notes for the coder
- **Constructor syntax:** follow the codebase: `new(this._x);`, `const new({...})`, `factory of(...)`, freezed `const factory city(City city) = CityTarget;`. Put required named parameters first. Copy from `weather_bloc.dart`, `app_settings_cubit.dart` (`@factoryParam super.initialState`), `weather_local_data_source.dart` and `failure_copy.dart`.
- **`Result` typing:** always write the type argument (`Result<AddFavoriteOutcome>.success(...)`, `Result<void>.err(f)`); a bare `Result.err` infers `Result<Never>` and breaks `bloc_test` equality.
- **Exhaustive switches, no wildcard on sealed types:** `Result`, `Failure`, `WeatherTarget`, `WeatherState`, `FavoriteToggleState`, `FavoriteToggleNotice`, `AddFavoriteOutcome` and `ErrorAction`. No `try/catch` in the Bloc, cubit or widgets. The only `is` is the stream filter's `e is Exception` (Open point 5).
- **D1:** for a city, `GetCachedWeather` runs before `FetchWeather` in the same handler, and a fetch always follows a cache hit. A cache read failure is a miss.
- **D2 / D3:** nothing in F4 knows about units or locale beyond formatting. Don't add `lang` or `units`.
- **D6:** `AddFavorite.maxFavorites` is the only `10`. The snackbar reads it through `{max}`, and the cubit's `isAtLimit` compares against it. Never write a literal 10 in the cubit, the page or the tests' expectations of the constant (tests may assert the rendered "10").
- **D7 vs favourites:** the weather cache key is rounded (`weatherCacheKey`), but favourites match exact `lat`/`lon` (Q15). Don't call `weatherCacheKey` in favourites code.
- **Drift:** don't touch `tables/favorites.dart`, `schemaVersion` or `drift_schemas/`. `insertOrIgnore` relies on the existing unique key. Watch streams re-run on any `favorites` change, which is why both are `.distinct()`.
- **get_it params:** the real container needs `param1` for `WeatherBloc` and `FavoriteToggleCubit`. In widget tests, use `registerFactoryParam<…, …, void>` so the test can assert the param; `app_test.dart`'s `registerFactory<WeatherBloc>` still works because get_it ignores params for plain factories. Every file that registers in `getIt` keeps `tearDown(getIt.reset)` (one isolate for all files).
- **Mocks:** `MockCubit` / `MockBloc` stub `close`. Stub `cubit.start` (void) and `cubit.toggle` (`thenAnswer((_) async {})`) explicitly. Stub `router.maybePop()` and `router.push(any())`. Use `registerFallbackValue` for `SearchRoute()`, `DayDetailRoute(...)`, `WeatherEvent.requested()` and `pune`.
- **Skeleton shimmer never settles:** `pump()` / `pump(duration)` in `initial`/`loading`, or `disableAnimations: true`. Never `pumpAndSettle` with a loading state on screen.
- **Hero visibility:** no hard-coded offsets. Measure from the hero's `RenderBox` against the scroll view's box, filter notifications with `depth == 0`, and dedupe in `WeatherView` so the page only rebuilds on a real change.
- **Tint rule:** the app bar, title and star stay neutral. The only tinted surface on City weather is the hero (unchanged).
- **Snackbars:** always `showAppSnackBar` (it replaces, never queues). One-shot cubit notices are cleared before they are set again, so `listenWhen` sees a change on every tap.
- **Not in F4:** the Search result tap and the Favourites tile tap (F6, F7). `FavoriteCity`, `WatchFavorites`, reorder, swipe delete with Undo, and the v2 migration (F7). Day detail content (F5). `ConnectivityCubit` and the shell `OfflineBanner` (Phase 8). New goldens (Q12). No snackbar on a successful add or remove (Q17). No temporary entry point to reach the page (Q7). Don't touch native flavor config.
- **Git:** small Conventional Commits per task, for example `feat(favorites): add the favourites domain`, `feat(favorites): add the favourites data layer`, `feat(l10n): add the City weather strings`, `feat(weather): give WeatherBloc a city target`, `feat(weather): add FavoriteToggleCubit`, `feat(weather): add FavoriteStarButton`, `feat(weather): report hero visibility from WeatherView`, `refactor(weather): share the weather body between Home and City`, `feat(weather): build the City weather page`, `test(di): cover the F4 registrations`, `docs: record F4 decisions`. Run the gates before each commit. Don't commit or push unless the user asks.

## Build notes (2026-12-03)

**Deviations and corrections to the plan**
- **`app_test.dart` was affected** (the plan said it wasn't). get_it asserts when a param is passed to a plain `registerFactory`, so its `WeatherBloc` mock now uses `registerFactoryParam` (T6).
- **`pune` fixture coordinates** are 18.5204 / 73.8567, not 18.52 / 73.86. The repository tests use `pune.lat` / `pune.lon`.
- **Generated l10n methods take named parameters**: `favoritesLimitReached(max: ...)`.
- **Stream filter** is `static bool _isException(dynamic e)`: `Stream.handleError`'s `test` is typed `bool Function(dynamic)`. It is the only non-generated `is` check.
- **`FavoriteToggleCubit._settle`** uses an `if`-case instead of a switch, because the state never returns to `loading` once a toggle runs (a `Loading` branch would be dead code).
- T11 and T12 were built in one pass (title, star and snackbars live in the same file); their tests are still split by group.
- Two extra page tests cover the unreachable-looking location actions and the favourite state returning to `loading`, to keep `city_weather_page.dart` at 100 %.

**Open points**
- Q1–Q18 and the plan's open points: all spec defaults taken as written. `AppIconButton.color`, the 1.2 bounce, one merged star semantics node, log-and-swallow for stream `Exception`s, no cache read on a city refresh, an explicit `BackButton`, the path assert in `build` and the name `WeatherStateView` were all built as the plan said.
- **Artboards (Q13): not checked** (`.claude/docs/design/screens/` doesn't exist). DESIGN.md §5.2 won: no `primary-container` well behind the star.
- **F7 `sortOrder` backfill** is recorded in overview §11.

**`.gitkeep`s removed:** `lib/features/favorites/data/`, `lib/features/favorites/domain/`.

**Hindi for native review:** `addToFavorites`, `removeFromFavorites`, `favoritesLimitReached`.

**Gates**
1. build_runner and `flutter gen-l10n`: clean. No change under `drift_schemas/` or `test/goldens`.
2. `dart format --set-exit-if-changed lib test integration_test`: pass.
3. `flutter analyze`: 0 issues, no new `// ignore:`.
4. `very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random`: 1181 tests pass. Overall about 99.9 % lines. `favorites/domain` 16/16, `favorites/data` 53/53, `WeatherBloc` 107/107, `FavoriteToggleCubit` 100 %, `city_weather_page.dart` 100 %.
5. Goldens: unchanged, none added.
6. Drift: `schemaVersion` still 1, migration test passes.
7. Greps (`Navigator.*`, domain imports, `kDebugMode`, cross-feature `data/` / `presentation/` imports, raw values, ` is [A-Z]`): nothing found except the `_isException` filter.
8. `flutter build apk --flavor dev ...`: built (63.4 MB).
9. Integration test: none in F4 (Phase 9).
10. Manual device check: **deferred** until F6 or F7 adds an entry point (Q7).

**Spec §15 checklist:** all items true except the manual device check (deferred) and the artboard comparison (not checked).

# Weather App (Flutter Demo) — Locked Tech Stack v1
 
Locked: 2026-11-30. Purpose: reference template for all future Flutter projects. Versions are pinned to the latest stable at setup time (`flutter pub add`).
 
## Core architecture decisions
- Clean Architecture, feature-first: `data / domain / presentation` per feature
- State management: BLoC + Cubit (Cubit for simple state, Bloc for event-driven flows)
- Use cases: strict, one use case class per action
- DI: get_it + injectable (injectable environments mapped to flavors)
- Flavors: native (Android productFlavors + iOS schemes/xcconfigs), dev and prod with separate bundle IDs, set up manually and documented in the spec
- Env/secrets: `--dart-define-from-file` (`env/*.json` gitignored, `env/example.json` committed)
- Error handling: native Dart 3 sealed `Result<T>` + sealed `Failure` hierarchy (no fpdart)
- API: OpenWeather free plan (current weather, 5-day/3-hour forecast, geocoding direct + reverse, air pollution)
- Network chain: Retrofit API client → RemoteDataSource (DioException → typed exceptions) → RepositoryImpl (exceptions → Failures)
- Caching: cache-then-network, ~10 min staleness, stored in Drift
- Routing: auto_route (typed routes, class-based guards)
- Models: freezed everywhere (DTOs, entities, Bloc states/events)
- Fonts bundled as assets; own SVG weather icon set mapped from condition codes
- Abstractions: `NetworkInfo` (connectivity), `CrashReporter` (Crashlytics), `LocationService` (geolocator)

## dependencies
| Area | Packages |
|---|---|
| State & DI | flutter_bloc, bloc, bloc_concurrency, stream_transform, get_it, injectable |
| Networking | dio, retrofit, dio_smart_retry, connectivity_plus |
| Models | freezed_annotation, json_annotation |
| Routing | auto_route |
| Storage | drift, drift_flutter, shared_preferences |
| Device | geolocator, package_info_plus (app version and build number for Settings → About; added 2026-12-04, F8) |
| UI & assets | flutter_svg, lottie, skeletonizer, flutter_native_splash |
| Localization | intl, flutter_localizations (SDK) |
| Logging & monitoring | talker_flutter, talker_dio_logger, talker_bloc_logger, firebase_core, firebase_crashlytics |
 
## dev_dependencies
| Area | Packages |
|---|---|
| Codegen | build_runner, freezed, json_serializable, retrofit_generator, injectable_generator, auto_route_generator, drift_dev, flutter_gen_runner |
| App assets | flutter_launcher_icons |
| Testing | flutter_test (SDK), integration_test (SDK), bloc_test, mocktail, http_mock_adapter, alchemist, shared_preferences_platform_interface (in-memory SharedPreferences fake; added 2026-12-02, Phase 3) |
| Lint | very_good_analysis |
 
## Global CLI tools
- very_good_cli: coverage threshold and optimized test runs in CI
- FlutterFire CLI: per-flavor Firebase config

## Explicitly not using (and why)
- go_router: chose auto_route
- equatable: freezed everywhere
- hive / isar: abandoned (hive_ce reserved for lighter future projects)
- hydrated_bloc: bypasses the data layer (conflicts with strict clean architecture)
- flutter_secure_storage: nothing secret to store in this app
- permission_handler: geolocator's permission API is enough
- flutter_flavorizr: flavors done manually
- envied / flutter_dotenv: using dart-define-from-file
- google_fonts: fonts bundled for offline use
- fpdart / dartz: native sealed Result
- GraphQL clients: future GraphQL projects will use ferry + gql_dio_link
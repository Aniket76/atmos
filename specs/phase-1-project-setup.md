# Phase 1 — Project setup

> Source: `project-overview.md` §15 phase 1, §2, §12, §13; `tech-stack.md`.
> Status: done 2026-12-01, awaiting review.

## Goal

Turn the default `flutter create` scaffold into the project skeleton every later phase builds on. That means two native flavors, env config, the locked package set, lints and the folder layout. When this phase is done, no feature code exists yet, but `flutter run --flavor dev|prod` works on Android and iOS and all quality gates pass.

## Decisions taken for this phase

| # | Decision | Why |
|---|---|---|
| P1.1 | **Firebase: wire the slots now and add the config files later.** Per-flavor folders, the iOS copy build phase and the Android Google Services / Crashlytics Gradle plugins are set up now. The Android plugins only apply once a `google-services.json` exists, and the iOS copy script only warns when the plist is missing. | The Firebase projects don't exist yet. Native flavor config may only be edited in Phase 1 (CLAUDE.md), so the wiring has to land now and must not block builds. |
| P1.2 | iOS plugins use **Swift Package Manager** (the scaffold already does), not CocoaPods. | It's already the project default, CocoaPods isn't installed, and Firebase supports SPM. |
| P1.3 | All locked packages from `tech-stack.md` are added now at their latest stable versions. `cupertino_icons` and `flutter_lints` are removed. | tech-stack.md: "pinned to the latest stable at setup time". Neither removed package is on the locked list: UI icons are Material `Icons.*_rounded`, and the lints are `very_good_analysis`. |
| P1.4 | Env keys: `OPENWEATHER_API_KEY` and `OPENWEATHER_BASE_URL`. `AppConfig` validates both at startup and fails fast with a clear message. Its `toString` never includes the key. | One place reads env values (`core/config/env.dart`). A missing key is a setup error, not a runtime surprise. |
| P1.5 | Flavor settings live in **xcconfigs** on iOS (`ios/Flutter/{dev,prod}.xcconfig`, included by `{Debug,Release,Profile}-{dev,prod}.xcconfig`) and in **flavor source sets** on Android (`src/{dev,prod}/res/values/strings.xml`). The default `Runner` scheme and the plain Debug/Release/Profile configs are replaced by `dev` / `prod`. | Matches §12. One file per flavor holds the bundle ID and display name. |
| P1.6 | Location permission strings (manifest + `Info.plist`) are **deferred to Phase 3** (LocationService). The `INTERNET` permission is added to the main Android manifest now. | Permissions belong to the service that needs them. INTERNET is needed by every release build and is otherwise only present in the debug/profile manifests. |
| P1.7 | Asset folders are created but **not declared** in `pubspec.yaml` until real files land (fonts and icons in Phase 2). | Flutter errors on declared asset folders that are empty. |

## Deliverables

### Native flavors
- [x] Android `productFlavors` (`flavor` dimension): `dev` (`applicationIdSuffix ".dev"`) and `prod`
- [x] Android app label per flavor: "Weather Dev" / "Weather" via `src/{dev,prod}/res/values/strings.xml`
- [x] Android Google Services and Crashlytics Gradle plugins declared in `settings.gradle.kts`, applied conditionally in `app/build.gradle.kts`
- [x] `INTERNET` permission in `src/main/AndroidManifest.xml`
- [x] iOS build configurations `Debug-dev`, `Release-dev`, `Profile-dev`, `Debug-prod`, `Release-prod`, `Profile-prod` (project, Runner and RunnerTests)
- [x] iOS xcconfigs that set `PRODUCT_BUNDLE_IDENTIFIER`, `APP_DISPLAY_NAME` and `APP_FLAVOR` for each flavor; `Info.plist` uses `$(APP_DISPLAY_NAME)`
- [x] iOS shared schemes `dev` and `prod`; `Runner` scheme removed
- [x] iOS "Copy GoogleService-Info.plist" build phase reading `ios/config/$(APP_FLAVOR)/`
- [x] Firebase config slots: `android/app/src/{dev,prod}/`, `ios/config/{dev,prod}/`

### Dart / config
- [x] `pubspec.yaml`: locked dependencies and dev_dependencies, description updated
- [x] `analysis_options.yaml`: `very_good_analysis`; generated files excluded
- [x] `env/example.json` (committed), `env/dev.json` and `env/prod.json` (gitignored, placeholder key)
- [x] `lib/core/config/flavor.dart`, `env.dart`, `app_config.dart`
- [x] `lib/main_dev.dart`, `lib/main_prod.dart`, `lib/bootstrap.dart` (minimal: binding, config, `runApp`)
- [x] `lib/app/app.dart` (placeholder `MaterialApp`; theme, l10n and router come in Phases 2 and 4)
- [x] `lib/main.dart` and the counter test removed
- [x] `.vscode/launch.json` with dev and prod run configurations

### Skeleton
- [x] Folder tree from §13 (`lib/app`, `lib/core/*`, `lib/features/*`, `assets/*`, `test/fixtures`, `test/goldens`, `integration_test/`) with `.gitkeep` placeholders

### Tests
- [x] `test/core/config/flavor_test.dart`
- [x] `test/core/config/app_config_test.dart`: validation, failure messages, key redaction
- [x] `test/app/app_test.dart`: smoke test

### Docs
- [x] README "Getting started" updated with flavor run commands and the env setup step

## Out of scope (later phases)
DI, Talker, crash reporter, `Firebase.initializeApp`, theme, fonts, l10n (Phase 2) · Drift, preferences, connectivity, location permissions (Phase 3) · router (Phase 4) · app icons, DEV icon badge, native splash (Phase 8) · CI workflow (Phase 9) · release signing.

## Manual follow-ups for the owner
1. Put a real key in `env/dev.json` and `env/prod.json`.
2. When the Firebase projects exist: install the FlutterFire CLI and run `flutterfire configure` for each flavor. Write the files to `android/app/src/<flavor>/google-services.json` and `ios/config/<flavor>/GoogleService-Info.plist`. Accept the Crashlytics dSYM upload build phase it offers.
3. Add `$HOME/.pub-cache/bin` to `PATH` so `very_good` runs directly.

## Done when
- [x] `dart format --set-exit-if-changed lib test integration_test` passes
- [x] `flutter analyze` reports zero issues
- [x] `very_good test --coverage --min-coverage 80` passes
- [x] `flutter build apk --debug --flavor dev -t lib/main_dev.dart` and the `prod` equivalent succeed
- [x] `flutter build ios --debug --no-codesign --flavor dev -t lib/main_dev.dart` and the `prod` equivalent succeed

# Atmos (weather_app)

A production-grade Flutter weather app built on the [OpenWeather](https://openweathermap.org/api) free APIs. It doubles as a **reference template for future Flutter projects**: each feature exists to demonstrate a reusable pattern.

> **Status:** Phase 1 (project setup) done. Phase 2 slice A (Atmos design foundation: tokens, bundled fonts, light/dark theme, weather icons) done. No features yet. Features below are the v1 plan. Progress per phase is tracked in [`specs/`](specs/).

## Planned features

- Current weather, hourly strip, 5-day forecast, details grid and air quality
- Location-based home weather, with onboarding and permission handling
- Debounced city search with recent searches
- Favorites (max 10) and a per-day forecast detail screen
- Offline-first: cache first, then network (stale after 10 minutes)
- Light/dark themes, English and Hindi, unit switching (metric/imperial) without refetching
- `dev` and `prod` flavors, crash reporting, full test pyramid

**Scope (v1):** Android and iOS only. No accounts, backend, push notifications, widgets, maps or alerts.

## Tech stack

Clean Architecture (feature-first: `data / domain / presentation`), BLoC/Cubit, get_it + injectable, Dio + Retrofit, Drift, auto_route, freezed. The full locked list and the "not using" list are in [`.claude/docs/tech-stack.md`](.claude/docs/tech-stack.md).

## Documentation

| File | Contents |
|---|---|
| [`.claude/docs/project-overview.md`](.claude/docs/project-overview.md) | Features, screens, flows, decisions, data layer, flavors, folder structure, build phases |
| [`.claude/docs/tech-stack.md`](.claude/docs/tech-stack.md) | Locked packages and tooling |
| [`.claude/docs/DESIGN.md`](.claude/docs/DESIGN.md) | Atmos design system: tokens, components, screen states, accessibility |
| [`specs/`](specs/) | Per-phase build specs |
| [`CLAUDE.md`](CLAUDE.md) | Guidance for Claude Code working in this repo |

## Getting started

Requires Flutter with Dart SDK `^3.13.5`.

1. Copy `env/example.json` to `env/dev.json` and `env/prod.json` and set your `OPENWEATHER_API_KEY`. The real env files are gitignored; never commit an API key. The app refuses to start if a key is missing.
2. Install the test runner once: `dart pub global activate very_good_cli` (and add `$HOME/.pub-cache/bin` to `PATH`).
3. Run a flavor. There is no plain `lib/main.dart`; always pass the flavor, entry point and env file:

```bash
flutter pub get
flutter run --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json
flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
```

VS Code users can pick **dev** or **prod** from the Run and Debug menu (`.vscode/launch.json`).

Quality gates (same order as CI):

```bash
dart format --set-exit-if-changed lib test integration_test
flutter analyze
very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random
```

### Flavors

| | dev | prod |
|---|---|---|
| App name | Weather Dev | Weather |
| Android ID | `com.aniketvishal.weather_app.dev` | `com.aniketvishal.weather_app` |
| iOS bundle ID | `com.aniketvishal.weatherApp.dev` | `com.aniketvishal.weatherApp` |
| iOS scheme / configs | `dev` / `Debug-dev`, `Release-dev`, `Profile-dev` | `prod` / `Debug-prod`, `Release-prod`, `Profile-prod` |

Android flavor resources live in `android/app/src/<flavor>/`. iOS flavor settings live in `ios/Flutter/<flavor>.xcconfig`.

### Firebase (Crashlytics)

The per-flavor slots are wired but empty until the Firebase projects exist. Builds work without them. To connect Firebase, install the FlutterFire CLI and run `flutterfire configure` once per flavor. Write the output to:

- `android/app/src/<flavor>/google-services.json` (the Gradle plugins switch on automatically once a file is present)
- `ios/config/<flavor>/GoogleService-Info.plist` (copied into the app by the "Copy GoogleService-Info.plist" build phase)

## App identity

| | |
|---|---|
| Dart package | `weather_app` |
| Android ID | `com.aniketvishal.weather_app` |
| iOS bundle ID | `com.aniketvishal.weatherApp` |

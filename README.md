# Atmos (weather_app)

A production-grade Flutter weather app built on the [OpenWeather](https://openweathermap.org/api) free APIs. It doubles as a **reference template for future Flutter projects**: each feature exists to demonstrate a reusable pattern.

> **Status:** planning/scaffold stage. The project docs are written, but `lib/main.dart` is still the default Flutter template. Features below are the v1 plan, not what is implemented today.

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

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Once flavors and env config are set up (see the build phases in the overview), run with:

```bash
flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
```

Copy `env/example.json` to `env/dev.json` and `env/prod.json` and add your `OPENWEATHER_API_KEY`. The real env files are gitignored; never commit an API key.

## App identity

| | |
|---|---|
| Dart package | `weather_app` |
| Android ID | `com.aniketvishal.weather_app` |
| iOS bundle ID | `com.aniketvishal.weatherApp` |

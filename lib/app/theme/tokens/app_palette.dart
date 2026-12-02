import 'dart:ui';

/// Raw Atmos colour values (DESIGN.md §3.1–3.3, `tokens.json` on the canvas).
///
/// Only `lib/app/theme/` reads this. Widgets get colours from
/// `Theme.of(context).colorScheme`, `context.colors`, `context.conditions` and
/// `context.aqi`, so a token can change here without touching any widget.
abstract final class AppPalette {
  // Base (chrome), light.
  /// `bg`, light.
  static const bgLight = Color(0xFFF4F6F8);

  /// `surface`, light.
  static const surfaceLight = Color(0xFFFFFFFF);

  /// `surface-2`, light.
  static const surface2Light = Color(0xFFEBEEF2);

  /// `surface-3`, light.
  static const surface3Light = Color(0xFFDDE3E9);

  /// `border`, light.
  static const borderLight = Color(0xFFD5DBE2);

  /// `border-strong`, light.
  static const borderStrongLight = Color(0xFF7A8794);

  /// `ink`, light.
  static const inkLight = Color(0xFF0F1A24);

  /// `ink-muted`, light.
  static const inkMutedLight = Color(0xFF4F5D6B);

  /// `ink-faint`, light.
  static const inkFaintLight = Color(0xFF5F6C79);

  /// `primary`, light.
  static const primaryLight = Color(0xFF1F5F8B);

  /// `on-primary`, light.
  static const onPrimaryLight = Color(0xFFFFFFFF);

  /// `primary-container`, light.
  static const primaryContainerLight = Color(0xFFD6E8F5);

  /// `on-primary-container`, light.
  static const onPrimaryContainerLight = Color(0xFF0B3550);

  /// `sun`, light.
  static const sunLight = Color(0xFFF2A93B);

  /// `rain`, light.
  static const rainLight = Color(0xFF26699F);

  /// `success`, light.
  static const successLight = Color(0xFF2E7D4F);

  /// `warning`, light.
  static const warningLight = Color(0xFF9A5B00);

  /// `danger`, light.
  static const dangerLight = Color(0xFFB3261E);

  /// `on-danger`, light.
  static const onDangerLight = Color(0xFFFFFFFF);

  /// `offline`, light.
  static const offlineLight = Color(0xFF33414E);

  /// `on-offline`, light.
  static const onOfflineLight = Color(0xFFFFFFFF);

  /// `#0F1A24` at 48 % alpha.
  static const scrimLight = Color(0x7A0F1A24);

  // Base (chrome), dark.
  /// `bg`, dark.
  static const bgDark = Color(0xFF0B131B);

  /// `surface`, dark.
  static const surfaceDark = Color(0xFF131E28);

  /// `surface-2`, dark.
  static const surface2Dark = Color(0xFF1C2935);

  /// `surface-3`, dark.
  static const surface3Dark = Color(0xFF25343F);

  /// `border`, dark.
  static const borderDark = Color(0xFF2A3946);

  /// `border-strong`, dark.
  static const borderStrongDark = Color(0xFF5B6B79);

  /// `ink`, dark.
  static const inkDark = Color(0xFFEAF0F5);

  /// `ink-muted`, dark.
  static const inkMutedDark = Color(0xFF9AAAB8);

  /// `ink-faint`, dark.
  static const inkFaintDark = Color(0xFF8494A1);

  /// `primary`, dark.
  static const primaryDark = Color(0xFF7CC0EC);

  /// `on-primary`, dark.
  static const onPrimaryDark = Color(0xFF08202F);

  /// `primary-container`, dark.
  static const primaryContainerDark = Color(0xFF163A52);

  /// `on-primary-container`, dark.
  static const onPrimaryContainerDark = Color(0xFFD6E8F5);

  /// `sun`, dark.
  static const sunDark = Color(0xFFF5B955);

  /// `rain`, dark.
  static const rainDark = Color(0xFF7CC0EC);

  /// `success`, dark.
  static const successDark = Color(0xFF6FCF97);

  /// `warning`, dark.
  static const warningDark = Color(0xFFF2B45A);

  /// `danger`, dark.
  static const dangerDark = Color(0xFFF2938C);

  /// `on-danger`, dark.
  static const onDangerDark = Color(0xFF3B0907);

  /// `offline`, dark.
  static const offlineDark = Color(0xFF2A3946);

  /// `on-offline`, dark.
  static const onOfflineDark = Color(0xFFEAF0F5);

  /// `#000000` at 60 % alpha.
  static const scrimDark = Color(0x99000000);

  // Same in both themes.
  /// `dev-ribbon`, both themes.
  static const devRibbon = Color(0xFFB3261E);

  /// Text on `dev-ribbon`, both themes.
  static const onDevRibbon = Color(0xFFFFFFFF);

  // Condition hero tints (§3.2): container / on-container.
  /// `cond-clear-day`, light.
  static const clearDayLight = Color(0xFFFFE7A8);

  /// `cond-clear-day-on`, light.
  static const onClearDayLight = Color(0xFF2B2006);

  /// `cond-clear-day`, dark.
  static const clearDayDark = Color(0xFF3A2E10);

  /// `cond-clear-day-on`, dark.
  static const onClearDayDark = Color(0xFFFFE7A8);

  /// `cond-clear-night`, light.
  static const clearNightLight = Color(0xFFDCE1F2);

  /// `cond-clear-night-on`, light.
  static const onClearNightLight = Color(0xFF141B33);

  /// `cond-clear-night`, dark.
  static const clearNightDark = Color(0xFF1A2140);

  /// `cond-clear-night-on`, dark.
  static const onClearNightDark = Color(0xFFDCE1F2);

  /// `cond-clouds`, light.
  static const cloudsLight = Color(0xFFDCE3EA);

  /// `cond-clouds-on`, light.
  static const onCloudsLight = Color(0xFF16212B);

  /// `cond-clouds`, dark.
  static const cloudsDark = Color(0xFF24303B);

  /// `cond-clouds-on`, dark.
  static const onCloudsDark = Color(0xFFDCE3EA);

  /// `cond-rain`, light.
  static const rainTintLight = Color(0xFFCFE3F0);

  /// `cond-rain-on`, light.
  static const onRainTintLight = Color(0xFF0C2638);

  /// `cond-rain`, dark.
  static const rainTintDark = Color(0xFF102A3D);

  /// `cond-rain-on`, dark.
  static const onRainTintDark = Color(0xFFCFE3F0);

  /// `cond-drizzle`, light.
  static const drizzleLight = Color(0xFFD7EAEE);

  /// `cond-drizzle-on`, light.
  static const onDrizzleLight = Color(0xFF0F2A30);

  /// `cond-drizzle`, dark.
  static const drizzleDark = Color(0xFF13303A);

  /// `cond-drizzle-on`, dark.
  static const onDrizzleDark = Color(0xFFD7EAEE);

  /// `cond-thunder`, light.
  static const thunderLight = Color(0xFFD9D4EC);

  /// `cond-thunder-on`, light.
  static const onThunderLight = Color(0xFF1E1838);

  /// `cond-thunder`, dark.
  static const thunderDark = Color(0xFF221D38);

  /// `cond-thunder-on`, dark.
  static const onThunderDark = Color(0xFFD9D4EC);

  /// `cond-snow`, light.
  static const snowLight = Color(0xFFE8F3FA);

  /// `cond-snow-on`, light.
  static const onSnowLight = Color(0xFF12263A);

  /// `cond-snow`, dark.
  static const snowDark = Color(0xFF1E2A33);

  /// `cond-snow-on`, dark.
  static const onSnowDark = Color(0xFFE8F3FA);

  /// `cond-atmosphere`, light.
  static const atmosphereLight = Color(0xFFE4E1DA);

  /// `cond-atmosphere-on`, light.
  static const onAtmosphereLight = Color(0xFF26231C);

  /// `cond-atmosphere`, dark.
  static const atmosphereDark = Color(0xFF2B2A26);

  /// `cond-atmosphere-on`, dark.
  static const onAtmosphereDark = Color(0xFFE4E1DA);

  // Air quality (§3.3). Text on AQI 1–4 is always dark ink, on AQI 5 white,
  // in both themes.
  /// `aqi-1`, light.
  static const aqi1Light = Color(0xFFBEE8C6);

  /// `aqi-2`, light.
  static const aqi2Light = Color(0xFFD8DE7A);

  /// `aqi-3`, light.
  static const aqi3Light = Color(0xFFF2B648);

  /// `aqi-4`, light.
  static const aqi4Light = Color(0xFFE0702B);

  /// `aqi-5`, light.
  static const aqi5Light = Color(0xFF9E2A44);

  /// `aqi-1`, dark.
  static const aqi1Dark = Color(0xFFA6DDB2);

  /// `aqi-2`, dark.
  static const aqi2Dark = Color(0xFFC8D45C);

  /// `aqi-3`, dark.
  static const aqi3Dark = Color(0xFFEBA83A);

  /// `aqi-4`, dark.
  static const aqi4Dark = Color(0xFFD2662A);

  /// `aqi-5`, dark.
  static const aqi5Dark = Color(0xFFA8405A);

  /// Text on AQI 1–4, both themes.
  static const onAqiLight = Color(0xFF0F1A24);

  /// Text on AQI 5, both themes.
  static const onAqiDark = Color(0xFFFFFFFF);

  // Shadow colours (§3.7).
  /// `shadow-float colour` (12 % alpha), light.
  static const shadowFloatLight = Color(0x1F0F1A24);

  /// `shadow-float colour` (40 % alpha), dark.
  static const shadowFloatDark = Color(0x66000000);

  /// `shadow-sheet colour` (10 % alpha), light.
  static const shadowSheetLight = Color(0x1A0F1A24);

  /// `shadow-sheet colour` (50 % alpha), dark.
  static const shadowSheetDark = Color(0x80000000);
}

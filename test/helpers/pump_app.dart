import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/l10n/l10n.dart';

/// A valid config for [flavor], with a fake key.
AppConfig testConfig([Flavor flavor = Flavor.dev]) => AppConfig.create(
  flavor: flavor,
  openWeatherApiKey: 'test-key',
  openWeatherBaseUrl: 'https://api.example.com',
);

/// Pumps widgets the way `App` hosts them: the Atmos theme, the generated
/// strings and the `AppConfig` provider.
extension PumpApp on WidgetTester {
  /// Pumps [widget] as the body of a `Scaffold`.
  ///
  /// [textScale] and [disableAnimations] override the platform settings, for
  /// large-text and reduce-motion tests.
  Future<void> pumpApp(
    Widget widget, {
    ThemeData? theme,
    Locale locale = const Locale('en'),
    Flavor flavor = Flavor.dev,
    double textScale = 1,
    bool disableAnimations = false,
  }) {
    return pumpWidget(
      RepositoryProvider<AppConfig>.value(
        value: testConfig(flavor),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme ?? AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: disableAnimations,
            ),
            child: child!,
          ),
          home: Scaffold(body: widget),
        ),
      ),
    );
  }
}

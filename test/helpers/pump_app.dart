import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/view/offline_banner_host.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/app_info.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_cubit.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_state.dart';

import 'connectivity_helper.dart';

/// A valid config for [flavor], with a fake key.
AppConfig testConfig([Flavor flavor = Flavor.dev]) => AppConfig.create(
  flavor: flavor,
  openWeatherApiKey: 'test-key',
  openWeatherBaseUrl: 'https://api.example.com',
);

/// The version Settings → About shows in tests.
const testAppInfo = AppInfo(version: '1.0.0', buildNumber: '1');

/// Pumps widgets the way `App` hosts them: the Atmos theme, the generated
/// strings and the `AppConfig` and `AppInfo` providers.
extension PumpApp on WidgetTester {
  /// Pumps [widget] as the body of a `Scaffold`.
  ///
  /// [textScale] and [disableAnimations] override the platform settings, for
  /// large-text and reduce-motion tests. A non-null [connectivity] also hosts
  /// the app-wide offline strip, in that state, above the page.
  Future<void> pumpApp(
    Widget widget, {
    ThemeData? theme,
    Locale locale = const Locale('en'),
    Flavor flavor = Flavor.dev,
    double textScale = 1,
    bool disableAnimations = false,
    ConnectivityState? connectivity,
  }) {
    return pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<AppConfig>.value(value: testConfig(flavor)),
          RepositoryProvider<AppInfo>.value(value: testAppInfo),
        ],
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
            child: connectivity == null
                ? child!
                : BlocProvider<ConnectivityCubit>.value(
                    value: connectivityCubitWith(connectivity),
                    child: OfflineBannerHost(child: child!),
                  ),
          ),
          home: Scaffold(body: widget),
        ),
      ),
    );
  }
}

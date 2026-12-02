import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/l10n/l10n.dart';

import 'pump_app.dart';

/// The device sizes in DESIGN.md §9.
abstract final class GoldenDevice {
  /// iPhone 14/15, the canvas phone frame.
  static const Size phone = Size(390, 844);

  /// 11" tablet, landscape.
  static const Size tablet = Size(1194, 834);
}

/// One golden scenario: a device-sized app with its own navigator, so a sheet
/// or dialog opens inside the frame instead of over the whole golden image.
class GoldenFrame extends StatelessWidget {
  /// Creates a frame of [size] showing [child] as the home route.
  const new({
    required this.theme,
    required this.size,
    required this.child,
    this.flavor = Flavor.dev,
    this.textScale = 1,
    super.key,
  });

  /// The Atmos light or dark theme.
  final ThemeData theme;

  /// The device size.
  final Size size;

  /// The home route.
  final Widget child;

  /// The flavor, for widgets that read `AppConfig`.
  final Flavor flavor;

  /// The text scale.
  final double textScale;

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: size,
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: RepositoryProvider<AppConfig>.value(
          value: testConfig(flavor),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: child,
          ),
        ),
      ),
    );
  }
}

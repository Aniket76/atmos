import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/l10n/l10n.dart';

/// The red "DEV" corner ribbon around the whole app in the dev flavor
/// (DESIGN.md §5.1). In prod it returns [child] untouched.
///
/// Gated on [Flavor], never on `kDebugMode`, so a dev release build still
/// shows it. `App` puts it in `MaterialApp.builder`, above every route.
class FlavorBanner extends StatelessWidget {
  /// Wraps [child] for [flavor].
  const new({required this.flavor, required this.child, super.key});

  /// The running flavor.
  final Flavor flavor;

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return switch (flavor) {
      Flavor.prod => child,
      Flavor.dev => Banner(
        location: BannerLocation.topEnd,
        message: context.l10n.devRibbon,
        color: context.colors.devRibbon,
        textStyle: context.text.labelSmall!.copyWith(
          color: context.colors.onDevRibbon,
        ),
        child: child,
      ),
    };
  }
}

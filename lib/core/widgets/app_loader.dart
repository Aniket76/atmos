import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/core/l10n/l10n.dart';

/// The loading state of a data view: the real layout, filled with placeholder
/// data, drawn as Atmos skeleton bones (DESIGN.md §5.1). Never a lone spinner.
///
/// The caller passes the placeholder content as [child], for example a
/// `WeatherView` built from `WeatherBundle.placeholder()`. Keep the same
/// [AppLoader] in the tree and flip [enabled] when the data arrives, so the
/// content doesn't rebuild from scratch.
class AppLoader extends StatelessWidget {
  /// Creates a loader around [child].
  const new({required this.child, this.enabled = true, super.key});

  /// The layout to draw as bones while [enabled], and as itself otherwise.
  final Widget child;

  /// Whether to show the skeleton.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Bones are `surface-2`; the shimmer highlight is `surface-3`. With
    // reduce motion on, the bones stay still.
    final effect = MediaQuery.disableAnimationsOf(context)
        ? SolidColorEffect(color: scheme.surfaceContainer)
        : ShimmerEffect(
            baseColor: scheme.surfaceContainer,
            highlightColor: scheme.surfaceContainerHigh,
          );

    // While loading, a screen reader hears "Loading" rather than the
    // placeholder values. The tree keeps its shape when [enabled] flips.
    return Semantics(
      container: enabled,
      label: enabled ? context.l10n.loading : null,
      child: ExcludeSemantics(
        excluding: enabled,
        child: Skeletonizer(
          enabled: enabled,
          effect: effect,
          textBoneBorderRadius: const TextBoneBorderRadius(AppRadius.borderSm),
          child: child,
        ),
      ),
    );
  }
}

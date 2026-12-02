import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';

/// The full-width "You're offline" strip under the status bar
/// (DESIGN.md §5.1).
///
/// Keep it in the tree and drive [visible] from connectivity: it slides down
/// when the device goes offline and back up when it reconnects. Each time it
/// appears, screen readers hear it once.
class OfflineBanner extends StatefulWidget {
  /// Creates the banner.
  const new({required this.visible, super.key});

  /// Minimum height of the strip; it grows with the text scale.
  static const double minHeight = 36;

  /// Size of the cloud-off icon.
  static const double iconSize = 18;

  /// Whether the device is offline.
  final bool visible;

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  bool _checkedInitialState = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The first point where the strings and the view can be read. Later
    // dependency changes (theme, locale) must not repeat the announcement.
    if (_checkedInitialState) return;
    _checkedInitialState = true;
    if (widget.visible) _announce();
  }

  @override
  void didUpdateWidget(OfflineBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible && !oldWidget.visible) _announce();
  }

  void _announce() {
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        context.l10n.offlineBanner,
        Directionality.of(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Revealed from the top edge, so it reads as sliding down.
    return ClipRect(
      child: AnimatedAlign(
        alignment: Alignment.bottomCenter,
        heightFactor: widget.visible ? 1 : 0,
        duration: AppDurations.resolve(context, AppDurations.base),
        curve: AppDurations.baseCurve,
        child: ExcludeSemantics(
          excluding: !widget.visible,
          child: const _OfflineStrip(),
        ),
      ),
    );
  }
}

class _OfflineStrip extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ColoredBox(
      color: colors.offline,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: double.infinity,
          minHeight: OfflineBanner.minHeight,
        ),
        child: Center(
          heightFactor: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s1,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  size: OfflineBanner.iconSize,
                  color: colors.onOffline,
                ),
                const SizedBox(width: AppSpacing.s2),
                Flexible(
                  child: Text(
                    context.l10n.offlineBanner,
                    style: context.text.bodySmall?.copyWith(
                      color: colors.onOffline,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

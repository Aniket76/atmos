import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';

/// The card shown above the recents after a search fails offline.
///
/// A live region, so a screen reader announces it when it appears. Phase 8's
/// app-wide offline strip is separate.
class SearchOfflineNotice extends StatelessWidget {
  /// Creates the notice.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s4,
          AppSpacing.s2,
          AppSpacing.s4,
          0,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: AppRadius.borderMd,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s3,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.cloud_off_rounded, color: scheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.searchOfflineTitle,
                        style: context.text.labelLarge?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      Text(
                        l10n.searchOfflineBody,
                        style: context.text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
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

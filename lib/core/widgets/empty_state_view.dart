import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/widgets/app_button.dart';

/// A button in an [EmptyStateView]: its label and what it does.
typedef StateViewAction = ({String label, VoidCallback onPressed});

/// A designed "nothing to show" state (DESIGN.md §5.1): an icon in a
/// `surface-2` circle, a title, a body and up to two actions, centred.
///
/// `AppErrorView` uses the same layout. The view scrolls when the text is
/// scaled up, so it never overflows.
class EmptyStateView extends StatelessWidget {
  /// Creates an empty state.
  const new({
    required this.icon,
    required this.title,
    required this.body,
    this.primaryAction,
    this.secondaryAction,
    this.hint,
    this.isPrimaryLoading = false,
    super.key,
  });

  /// Diameter of the circle behind [icon].
  static const double iconWellSize = 120;

  /// Size of [icon].
  static const double iconSize = 56;

  /// The text column never gets wider than this, so lines stay readable on
  /// tablets.
  static const double maxContentWidth = 320;

  /// The illustration. Decorative: the title says what happened.
  final IconData icon;

  /// What is going on, in one short sentence with no full stop.
  final String title;

  /// What the user can do about it.
  final String body;

  /// The main action, drawn as a primary button.
  final StateViewAction? primaryAction;

  /// The alternative action, drawn as a secondary button under the primary.
  final StateViewAction? secondaryAction;

  /// Small print under the body. `AppErrorView` uses it for dev hints.
  final String? hint;

  /// Shows the primary button's loading state, for example while the
  /// permission dialog is open.
  final bool isPrimaryLoading;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final primary = primaryAction;
    final secondary = secondaryAction;
    final hintText = hint;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s6),
        child: ConstrainedBox(
          // Fill the viewport so the content is centred when it fits; in an
          // unbounded parent, just take the content's height.
          constraints: BoxConstraints(
            minHeight: constraints.hasBoundedHeight
                ? constraints.maxHeight - AppSpacing.s6 * 2
                : 0,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _IconWell(icon: icon),
                  const SizedBox(height: AppSpacing.s4),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: context.text.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    body,
                    style: context.text.bodyMedium?.copyWith(color: muted),
                    textAlign: TextAlign.center,
                  ),
                  if (hintText != null) ...[
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      hintText,
                      style: context.text.bodySmall?.copyWith(color: muted),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (primary != null) ...[
                    const SizedBox(height: AppSpacing.s6),
                    AppButton.primary(
                      label: primary.label,
                      onPressed: primary.onPressed,
                      isLoading: isPrimaryLoading,
                      expanded: true,
                    ),
                  ],
                  if (secondary != null) ...[
                    const SizedBox(height: AppSpacing.s3),
                    AppButton.secondary(
                      label: secondary.label,
                      onPressed: secondary.onPressed,
                      expanded: true,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IconWell extends StatelessWidget {
  const new({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: EmptyStateView.iconWellSize,
      height: EmptyStateView.iconWellSize,
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        size: EmptyStateView.iconSize,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}

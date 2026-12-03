import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';

/// A small `overline` heading above a section, with an optional trailing
/// text action such as "Clear all" (DESIGN.md §5.1).
class SectionHeader extends StatelessWidget {
  /// Creates a header. Pass [actionLabel] and [onAction] together, or
  /// neither.
  const new({required this.title, this.actionLabel, this.onAction, super.key})
    : assert(
        (actionLabel == null) == (onAction == null),
        'actionLabel and onAction go together',
      );

  /// The heading, in sentence case as written in the ARB file.
  final String title;

  /// Label of the trailing action.
  final String? actionLabel;

  /// Called when the trailing action is tapped.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    final action = onAction;
    // The overline is uppercase in English only (DESIGN.md §3.4); Devanagari
    // has no case, and other scripts shouldn't be forced into one.
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s1,
        0,
        AppSpacing.s1,
        AppSpacing.s2,
      ),
      child: Row(
        // Both children are Flexible, not Expanded: each takes only the width
        // it needs, so the action stays at the trailing edge, and at large text
        // they share the row instead of overflowing.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            // Screen readers get the sentence-case title: some spell out
            // words in capitals letter by letter.
            child: Semantics(
              header: true,
              label: title,
              child: ExcludeSemantics(
                child: Text(
                  isEnglish ? title.toUpperCase() : title,
                  style: context.text.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
          if (label != null && action != null)
            Flexible(
              child: TextButton(onPressed: action, child: Text(label)),
            ),
        ],
      ),
    );
  }
}

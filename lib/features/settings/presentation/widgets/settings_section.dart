import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/section_header.dart';

/// A Settings group (DESIGN.md §5.5): a `SectionHeader`, optionally with a
/// badge such as the dev-only `DEV` chip, over a card of `SettingsTile`s with
/// inset dividers.
class SettingsSection extends StatelessWidget {
  /// Creates a group.
  const new({
    required this.title,
    required this.children,
    this.badge,
    super.key,
  });

  /// DESIGN.md §5.5: dividers are inset 56, so they start under the label
  /// rather than under the icon well.
  static const double dividerIndent = 56;

  /// The header, in sentence case as written in the ARB file.
  final String title;

  /// The tiles, top to bottom.
  final List<Widget> children;

  /// A short chip next to the header, or null for none.
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Header(title: title, badge: badge),
        Card(
          child: Column(
            children: [
              for (final (i, tile) in children.indexed) ...[
                if (i > 0) const Divider(indent: dividerIndent, height: 1),
                tile,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const new({required this.title, required this.badge});

  final String title;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final badge = this.badge;
    if (badge == null) return SectionHeader(title: title);
    // One node, "Developer, DEV", so the chip isn't read apart from its header.
    return Semantics(
      header: true,
      label: context.l10n.settingsValueSemanticLabel(
        label: title,
        value: badge,
      ),
      excludeSemantics: true,
      child: Row(
        children: [
          Flexible(child: SectionHeader(title: title)),
          const SizedBox(width: AppSpacing.s2),
          _Badge(text: badge),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const new({required this.text});

  // Canvas: a 1 dp vertical inset keeps the chip on the overline's line
  // height.
  static const double _verticalPadding = 1;

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      // Lines the chip up with the header text, which has 8 dp below it.
      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.devRibbon,
          borderRadius: AppRadius.borderFull,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s2,
            vertical: _verticalPadding,
          ),
          child: Text(
            text,
            style: context.text.labelSmall?.copyWith(color: colors.onDevRibbon),
          ),
        ),
      ),
    );
  }
}

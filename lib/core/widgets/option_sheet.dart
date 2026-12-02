import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/widgets/option_sheet_item.dart';

/// Opens an [OptionSheet] and completes with the picked value, or null if
/// the sheet was dismissed without a pick.
Future<T?> showOptionSheet<T>(
  BuildContext context, {
  required String title,
  required List<OptionSheetItem<T>> options,
  required T? selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    // Lets the sheet grow past half the screen at large text scales.
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        OptionSheet<T>(title: title, options: options, selected: selected),
  );
}

/// A modal bottom sheet for picking one value: units, theme, language
/// (DESIGN.md §5.1).
///
/// Shape, colour, scrim and drag handle come from the bottom-sheet theme.
/// There is no confirm button: a tap selects the row, and the sheet closes
/// with that value after `motion-fast`, so the radio change is visible first.
/// Open it with [showOptionSheet].
class OptionSheet<T> extends StatefulWidget {
  /// Creates the sheet's content.
  const new({
    required this.title,
    required this.options,
    required this.selected,
    super.key,
  });

  /// The sheet title, for example "Theme".
  final String title;

  /// The choices, in display order.
  final List<OptionSheetItem<T>> options;

  /// The current value, shown selected. Null selects nothing.
  final T? selected;

  @override
  State<OptionSheet<T>> createState() => _OptionSheetState<T>();
}

class _OptionSheetState<T> extends State<OptionSheet<T>> {
  late T? _selected = widget.selected;
  bool _closing = false;

  Future<void> _select(T? value) async {
    if (value == null || _closing) return;
    setState(() {
      _selected = value;
      _closing = true;
    });
    await Future<void>.delayed(
      AppDurations.resolve(context, AppDurations.fast),
    );
    if (!mounted) return;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final subtitleStyle = context.text.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    const rowPadding = EdgeInsets.symmetric(horizontal: AppSpacing.s6);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s6,
                0,
                AppSpacing.s6,
                AppSpacing.s2,
              ),
              child: Semantics(
                header: true,
                child: Text(widget.title, style: context.text.titleLarge),
              ),
            ),
            RadioGroup<T>(
              groupValue: _selected,
              onChanged: _select,
              child: Column(
                children: [
                  for (final option in widget.options)
                    RadioListTile<T>(
                      value: option.value,
                      contentPadding: rowPadding,
                      title: Text(option.label),
                      subtitle: switch (option.subtitle) {
                        final String subtitle => Text(
                          subtitle,
                          style: subtitleStyle,
                        ),
                        null => null,
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

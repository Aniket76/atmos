import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/app_icon_button.dart';

/// The search row: back button and a pill text field (DESIGN.md §5.3).
///
/// The page owns the [controller] and [focusNode]. Routing stays out of here:
/// [onBack] is a callback.
class CitySearchField extends StatelessWidget {
  /// Creates the row.
  const new({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
    required this.onBack,
    super.key,
  });

  /// The field never gets shorter than a tap target.
  static const double minHeight = 48;

  /// The row's height in the artboards.
  static const double rowMinHeight = 64;

  /// Holds the typed text.
  final TextEditingController controller;

  /// Focus of the field; the page requests it again after Clear.
  final FocusNode focusNode;

  /// Called with the text on every change.
  final ValueChanged<String> onChanged;

  /// Called by the clear (x) button.
  final VoidCallback onClear;

  /// Called by the back button.
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: rowMinHeight),
      child: Row(
        children: [
          BackButton(onPressed: onBack),
          const SizedBox(width: AppSpacing.s1),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: minHeight),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                autofocus: true,
                textInputAction: TextInputAction.search,
                keyboardType: TextInputType.text,
                autocorrect: false,
                textCapitalization: TextCapitalization.words,
                onChanged: onChanged,
                // Search runs as you type; the key only hides the keyboard.
                onSubmitted: (_) => focusNode.unfocus(),
                decoration: InputDecoration(
                  hintText: context.l10n.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _ClearButton(
                    controller: controller,
                    onClear: onClear,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s4),
        ],
      ),
    );
  }
}

class _ClearButton extends StatelessWidget {
  const new({required this.controller, required this.onClear});

  final TextEditingController controller;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => value.text.isEmpty
          ? const SizedBox.shrink()
          : AppIconButton(
              icon: Icons.close_rounded,
              tooltip: context.l10n.clearSearch,
              onPressed: onClear,
            ),
    );
  }
}

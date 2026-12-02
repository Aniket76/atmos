import 'package:flutter/material.dart';
import 'package:weather_app/core/l10n/l10n.dart';

/// Opens a [ConfirmDialog] and completes with true only when the user
/// confirms. Cancel, the back button and a tap on the scrim give false.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  bool isDestructive = true,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => ConfirmDialog(
      title: title,
      body: body,
      confirmLabel: confirmLabel,
      isDestructive: isDestructive,
    ),
  );
  return confirmed ?? false;
}

/// A yes/no question before an action that can't be undone, such as
/// "Clear recent searches?" (DESIGN.md §5.1). Open it with
/// [showConfirmDialog].
///
/// Shape and type come from the dialog theme. The actions are "Cancel" and
/// [confirmLabel], which is drawn in `danger` when [isDestructive].
class ConfirmDialog extends StatelessWidget {
  /// Creates the dialog.
  const new({
    required this.title,
    required this.body,
    required this.confirmLabel,
    this.isDestructive = true,
    super.key,
  });

  /// The question, for example "Clear recent searches?".
  final String title;

  /// What will happen, for example "This removes all 6 recent cities.".
  final String body;

  /// The confirming verb, for example "Clear".
  final String confirmLabel;

  /// Whether confirming deletes or resets something.
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => navigator.pop(false),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: () => navigator.pop(true),
          style: isDestructive
              ? TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                )
              : null,
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}

import 'package:flutter/foundation.dart';

/// One choice in an `OptionSheet`.
@immutable
class OptionSheetItem<T> {
  /// Creates a choice.
  const new({required this.value, required this.label, this.subtitle});

  /// What the sheet returns when this row is picked.
  final T value;

  /// The row's text.
  final String label;

  /// Optional `caption` line under [label], for example "°C, km/h".
  final String? subtitle;
}

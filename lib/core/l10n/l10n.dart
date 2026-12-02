import 'package:flutter/widgets.dart';
import 'package:weather_app/core/l10n/gen/app_localizations.dart';

export 'package:weather_app/core/l10n/gen/app_localizations.dart';

/// Short access to the generated strings from widgets: `context.l10n.retry`.
///
/// `App` always installs the delegate, so the lookup never returns null
/// (`nullable-getter: false` in `l10n.yaml`).
extension AppLocalizationsX on BuildContext {
  /// Strings for the current locale.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

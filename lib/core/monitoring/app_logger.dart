import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/core/config/flavor.dart';

/// The app's only logging entry point. Never use `print` or `debugPrint`.
///
/// Wraps the one [Talker] from DI, which also feeds the dev log viewer, the
/// Dio logger and the Bloc observer. What gets kept depends on the flavor
/// (project-overview §12): see [levelFor].
@lazySingleton
class AppLogger {
  /// Creates a logger that writes to [talker].
  const new(this.talker);

  /// The shared Talker, for integrations that need it directly (the Dio
  /// logger, the Bloc observer and the log viewer). Log through the methods
  /// below everywhere else.
  final Talker talker;

  /// The lowest level kept for [flavor]: everything in dev, errors only in
  /// prod. It filters both the console and the in-app history.
  static LogLevel levelFor(Flavor flavor) => switch (flavor) {
    Flavor.dev => LogLevel.verbose,
    Flavor.prod => LogLevel.error,
  };

  /// Builds the app's Talker for [flavor]. Only `RegisterModule` calls this.
  static Talker createTalker(Flavor flavor) => Talker(
    logger: TalkerLogger(
      settings: TalkerLoggerSettings(level: levelFor(flavor)),
      output: _consoleOutput,
    ),
  );

  /// Detail that helps while developing.
  void debug(String message) => talker.debug(message);

  /// A notable event in normal operation.
  void info(String message) => talker.info(message);

  /// Something unexpected that the app recovered from.
  void warning(String message) => talker.warning(message);

  /// A failure, with the [error] and [stackTrace] that caused it if any.
  void error(String message, [Object? error, StackTrace? stackTrace]) =>
      talker.error(message, error, stackTrace);

  // The same sink `TalkerFlutter.init` uses, which can't be combined with a
  // custom log level. This is the one place that writes to the console.
  static void _consoleOutput(String message) {
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      // Xcode's console shows ANSI colours as raw escape codes; this doesn't.
      developer.log(message, name: 'Talker');
    } else {
      debugPrint(message);
    }
  }
}

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_bloc_logger/talker_bloc_logger.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/core/monitoring/crash_reporter.dart';

/// Logs Bloc events and transitions to Talker, and reports Bloc errors.
///
/// Set as `Bloc.observer` in `bootstrap.dart`. The flavor's log level decides
/// how much of this is kept (prod keeps errors only).
@lazySingleton
class AppBlocObserver extends TalkerBlocObserver {
  /// Creates an observer that logs to [talker] and reports to
  /// [_crashReporter].
  new(Talker talker, this._crashReporter) : super(talker: talker);

  final CrashReporter _crashReporter;

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    // Logs the error; the reporter only reports it.
    super.onError(bloc, error, stackTrace);
    unawaited(_crashReporter.recordError(error, stackTrace));
  }
}

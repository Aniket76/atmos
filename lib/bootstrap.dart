import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:weather_app/app/app.dart';
import 'package:weather_app/app/theme/font_licenses.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/monitoring/app_bloc_observer.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/monitoring/crash_reporter.dart';
import 'package:weather_app/core/monitoring/global_error_handlers.dart';

/// Shared startup for every flavor entry point.
///
/// Registers the bundled font licences, validates config and registers
/// dependencies. Logging, crash reporting, the global error handlers and the
/// Bloc observer are the first things resolved, so anything that fails after
/// them is caught and reported. Later phases add Firebase (when the projects
/// exist), the database and the settings that must load before the first
/// frame (project-overview F1).
Future<void> bootstrap(Flavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();

  final config = AppConfig.fromEnvironment(flavor);
  await configureDependencies(config);

  installGlobalErrorHandlers(
    logger: getIt<AppLogger>(),
    crashReporter: getIt<CrashReporter>(),
  );
  Bloc.observer = getIt<AppBlocObserver>();

  runApp(App(config: config));
}

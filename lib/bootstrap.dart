import 'package:flutter/widgets.dart';
import 'package:weather_app/app/app.dart';
import 'package:weather_app/app/theme/font_licenses.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/di/injection.dart';

/// Shared startup for every flavor entry point.
///
/// So far this registers the bundled font licences, validates config,
/// registers dependencies and starts the app. Later slices and phases add, in
/// this order: Talker and the global error handlers (Phase 2C), Firebase
/// (when the projects exist), the database and the settings that must load
/// before the first frame (project-overview F1).
Future<void> bootstrap(Flavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();

  final config = AppConfig.fromEnvironment(flavor);
  await configureDependencies(config);

  runApp(App(config: config));
}

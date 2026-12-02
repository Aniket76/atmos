import 'package:flutter/widgets.dart';
import 'package:weather_app/app/app.dart';
import 'package:weather_app/app/theme/font_licenses.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';

/// Shared startup for every flavor entry point.
///
/// So far this registers the bundled font licences, validates config and
/// starts the app. Later phases add, in this order: Firebase, Talker, global
/// error handlers, DI, the database and settings that must load before the
/// first frame (project-overview F1).
Future<void> bootstrap(Flavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();

  final config = AppConfig.fromEnvironment(flavor);

  runApp(App(config: config));
}

import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:weather_app/app/app.dart';
import 'package:weather_app/app/flutter_native_splash_adapter.dart';
import 'package:weather_app/app/initial_settings.dart';
import 'package:weather_app/app/native_splash.dart';
import 'package:weather_app/app/router/app_router.dart';
import 'package:weather_app/app/theme/font_licenses.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/app_info.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/monitoring/app_bloc_observer.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/monitoring/crash_reporter.dart';
import 'package:weather_app/core/monitoring/global_error_handlers.dart';
import 'package:weather_app/features/settings/domain/usecases/get_settings_use_case.dart';

/// Shared start-up for every flavor entry point (F1).
///
/// The native splash stays on screen throughout, and `App` removes it once
/// the start route is drawn. The global error handlers come after DI because
/// they need its logger and crash reporter; a failure before them leaves the
/// app on the splash, which is the intended fail-fast for a bad env. Saved
/// settings load before `runApp`, so the first frame has the right theme and
/// language. The installed version is read once, for Settings → About.
Future<void> bootstrap(Flavor flavor) async {
  // 1. Hold the native splash until the first screen is ready.
  final binding = WidgetsFlutterBinding.ensureInitialized();
  const NativeSplash nativeSplash = FlutterNativeSplashAdapter();
  nativeSplash.preserve(binding);

  // 2. Licences for the bundled fonts.
  registerFontLicenses();

  // 3. Validated config; throws if the env file is missing a key.
  final config = AppConfig.fromEnvironment(flavor);

  // 3b. The installed version for Settings → About; nothing secret.
  final appInfo = AppInfo.fromPackageInfo(await PackageInfo.fromPlatform());

  // 4. Reserved: Firebase.initializeApp(...) for the flavor, once the Firebase
  // projects exist (F1 spec, open question 2). Until then crash reports go to
  // LogOnlyCrashReporter.

  // 5. Dependencies. Waits for the saved preferences; the database opens
  // lazily on its first query, so it never delays the first frame.
  await configureDependencies(config);

  // 6. Logging, crash reporting and the Bloc observer.
  installGlobalErrorHandlers(
    logger: getIt<AppLogger>(),
    crashReporter: getIt<CrashReporter>(),
  );
  Bloc.observer = getIt<AppBlocObserver>();

  // 7. Saved settings, falling back to the defaults.
  final settings = await loadInitialSettings(
    getSettings: getIt<GetSettings>(),
    logger: getIt<AppLogger>(),
  );

  // 8. The app.
  runApp(
    App(
      config: config,
      appInfo: appInfo,
      logger: getIt<AppLogger>(),
      initialSettings: settings,
      router: getIt<AppRouter>(),
      nativeSplash: nativeSplash,
    ),
  );
}

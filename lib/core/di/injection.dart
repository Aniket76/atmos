import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/di/injection.config.dart';

/// The app's service locator.
///
/// Resolve from it only in `bootstrap.dart` and in
/// `BlocProvider(create: (_) => getIt<…>())`; everything else receives its
/// dependencies through the constructor.
final GetIt getIt = GetIt.instance;

/// Registers every dependency for the flavor in [config].
///
/// [config] is registered by hand because it is built at runtime from the
/// dart-defines; the annotated classes are then registered by the generated
/// `init`, filtered to the flavor's injectable environment. Async so later
/// `@preResolve` registrations (SharedPreferences, the database) don't change
/// this signature.
// AppConfig is registered by hand above `init`, so the generator needn't warn
// that nothing annotated provides it.
@InjectableInit(ignoreUnregisteredTypes: [AppConfig])
Future<void> configureDependencies(AppConfig config) async {
  getIt
    ..registerSingleton<AppConfig>(config)
    ..init(environment: environmentFor(config.flavor));
}

/// The injectable environment for [flavor]. Annotate flavor-specific
/// registrations with `@dev` or `@prod`.
String environmentFor(Flavor flavor) => switch (flavor) {
  Flavor.dev => Environment.dev,
  Flavor.prod => Environment.prod,
};

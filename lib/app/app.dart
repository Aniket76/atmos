import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/app/native_splash.dart';
import 'package:weather_app/app/router/app_router.dart';
import 'package:weather_app/app/splash_remover.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/flavor_banner.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';

/// Root widget.
///
/// Uses the Atmos light and dark themes and the English and Hindi strings,
/// with the theme and language from [AppSettingsCubit]. Exposes [config] to
/// widgets (`context.read<AppConfig>()`), draws the DEV ribbon in the dev
/// flavor, and removes the native splash once the start route is drawn.
class App extends StatefulWidget {
  /// Creates the root widget.
  const new({
    required this.config,
    required this.initialSettings,
    required this.router,
    required this.nativeSplash,
    super.key,
  });

  /// Validated configuration for the running flavor. `bootstrap.dart` passes
  /// the same instance it registered in DI, because widgets don't resolve
  /// from `getIt` outside `BlocProvider`.
  final AppConfig config;

  /// The settings loaded before `runApp`, so the first frame already has the
  /// saved theme and language.
  final AppSettings initialSettings;

  /// The app's router, resolved once in `bootstrap.dart` for the same reason
  /// as [config].
  final AppRouter router;

  /// The native splash `bootstrap.dart` is holding. It is created before DI
  /// exists, so it is passed in rather than resolved.
  final NativeSplash nativeSplash;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final SplashRemover _splashRemover = SplashRemover(widget.nativeSplash);

  // Built once: auto_route caches its root delegate on the first `config()`
  // call, so observers passed on a later build would be ignored.
  late final RouterConfig<UrlState> _routerConfig = widget.router.config(
    navigatorObservers: () => [_splashRemover.newObserver()],
  );

  @override
  Widget build(BuildContext context) {
    // Widgets read the config from here instead of calling `getIt`.
    return RepositoryProvider<AppConfig>.value(
      value: widget.config,
      child: BlocProvider(
        create: (_) => getIt<AppSettingsCubit>(param1: widget.initialSettings),
        child: BlocBuilder<AppSettingsCubit, AppSettings>(
          builder: (context, settings) => MaterialApp.router(
            routerConfig: _routerConfig,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: _themeModeFor(settings.themeMode),
            locale: _localeFor(settings.language),
            themeAnimationDuration: AppDurations.base,
            themeAnimationCurve: AppDurations.baseCurve,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            // Above the navigator, so the ribbon stays put across routes. The
            // router always supplies the navigator child.
            builder: (context, child) =>
                FlavorBanner(flavor: widget.config.flavor, child: child!),
          ),
        ),
      ),
    );
  }
}

ThemeMode _themeModeFor(AppThemeMode mode) => switch (mode) {
  AppThemeMode.system => ThemeMode.system,
  AppThemeMode.light => ThemeMode.light,
  AppThemeMode.dark => ThemeMode.dark,
};

// Null lets the device language pick en or hi; anything else falls back to
// en, the first supported locale.
Locale? _localeFor(AppLanguage? language) => switch (language) {
  null => null,
  AppLanguage.en => const Locale('en'),
  AppLanguage.hi => const Locale('hi'),
};

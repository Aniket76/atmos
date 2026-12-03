import 'dart:async';
import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_breakpoints.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/app_info.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/monitoring/forced_test_crash.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/core/widgets/app_snack_bar.dart';
import 'package:weather_app/core/widgets/confirm_dialog.dart';
import 'package:weather_app/core/widgets/failure_copy.dart';
import 'package:weather_app/core/widgets/option_sheet.dart';
import 'package:weather_app/core/widgets/option_sheet_item.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/domain/entities/search_purpose.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:weather_app/features/settings/presentation/cubit/settings_state.dart';
import 'package:weather_app/features/settings/presentation/widgets/settings_section.dart';
import 'package:weather_app/features/settings/presentation/widgets/settings_tile.dart';

/// App settings (F8, DESIGN.md §5.5, §6.9): units, theme and language
/// (app-wide, through `AppSettingsCubit`), the home city, About, and a
/// dev-only Developer section gated on `AppConfig.flavor`.
@RoutePage()
class SettingsPage extends StatelessWidget {
  /// Creates the Settings page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<SettingsCubit>();
        unawaited(cubit.start());
        return cubit;
      },
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatefulWidget {
  const new();

  @override
  State<_SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<_SettingsView> {
  TabsRouter? _tabs;
  String? _routeName;
  bool _wasActive = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_tabs != null) return;
    // Null without a router, so widget tests that skip it don't need one.
    final data = context
        .findAncestorWidgetOfExactType<RouteDataScope>()
        ?.routeData;
    if (data?.router case final TabsRouter tabs) {
      _tabs = tabs..addListener(_onTabsChanged);
      _routeName = data!.name;
    }
  }

  // AutoTabsRouter keeps this tab alive, so the home city is re-read whenever
  // the tab comes back (it may have changed on Home or in onboarding).
  void _onTabsChanged() {
    final active = _tabs!.current.name == _routeName;
    if (active && !_wasActive) {
      unawaited(context.read<SettingsCubit>().homeCityReloaded());
    }
    _wasActive = active;
  }

  @override
  void dispose() {
    _tabs?.removeListener(_onTabsChanged);
    super.dispose();
  }

  // Keeps the last tile clear of the floating snackbar (a 48 high bar plus its
  // margins).
  static const double _listBottomPadding = AppSpacing.s12 + AppSpacing.s10;

  // On wider screens the list stays one 640 column, centred.
  static double _padding(double width) {
    final size = AppBreakpoints.windowSizeOf(width);
    final page = AppBreakpoints.pagePadding(size);
    return switch (size) {
      WindowSizeClass.compact => page,
      WindowSizeClass.medium || WindowSizeClass.expanded => math.max(
        page,
        (width - AppBreakpoints.maxContentWidth) / 2,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDev = context.read<AppConfig>().flavor.isDev;
    return BlocListener<SettingsCubit, SettingsState>(
      listenWhen: (previous, current) =>
          current.notice != null && current.notice != previous.notice,
      listener: (context, state) => _showNotice(context, state.notice!),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final horizontal = _padding(constraints.maxWidth);
              return ListView(
                padding: EdgeInsets.fromLTRB(
                  horizontal,
                  0,
                  horizontal,
                  _listBottomPadding,
                ),
                children: [
                  const _Title(),
                  const _PreferencesSection(),
                  const _Gap(),
                  const _LocationSection(),
                  const _Gap(),
                  const _AboutSection(),
                  // Not built at all in prod: no header, no rows, no
                  // semantics nodes.
                  if (isDev) ...[const _Gap(), const _DeveloperSection()],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

void _showNotice(BuildContext context, SettingsNotice notice) {
  final l10n = context.l10n;
  switch (notice) {
    case SettingsCacheClearedNotice():
      showAppSnackBar(context, l10n.cacheCleared);
    case SettingsFailedNotice(:final failure):
      showAppSnackBar(context, FailureCopy.of(failure, l10n).title);
  }
}

class _Gap extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const SizedBox(height: AppSpacing.s6);
}

class _Title extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s2, bottom: AppSpacing.s4),
      child: Semantics(
        header: true,
        child: Text(
          context.l10n.tabSettings,
          style: context.text.headlineSmall,
        ),
      ),
    );
  }
}

class _PreferencesSection extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.select<AppSettingsCubit, AppSettings>(
      (c) => c.state,
    );
    // With no saved language the app shows the device's, so the tile and the
    // sheet do too.
    final language =
        settings.language ?? _languageOf(Localizations.localeOf(context));

    return SettingsSection(
      title: l10n.settingsPreferences,
      children: [
        SettingsTile(
          icon: Icons.thermostat_rounded,
          label: l10n.units,
          value: switch (settings.units) {
            Units.metric => l10n.unitsMetricValue,
            Units.imperial => l10n.unitsImperialValue,
          },
          onTap: () => unawaited(_pickUnits(context, settings.units)),
        ),
        SettingsTile(
          icon: Icons.contrast_rounded,
          label: l10n.theme,
          value: switch (settings.themeMode) {
            AppThemeMode.system => l10n.themeSystem,
            AppThemeMode.light => l10n.themeLight,
            AppThemeMode.dark => l10n.themeDark,
          },
          onTap: () => unawaited(_pickTheme(context, settings.themeMode)),
        ),
        SettingsTile(
          icon: Icons.translate_rounded,
          label: l10n.language,
          value: _endonym(language, l10n),
          onTap: () => unawaited(_pickLanguage(context, settings, language)),
        ),
      ],
    );
  }
}

// MaterialApp resolves an unsupported device language to English.
AppLanguage _languageOf(Locale locale) =>
    AppLanguage.values.asNameMap()[locale.languageCode] ?? AppLanguage.en;

String _endonym(AppLanguage language, AppLocalizations l10n) =>
    switch (language) {
      AppLanguage.en => l10n.languageNameEnglish,
      AppLanguage.hi => l10n.languageNameHindi,
    };

String? _differs(String subtitle, String label) =>
    subtitle == label ? null : subtitle;

Future<void> _pickUnits(BuildContext context, Units current) async {
  final cubit = context.read<AppSettingsCubit>();
  final l10n = context.l10n;
  final picked = await showOptionSheet<Units>(
    context,
    title: l10n.units,
    options: [
      OptionSheetItem(
        value: Units.metric,
        label: l10n.unitsMetric,
        subtitle: l10n.unitsMetricDetail,
      ),
      OptionSheetItem(
        value: Units.imperial,
        label: l10n.unitsImperial,
        subtitle: l10n.unitsImperialDetail,
      ),
    ],
    selected: current,
  );
  if (picked == null || picked == current) return;
  await cubit.unitsChanged(picked);
}

Future<void> _pickTheme(BuildContext context, AppThemeMode current) async {
  final cubit = context.read<AppSettingsCubit>();
  final l10n = context.l10n;
  final picked = await showOptionSheet<AppThemeMode>(
    context,
    title: l10n.theme,
    options: [
      OptionSheetItem(
        value: AppThemeMode.system,
        label: l10n.themeSystemDefault,
        subtitle: l10n.themeSystemDetail,
      ),
      OptionSheetItem(value: AppThemeMode.light, label: l10n.themeLight),
      OptionSheetItem(value: AppThemeMode.dark, label: l10n.themeDark),
    ],
    selected: current,
  );
  if (picked == null || picked == current) return;
  await cubit.themeModeChanged(picked);
}

Future<void> _pickLanguage(
  BuildContext context,
  AppSettings settings,
  AppLanguage resolved,
) async {
  final cubit = context.read<AppSettingsCubit>();
  final l10n = context.l10n;
  final picked = await showOptionSheet<AppLanguage>(
    context,
    title: l10n.language,
    options: [
      OptionSheetItem(
        value: AppLanguage.en,
        label: l10n.languageNameEnglish,
        subtitle: _differs(l10n.languageEnglish, l10n.languageNameEnglish),
      ),
      OptionSheetItem(
        value: AppLanguage.hi,
        label: l10n.languageNameHindi,
        subtitle: _differs(l10n.languageHindi, l10n.languageNameHindi),
      ),
    ],
    selected: resolved,
  );
  // Compared with the saved language, not the resolved one: with nothing
  // saved, picking the language already showing still saves it.
  if (picked == null || picked == settings.language) return;
  await cubit.languageChanged(picked);
}

class _LocationSection extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (city, isLoaded) = context.select<SettingsCubit, (City?, bool)>(
      (c) => (c.state.homeCity, c.state.isHomeCityLoaded),
    );

    return SettingsSection(
      title: l10n.settingsLocation,
      children: [
        SettingsTile(
          icon: Icons.location_on_rounded,
          label: l10n.homeCity,
          // Nothing until the first read, so "Not set" doesn't flash.
          value: isLoaded ? (city?.name ?? l10n.homeCityNotSet) : null,
          onTap: () => unawaited(_pickHomeCity(context)),
        ),
      ],
    );
  }
}

Future<void> _pickHomeCity(BuildContext context) async {
  final cubit = context.read<SettingsCubit>();
  final city = await context.router.push<City>(
    SearchRoute(purpose: SearchPurpose.pickHomeCity),
  );
  if (!context.mounted || city == null) return;
  await cubit.homeCityPicked(city);
}

class _AboutSection extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final info = context.read<AppInfo>();
    final version = l10n.versionValue(
      version: info.version,
      build: info.buildNumber,
    );

    return SettingsSection(
      title: l10n.settingsAbout,
      children: [
        SettingsTile(
          icon: Icons.info_outline_rounded,
          label: l10n.version,
          value: version,
        ),
        SettingsTile(
          icon: Icons.sell_outlined,
          label: l10n.flavor,
          value: context.read<AppConfig>().flavor.name,
        ),
        SettingsTile(
          icon: Icons.description_outlined,
          label: l10n.openSourceLicences,
          // Flutter's own page; it pushes on the root Navigator itself.
          onTap: () => showLicensePage(
            context: context,
            applicationName: l10n.appName,
            applicationVersion: version,
          ),
        ),
      ],
    );
  }
}

class _DeveloperSection extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsSection(
      title: l10n.settingsDeveloper,
      badge: l10n.devRibbon,
      children: [
        SettingsTile(
          icon: Icons.bug_report_outlined,
          label: l10n.logs,
          onTap: () => unawaited(context.router.push(const LogsRoute())),
        ),
        SettingsTile(
          icon: Icons.bolt_rounded,
          label: l10n.forceCrash,
          isDestructive: true,
          showChevron: false,
          onTap: () => unawaited(_confirmForceCrash(context)),
        ),
        SettingsTile(
          icon: Icons.cleaning_services_outlined,
          label: l10n.clearCache,
          showChevron: false,
          onTap: () => unawaited(_confirmClearCache(context)),
        ),
      ],
    );
  }
}

Future<void> _confirmClearCache(BuildContext context) async {
  final cubit = context.read<SettingsCubit>();
  final l10n = context.l10n;
  final confirmed = await showConfirmDialog(
    context,
    title: l10n.clearCacheTitle,
    body: l10n.clearCacheBody,
    confirmLabel: l10n.clear,
  );
  if (confirmed) await cubit.clearCacheRequested();
}

Future<void> _confirmForceCrash(BuildContext context) async {
  final l10n = context.l10n;
  final confirmed = await showConfirmDialog(
    context,
    title: l10n.forceCrashTitle,
    body: l10n.forceCrashBody,
    confirmLabel: l10n.forceCrashConfirm,
  );
  if (confirmed) throwForcedTestCrash();
}

import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/tokens/app_breakpoints.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/presentation/widgets/air_quality_card.dart';
import 'package:weather_app/features/weather/presentation/widgets/daily_forecast_list.dart';
import 'package:weather_app/features/weather/presentation/widgets/hourly_forecast_strip.dart';
import 'package:weather_app/features/weather/presentation/widgets/last_updated_label.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_details_grid.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_hero_card.dart';

/// The weather for one city (DESIGN.md §5.2): hero, hourly strip, air
/// quality, details, 5-day list and a footer.
///
/// One column on phones and small tablets, two panes from 840 dp. Sections
/// with no data are left out. Units only change formatting (D2).
class WeatherView extends StatefulWidget {
  /// Creates the view for [bundle], with values in [units] and [now] as the
  /// current time.
  const new({
    required this.bundle,
    required this.units,
    required this.now,
    required this.onDayTap,
    this.onRefresh,
    this.onHeroVisibilityChanged,
    super.key,
  });

  /// The weather to show.
  final WeatherBundle bundle;

  /// The unit system to show values in.
  final Units units;

  /// The current time, in UTC, from the state.
  final DateTime now;

  /// Called with the tapped day in the 5-day list.
  final ValueChanged<DailyForecast> onDayTap;

  /// Called on pull to refresh. Null turns pull to refresh off.
  final Future<void> Function()? onRefresh;

  /// Called with whether any part of the hero is inside the scroll view,
  /// after the first layout and whenever that changes. City weather uses it
  /// for its app bar title.
  final ValueChanged<bool>? onHeroVisibilityChanged;

  @override
  State<WeatherView> createState() => _WeatherViewState();
}

class _WeatherViewState extends State<WeatherView> {
  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _scrollKey = GlobalKey();
  bool? _lastReported;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _report();
    });
  }

  /// Measures the rendered hero against the scroll view, so no offset is
  /// hard-coded.
  void _report() {
    final callback = widget.onHeroVisibilityChanged;
    if (callback == null) return;
    if (_heroKey.currentContext?.findRenderObject() case final RenderBox hero
        when hero.hasSize) {
      if (_scrollKey.currentContext?.findRenderObject()
          case final RenderBox scroll when scroll.hasSize) {
        final bottom = hero
            .localToGlobal(Offset(0, hero.size.height), ancestor: scroll)
            .dy;
        final visible = bottom > 0;
        if (visible != _lastReported) {
          _lastReported = visible;
          callback(visible);
        }
      }
    }
  }

  bool _onScroll(ScrollNotification notification) {
    // Depth 0 is the page's own scroll view. The hourly strip scrolls
    // sideways inside it and must not move the title.
    if (notification.depth == 0) _report();
    return false;
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    if (notification.depth == 0) _report();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final bundle = widget.bundle;
    final now = widget.now;
    final onDayTap = widget.onDayTap;
    final formatter = UnitFormatter(
      units: widget.units,
      locale: context.l10n.localeName,
    );
    final refresh = widget.onRefresh;

    final scroll = LayoutBuilder(
      builder: (context, constraints) {
        final size = AppBreakpoints.windowSizeOf(constraints.maxWidth);
        final sections = _Sections(
          bundle: bundle,
          units: formatter,
          now: now,
          onDayTap: onDayTap,
          heroKey: _heroKey,
        );
        final content = switch (size) {
          WindowSizeClass.compact => sections,
          WindowSizeClass.medium => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.maxContentWidth,
              ),
              child: sections,
            ),
          ),
          WindowSizeClass.expanded => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: FocusTraversalGroup(
                  child: _LeftPane(
                    bundle: bundle,
                    units: formatter,
                    now: now,
                    heroKey: _heroKey,
                  ),
                ),
              ),
              const SizedBox(width: AppBreakpoints.paneGutter),
              Expanded(
                flex: 7,
                child: FocusTraversalGroup(
                  child: _RightPane(
                    bundle: bundle,
                    units: formatter,
                    now: now,
                    onDayTap: onDayTap,
                  ),
                ),
              ),
            ],
          ),
        };
        return NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: _onMetrics,
            child: CustomScrollView(
              key: _scrollKey,
              // Lets the pull work even when the content is short.
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppBreakpoints.pagePadding(size),
                    vertical: AppSpacing.s4,
                  ),
                  sliver: SliverToBoxAdapter(child: content),
                ),
              ],
            ),
          ),
        );
      },
    );

    return refresh == null
        ? scroll
        : RefreshIndicator(onRefresh: refresh, child: scroll);
  }
}

/// Every section in one column, in reading order.
class _Sections extends StatelessWidget {
  const new({
    required this.bundle,
    required this.units,
    required this.now,
    required this.onDayTap,
    required this.heroKey,
  });

  final WeatherBundle bundle;
  final UnitFormatter units;
  final DateTime now;
  final ValueChanged<DailyForecast> onDayTap;
  final GlobalKey heroKey;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _LeftPane(bundle: bundle, units: units, now: now, heroKey: heroKey),
      const SizedBox(height: AppSpacing.s6),
      _RightPane(bundle: bundle, units: units, now: now, onDayTap: onDayTap),
    ],
  );
}

/// The hero and the hourly strip.
class _LeftPane extends StatelessWidget {
  const new({
    required this.bundle,
    required this.units,
    required this.now,
    required this.heroKey,
  });

  final WeatherBundle bundle;
  final UnitFormatter units;
  final DateTime now;
  final GlobalKey heroKey;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      WeatherHeroCard(
        key: heroKey,
        city: bundle.city,
        current: bundle.current,
        highLow: bundle.todayHighLow,
        now: now,
        fetchedAt: bundle.fetchedAt,
        isStale: bundle.isStale,
        units: units,
      ),
      if (bundle.hourly.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.s6),
        HourlyForecastStrip(
          current: bundle.current,
          slots: bundle.hourly,
          units: units,
        ),
      ],
    ],
  );
}

/// Air quality, details, the 5-day list and the footer.
class _RightPane extends StatelessWidget {
  const new({
    required this.bundle,
    required this.units,
    required this.now,
    required this.onDayTap,
  });

  final WeatherBundle bundle;
  final UnitFormatter units;
  final DateTime now;
  final ValueChanged<DailyForecast> onDayTap;

  @override
  Widget build(BuildContext context) {
    final air = bundle.airQuality;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (air != null) ...[
          AirQualityCard(airQuality: air),
          const SizedBox(height: AppSpacing.s6),
        ],
        WeatherDetailsGrid(current: bundle.current, now: now, units: units),
        if (bundle.daily.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s6),
          DailyForecastList(
            days: bundle.daily,
            units: units,
            onDayTap: onDayTap,
          ),
        ],
        const SizedBox(height: AppSpacing.s6),
        LastUpdatedLabel(
          fetchedAt: bundle.fetchedAt,
          now: now,
          isStale: bundle.isStale,
        ),
      ],
    );
  }
}

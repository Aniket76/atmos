import 'dart:async';
import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_breakpoints.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/date_formatter.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/core/widgets/section_header.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/domain/entities/forecast_slot.dart';
import 'package:weather_app/features/weather/presentation/widgets/day_detail_slot_tile.dart';
import 'package:weather_app/features/weather/presentation/widgets/day_summary_header.dart';

/// One forecast day in 3-hour steps (F5, DESIGN.md §6.6).
///
/// It takes entities as typed, non-serializable route arguments and makes no
/// request: no network, no cache, no Bloc and no `getIt`. [city] gives the
/// subtitle, and [utcOffset] gives city-local slot times (D4), which
/// [DailyForecast] doesn't carry. Units come from the app-wide
/// `AppSettingsCubit` (D2), and the language from `context.l10n` (D3).
@RoutePage()
class DayDetailPage extends StatelessWidget {
  /// Creates the day detail page for [day] in [city].
  const new({
    required this.day,
    required this.city,
    required this.utcOffset,
    super.key,
  });

  /// The day to show.
  final DailyForecast day;

  /// The city the day belongs to.
  final City city;

  /// The city's offset from UTC.
  final Duration utcOffset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final units = context.select<AppSettingsCubit, Units>(
      (cubit) => cubit.state.units,
    );
    final formatter = UnitFormatter(units: units, locale: l10n.localeName);
    final dayName = DateFormatter.dayName(
      cityDate: day.date,
      isToday: day.isToday,
      l10n: l10n,
    );

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () => unawaited(context.router.maybePop()),
        ),
        toolbarHeight: _DayDetailTitle.toolbarHeightOf(context),
        title: _DayDetailTitle(dayName: dayName, cityName: city.name),
      ),
      body: _DayDetailBody(day: day, utcOffset: utcOffset, units: formatter),
    );
  }
}

/// The app bar title: the day name over the city name, one line each.
class _DayDetailTitle extends StatelessWidget {
  const new({required this.dayName, required this.cityName});

  final String dayName;
  final String cityName;

  /// Tall enough for both lines at the current text scale, and never shorter
  /// than a standard toolbar, so large text can't overflow the bar.
  static double toolbarHeightOf(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    double line(TextStyle? style) =>
        scaler.scale(style?.fontSize ?? 0) * (style?.height ?? 1);
    final text = context.text;
    return math.max(
      kToolbarHeight,
      line(text.titleLarge) + line(text.bodySmall) + AppSpacing.s2,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(dayName, maxLines: 1, overflow: TextOverflow.ellipsis),
        Text(
          cityName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// The scrolling body: the summary, then the 3-hour slots.
class _DayDetailBody extends StatelessWidget {
  const new({required this.day, required this.utcOffset, required this.units});

  final DailyForecast day;
  final Duration utcOffset;
  final UnitFormatter units;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = AppBreakpoints.windowSizeOf(constraints.maxWidth);
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final pad = AppBreakpoints.pagePadding(size);
        final cardWidth = math.min(
          constraints.maxWidth - 2 * pad,
          AppBreakpoints.maxContentWidth,
        );
        // One line only when the text is small and the card is wide enough for
        // the whole row, so long labels never push the chips off the edge.
        final singleLine = switch (size) {
          WindowSizeClass.compact => false,
          WindowSizeClass.medium || WindowSizeClass.expanded =>
            textScale < DayDetailSlotTile.singleLineMaxTextScale &&
                cardWidth >= DayDetailSlotTile.singleLineMinWidth * textScale,
        };
        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DaySummaryHeader(day: day, units: units),
            if (day.slots.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s6),
              SectionHeader(title: context.l10n.everyThreeHours),
              _SlotsCard(
                slots: day.slots,
                utcOffset: utcOffset,
                units: units,
                singleLine: singleLine,
              ),
            ],
          ],
        );
        final column = switch (size) {
          WindowSizeClass.compact => content,
          WindowSizeClass.medium || WindowSizeClass.expanded => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.maxContentWidth,
              ),
              child: content,
            ),
          ),
        };
        return CustomScrollView(
          slivers: [
            SliverSafeArea(
              top: false,
              sliver: SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  pad,
                  AppSpacing.s4,
                  pad,
                  AppSpacing.s6,
                ),
                sliver: SliverToBoxAdapter(child: column),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The card of slot tiles, in the order the entity carries them (D5).
class _SlotsCard extends StatelessWidget {
  const new({
    required this.slots,
    required this.utcOffset,
    required this.units,
    required this.singleLine,
  });

  final List<ForecastSlot> slots;
  final Duration utcOffset;
  final UnitFormatter units;
  final bool singleLine;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < slots.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            DayDetailSlotTile(
              slot: slots[i],
              utcOffset: utcOffset,
              units: units,
              singleLine: singleLine,
            ),
          ],
        ],
      ),
    );
  }
}

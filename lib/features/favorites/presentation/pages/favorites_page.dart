import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_breakpoints.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/core/widgets/app_icon_button.dart';
import 'package:weather_app/core/widgets/app_loader.dart';
import 'package:weather_app/core/widgets/app_snack_bar.dart';
import 'package:weather_app/core/widgets/empty_state_view.dart';
import 'package:weather_app/core/widgets/failure_copy.dart';
import 'package:weather_app/features/favorites/domain/usecases/add_favorite_use_case.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorite_item.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorite_tile_status.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorites_state.dart';
import 'package:weather_app/features/favorites/presentation/widgets/favorite_city_tile.dart';
import 'package:weather_app/features/favorites/presentation/widgets/favorites_header.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/presentation/cubit/app_settings_cubit.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';

/// The saved cities (F7, DESIGN.md §5.4 and §6.8): cached weather per city,
/// pull to refresh, swipe to remove with Undo, drag to reorder.
@RoutePage()
class FavoritesPage extends StatelessWidget {
  /// Creates the Favourites page.
  const new({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<FavoritesCubit>()..start(),
    child: const _FavoritesView(),
  );
}

class _FavoritesView extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return BlocListener<FavoritesCubit, FavoritesState>(
      // Once per notice: the cubit clears a repeated identical one in between.
      listenWhen: (previous, current) =>
          _noticeOf(current) != null &&
          _noticeOf(previous) != _noticeOf(current),
      listener: _showNotice,
      child: Scaffold(
        appBar: AppBar(actions: const [_SearchAction()]),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) =>
                _Body(horizontalPadding: _padding(constraints.maxWidth)),
          ),
        ),
      ),
    );
  }

  // On wider screens the list stays full width, so pull to refresh and
  // scrolling work across the pane, and the padding centres a 640 column.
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

  static void _showNotice(BuildContext context, FavoritesState state) {
    final notice = _noticeOf(state);
    if (notice == null) return;
    final l10n = context.l10n;
    switch (notice) {
      case FavoriteRemovedNotice(:final favorite):
        // Read before the snackbar shows: its action runs later.
        final cubit = context.read<FavoritesCubit>();
        showAppSnackBar(
          context,
          l10n.cityRemoved(city: favorite.city.name),
          actionLabel: l10n.undo,
          onAction: () => unawaited(cubit.undoRemove(favorite)),
        );
      case FavoritesOfflineNotice():
        showAppSnackBar(context, l10n.noConnectionShowingSaved);
      case FavoritesLimitReachedNotice():
        showAppSnackBar(
          context,
          l10n.favoritesLimitReached(max: AddFavorite.maxFavorites),
        );
      case FavoritesFailedNotice(:final failure):
        showAppSnackBar(context, FailureCopy.of(failure, l10n).title);
    }
  }
}

FavoritesNotice? _noticeOf(FavoritesState state) => switch (state) {
  FavoritesLoading() => null,
  FavoritesLoaded(:final notice) => notice,
};

void _noop() {}

void _openSearch(BuildContext context) =>
    unawaited(context.router.push(SearchRoute()));

class _SearchAction extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    // Shown when there is a list to add to; the empty state has its own button.
    final hasItems = context.select<FavoritesCubit, bool>(
      (cubit) => switch (cubit.state) {
        FavoritesLoaded(:final items) => items.isNotEmpty,
        FavoritesLoading() => false,
      },
    );
    if (!hasItems) return const SizedBox.shrink();

    return AppIconButton(
      icon: Icons.search_rounded,
      tooltip: context.l10n.searchHint,
      onPressed: () => _openSearch(context),
    );
  }
}

class _Body extends StatelessWidget {
  const new({required this.horizontalPadding});

  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final units = context.select<AppSettingsCubit, Units>(
      (cubit) => cubit.state.units,
    );

    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, state) => switch (state) {
        FavoritesLoading() => ListView(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          children: [
            const FavoritesHeader(max: AddFavorite.maxFavorites),
            _Skeleton(units: units),
          ],
        ),
        FavoritesLoaded(items: []) => Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: const Align(
                alignment: AlignmentDirectional.centerStart,
                child: FavoritesHeader(count: 0, max: AddFavorite.maxFavorites),
              ),
            ),
            Expanded(
              child: EmptyStateView(
                icon: Icons.star_rounded,
                title: context.l10n.favoritesEmptyTitle,
                body: context.l10n.favoritesEmptyBody,
                primaryAction: (
                  label: context.l10n.searchCity,
                  onPressed: () => _openSearch(context),
                ),
              ),
            ),
          ],
        ),
        FavoritesLoaded(:final items, :final now) => _List(
          items: items,
          now: now,
          units: units,
          horizontalPadding: horizontalPadding,
        ),
      },
    );
  }
}

class _Skeleton extends StatelessWidget {
  const new({required this.units});

  final Units units;

  static const _count = 3;

  @override
  Widget build(BuildContext context) {
    final placeholder = WeatherBundle.placeholder();

    return AppLoader(
      // Bones aren't tappable, and the tile keeps its plain constructor.
      child: IgnorePointer(
        child: Column(
          children: [
            for (var i = 0; i < _count; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s2),
                child: FavoriteCityTile(
                  city: placeholder.city,
                  weather: placeholder,
                  units: units,
                  now: placeholder.fetchedAt,
                  status: FavoriteTileStatus.fresh,
                  index: i,
                  onTap: _noop,
                  onRemove: _noop,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _List extends StatelessWidget {
  const new({
    required this.items,
    required this.now,
    required this.units,
    required this.horizontalPadding,
  });

  final List<FavoriteItem> items;
  final DateTime now;
  final Units units;
  final double horizontalPadding;

  // Keeps the last tile clear of the floating snackbar (a 48 high bar plus its
  // margins).
  static const double _bottomPadding = AppSpacing.s12 + AppSpacing.s10;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FavoritesCubit>();

    return RefreshIndicator(
      onRefresh: cubit.refreshAll,
      child: ReorderableListView.builder(
        // The handle on each tile starts the drag.
        buildDefaultDragHandles: false,
        // A short list can still be pulled to refresh.
        physics: const AlwaysScrollableScrollPhysics(),
        header: FavoritesHeader(
          count: items.length,
          max: AddFavorite.maxFavorites,
        ),
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          0,
          horizontalPadding,
          _bottomPadding,
        ),
        itemCount: items.length,
        onReorderItem: (oldIndex, newIndex) =>
            unawaited(cubit.reorder(oldIndex, newIndex)),
        proxyDecorator: (child, index, animation) =>
            _DragProxy(animation: animation, child: child),
        itemBuilder: (context, index) {
          final item = items[index];
          final city = item.favorite.city;
          return Padding(
            key: ValueKey(('item', city.lat, city.lon)),
            padding: const EdgeInsets.only(bottom: AppSpacing.s2),
            child: Dismissible(
              key: ValueKey(('dismiss', city.lat, city.lon)),
              direction: DismissDirection.endToStart,
              movementDuration: AppDurations.resolve(
                context,
                AppDurations.base,
              ),
              resizeDuration: AppDurations.resolve(context, AppDurations.base),
              background: const _RemoveBackground(),
              onDismissed: (_) => unawaited(cubit.remove(item.favorite)),
              child: FavoriteCityTile(
                city: city,
                weather: item.weather,
                units: units,
                now: now,
                status: item.status,
                index: index,
                onTap: () => unawaited(_open(context, city)),
                onRemove: () => unawaited(cubit.remove(item.favorite)),
              ),
            ),
          );
        },
      ),
    );
  }

  // City weather may have refreshed this city's cache, so the tiles re-read it
  // on return.
  static Future<void> _open(BuildContext context, City city) async {
    final cubit = context.read<FavoritesCubit>();
    final router = context.router;
    await router.push(
      CityWeatherRoute(lat: city.lat, lon: city.lon, city: city),
    );
    if (context.mounted) await cubit.cacheReloaded();
  }
}

class _RemoveBackground extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // The tile's "Remove" action is the accessible path, so this is decoration.
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: AppRadius.borderMd,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s5),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.delete_rounded, color: scheme.onError),
                const SizedBox(width: AppSpacing.s2),
                Text(
                  context.l10n.remove,
                  style: context.text.labelLarge?.copyWith(
                    color: scheme.onError,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The lifted tile while dragging (DESIGN.md §5.4): `shadow-float`, a 1.02
/// scale and a `border-strong` outline. With reduce motion on, it doesn't
/// scale.
class _DragProxy extends StatelessWidget {
  const new({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  static const double _dragScale = 1.02;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = AppDurations.fastCurve.transform(animation.value);
        return Transform.scale(
          scale: reduceMotion ? 1 : lerpDouble(1, _dragScale, t),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AppRadius.borderMd,
              boxShadow: context.shadows.float,
              border: Border.all(color: Theme.of(context).colorScheme.outline),
            ),
            child: Material(type: MaterialType.transparency, child: child),
          ),
        );
      },
      child: child,
    );
  }
}

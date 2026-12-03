import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_breakpoints.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/app_error_view.dart';
import 'package:weather_app/core/widgets/app_loader.dart';
import 'package:weather_app/core/widgets/app_snack_bar.dart';
import 'package:weather_app/core/widgets/confirm_dialog.dart';
import 'package:weather_app/core/widgets/empty_state_view.dart';
import 'package:weather_app/core/widgets/error_action.dart';
import 'package:weather_app/core/widgets/failure_context.dart';
import 'package:weather_app/core/widgets/section_header.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/domain/entities/recent_search.dart';
import 'package:weather_app/features/search/domain/entities/search_purpose.dart';
import 'package:weather_app/features/search/presentation/bloc/search_bloc.dart';
import 'package:weather_app/features/search/presentation/bloc/search_event.dart';
import 'package:weather_app/features/search/presentation/bloc/search_state.dart';
import 'package:weather_app/features/search/presentation/widgets/city_result_tile.dart';
import 'package:weather_app/features/search/presentation/widgets/city_search_field.dart';
import 'package:weather_app/features/search/presentation/widgets/recent_search_tile.dart';
import 'package:weather_app/features/search/presentation/widgets/search_offline_notice.dart';

/// City search (F6, DESIGN.md §5.3 and §6.7).
///
/// In [SearchPurpose.browse] a picked city opens City weather. In
/// [SearchPurpose.pickHomeCity] the page pops with the picked [City] through
/// `context.router.maybePop<City>(city)`, and the caller saves it as the home
/// city. Debounce and cancellation live in `SearchBloc`.
@RoutePage()
class SearchPage extends StatelessWidget {
  /// Creates the search page for [purpose].
  const new({this.purpose = SearchPurpose.browse, super.key});

  /// What picking a city does.
  final SearchPurpose purpose;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SearchBloc>()..add(const SearchEvent.started()),
      child: _SearchView(purpose: purpose),
    );
  }
}

class _SearchView extends StatefulWidget {
  const new({required this.purpose});

  final SearchPurpose purpose;

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String text) =>
      context.read<SearchBloc>().add(SearchEvent.queryChanged(text));

  // TextField.onChanged doesn't fire for controller.clear(), so the empty
  // query is sent here.
  void _onClear() {
    _controller.clear();
    _focusNode.requestFocus();
    _onChanged('');
  }

  void _onBack() => unawaited(context.router.maybePop());

  void _onCityPicked(City city) {
    context.read<SearchBloc>().add(SearchEvent.resultSelected(city));
    // Navigation doesn't wait for the save: a failed save must never block it.
    switch (widget.purpose) {
      case SearchPurpose.browse:
        unawaited(
          context.router.push(
            CityWeatherRoute(lat: city.lat, lon: city.lon, city: city),
          ),
        );
      case SearchPurpose.pickHomeCity:
        unawaited(context.router.maybePop<City>(city));
    }
  }

  void _onErrorAction(ErrorAction action, String query) {
    switch (action) {
      case ErrorAction.retry:
        _onChanged(query);
      case ErrorAction.search:
        _focusNode.requestFocus();
      case ErrorAction.requestLocationPermission ||
          ErrorAction.enableLocationService ||
          ErrorAction.openAppSettings:
        // Location failures can't come from a name search.
        break;
    }
  }

  Future<void> _onClearAll(int count) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.clearRecentsTitle,
      body: l10n.clearRecentsBody(count: count),
      confirmLabel: l10n.clear,
    );
    if (confirmed && mounted) {
      context.read<SearchBloc>().add(const SearchEvent.recentsCleared());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SearchBloc, SearchState>(
      listenWhen: (previous, current) =>
          previous != current &&
          switch (current) {
            SearchIdle(:final notice) => notice != null,
            SearchInitial() ||
            SearchLoading() ||
            SearchResults() ||
            SearchNoResults() ||
            SearchOffline() ||
            SearchFailure() => false,
          },
      listener: (context, state) =>
          showAppSnackBar(context, context.l10n.errorGenericTitle),
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = AppBreakpoints.windowSizeOf(constraints.maxWidth);
              final content = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.purpose == SearchPurpose.pickHomeCity)
                    const _PickHomeHeader(),
                  CitySearchField(
                    controller: _controller,
                    focusNode: _focusNode,
                    onChanged: _onChanged,
                    onClear: _onClear,
                    onBack: _onBack,
                  ),
                  Expanded(
                    child: _SearchBody(
                      onCityPicked: _onCityPicked,
                      onClearAll: (count) => unawaited(_onClearAll(count)),
                      onErrorAction: _onErrorAction,
                    ),
                  ),
                ],
              );
              return switch (size) {
                WindowSizeClass.compact => content,
                WindowSizeClass.medium || WindowSizeClass.expanded => Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppBreakpoints.pagePadding(size),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppBreakpoints.maxContentWidth,
                      ),
                      child: content,
                    ),
                  ),
                ),
              };
            },
          ),
        ),
      ),
    );
  }
}

/// The title and helper shown above the field when picking a home city.
class _PickHomeHeader extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      // The left inset lines the text up with the field, after the back button.
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s12 + AppSpacing.s1,
        AppSpacing.s4,
        AppSpacing.s4,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(l10n.chooseYourCity, style: context.text.titleLarge),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(
            l10n.chooseCityHelper,
            style: context.text.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// What sits under the field for each [SearchState].
class _SearchBody extends StatelessWidget {
  const new({
    required this.onCityPicked,
    required this.onClearAll,
    required this.onErrorAction,
  });

  final ValueChanged<City> onCityPicked;
  final ValueChanged<int> onClearAll;
  final void Function(ErrorAction action, String query) onErrorAction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<SearchBloc, SearchState>(
      builder: (context, state) => switch (state) {
        SearchInitial() => const SizedBox.shrink(),
        SearchIdle(recents: []) => EmptyStateView(
          icon: Icons.search_rounded,
          title: l10n.searchEmptyTitle,
          body: l10n.searchEmptyBody,
        ),
        SearchIdle(:final recents) => _RecentsList(
          recents: recents,
          showClearAll: true,
          onCityPicked: onCityPicked,
          onClearAll: onClearAll,
        ),
        SearchLoading() => const _LoadingList(),
        SearchResults(:final query, :final cities) => ListView(
          children: [
            for (final city in cities)
              CityResultTile(
                city: city,
                query: query,
                onTap: () => onCityPicked(city),
              ),
          ],
        ),
        SearchNoResults(:final query) => EmptyStateView(
          icon: Icons.search_off_rounded,
          title: l10n.searchNoResultsTitle(query: query),
          body: l10n.searchNoResultsBody,
        ),
        SearchOffline(:final recents) => _RecentsList(
          recents: recents,
          showClearAll: false,
          showOfflineNotice: true,
          onCityPicked: onCityPicked,
          onClearAll: onClearAll,
        ),
        SearchFailure(:final query, :final failure) => AppErrorView(
          failure: failure,
          failureContext: FailureContext.search,
          onAction: (action) => onErrorAction(action, query),
        ),
      },
    );
  }
}

/// The recent searches with their header, optionally under the offline
/// notice.
class _RecentsList extends StatelessWidget {
  const new({
    required this.recents,
    required this.showClearAll,
    required this.onCityPicked,
    required this.onClearAll,
    this.showOfflineNotice = false,
  });

  final List<RecentSearch> recents;
  final bool showClearAll;
  final bool showOfflineNotice;
  final ValueChanged<City> onCityPicked;
  final ValueChanged<int> onClearAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      children: [
        if (showOfflineNotice) const SearchOfflineNotice(),
        if (recents.isNotEmpty) ...[
          if (showOfflineNotice) const SizedBox(height: AppSpacing.s4),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s4,
              AppSpacing.s2,
              AppSpacing.s4,
              0,
            ),
            child: SectionHeader(
              title: l10n.recentSearches,
              actionLabel: showClearAll ? l10n.clearAll : null,
              onAction: showClearAll ? () => onClearAll(recents.length) : null,
            ),
          ),
          for (final recent in recents)
            RecentSearchTile(
              recent: recent,
              onTap: () => onCityPicked(recent.city),
            ),
        ],
      ],
    );
  }
}

/// Three skeleton result tiles while a search runs.
class _LoadingList extends StatelessWidget {
  const new();

  static const _skeletonCount = 3;
  static const _placeholderCity = City(
    name: 'Placeholder',
    state: 'Placeholder state',
    country: 'XX',
    lat: 0,
    lon: 0,
  );

  @override
  Widget build(BuildContext context) {
    // Scrolls so it can't overflow at large text.
    return SingleChildScrollView(
      child: AppLoader(
        child: Column(
          children: [
            for (var i = 0; i < _skeletonCount; i++)
              const CityResultTile(
                city: _placeholderCity,
                query: '',
                onTap: _noop,
              ),
          ],
        ),
      ),
    );
  }
}

void _noop() {}

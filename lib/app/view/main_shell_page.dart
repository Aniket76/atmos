import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/view/adaptive_scaffold.dart';

/// The app's main shell: the Home, Favourites and Settings tabs inside an
/// [AdaptiveScaffold] (DESIGN.md §6.3).
@RoutePage()
class MainShellPage extends StatelessWidget {
  /// Creates the main shell.
  const new({super.key});

  @override
  Widget build(BuildContext context) => AutoTabsRouter(
    routes: const [HomeRoute(), FavoritesRoute(), SettingsRoute()],
    builder: (context, child) {
      final tabs = AutoTabsRouter.of(context);
      return AdaptiveScaffold(
        selectedIndex: tabs.activeIndex,
        onDestinationSelected: tabs.setActiveIndex,
        child: child,
      );
    },
  );
}

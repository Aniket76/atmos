import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/tokens/app_breakpoints.dart';
import 'package:weather_app/core/l10n/l10n.dart';

/// The shell's frame: a bottom navigation bar on phones and a navigation
/// rail from 600 dp, extended from 1200 dp (DESIGN.md §5.1, §3.10).
///
/// It branches on width, never on `Platform`. All styling comes from the
/// `navigationBarTheme` and `navigationRailTheme` in `AppTheme`.
class AdaptiveScaffold extends StatelessWidget {
  /// Creates the frame around [child], with [selectedIndex] highlighted.
  const new({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.child,
    super.key,
  });

  /// The active tab: 0 Home, 1 Favourites, 2 Settings.
  final int selectedIndex;

  /// Called with the tapped tab's index.
  final ValueChanged<int> onDestinationSelected;

  /// The active tab's page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = [
      (icon: Icons.home_rounded, label: l10n.tabHome),
      (icon: Icons.star_rounded, label: l10n.tabFavorites),
      (icon: Icons.settings_rounded, label: l10n.tabSettings),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return switch (AppBreakpoints.windowSizeOf(width)) {
          WindowSizeClass.compact => Scaffold(
            body: child,
            bottomNavigationBar: NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              destinations: [
                for (final tab in tabs)
                  NavigationDestination(icon: Icon(tab.icon), label: tab.label),
              ],
            ),
          ),
          WindowSizeClass.medium || WindowSizeClass.expanded => Scaffold(
            body: Row(
              children: [
                SafeArea(
                  right: false,
                  child: NavigationRail(
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onDestinationSelected,
                    extended: AppBreakpoints.isRailExtended(width),
                    // The theme sets `all`, and an extended rail asserts
                    // unless the label type is `none`.
                    labelType: AppBreakpoints.isRailExtended(width)
                        ? NavigationRailLabelType.none
                        : null,
                    destinations: [
                      for (final tab in tabs)
                        NavigationRailDestination(
                          icon: Icon(tab.icon),
                          label: Text(tab.label),
                        ),
                    ],
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        };
      },
    );
  }
}

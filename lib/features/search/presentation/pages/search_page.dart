import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/domain/entities/search_purpose.dart';

/// City search (F6).
///
/// Placeholder until Phase 6 builds the screen (DESIGN.md §5.3, §6.7). In
/// [SearchPurpose.pickHomeCity] it pops with the picked [City] through
/// `context.router.maybePop<City>(city)`; the caller pushes it with
/// `push<City>` and saves it. The app bar's back button lets the user leave it
/// until then.
@RoutePage()
class SearchPage extends StatelessWidget {
  /// Creates the search page for [purpose].
  const new({this.purpose = SearchPurpose.browse, super.key});

  /// What picking a city does.
  final SearchPurpose purpose;

  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar());
}

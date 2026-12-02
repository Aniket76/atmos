// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i4;
import 'package:flutter/material.dart' as _i5;
import 'package:weather_app/app/view/main_shell_page.dart' as _i1;
import 'package:weather_app/features/onboarding/presentation/pages/onboarding_page.dart'
    as _i2;
import 'package:weather_app/features/search/domain/entities/search_purpose.dart'
    as _i6;
import 'package:weather_app/features/search/presentation/pages/search_page.dart'
    as _i3;

/// generated route for
/// [_i1.MainShellPage]
class MainShellRoute extends _i4.PageRouteInfo<void> {
  const MainShellRoute({List<_i4.PageRouteInfo>? children})
    : super(MainShellRoute.name, initialChildren: children);

  static const String name = 'MainShellRoute';

  static _i4.PageInfo page = _i4.PageInfo(
    name,
    builder: (data) {
      return const _i1.MainShellPage();
    },
  );
}

/// generated route for
/// [_i2.OnboardingPage]
class OnboardingRoute extends _i4.PageRouteInfo<OnboardingRouteArgs> {
  OnboardingRoute({
    required _i5.VoidCallback onComplete,
    _i5.Key? key,
    List<_i4.PageRouteInfo>? children,
  }) : super(
         OnboardingRoute.name,
         args: OnboardingRouteArgs(onComplete: onComplete, key: key),
         initialChildren: children,
       );

  static const String name = 'OnboardingRoute';

  static _i4.PageInfo page = _i4.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<OnboardingRouteArgs>();
      return _i2.OnboardingPage(onComplete: args.onComplete, key: args.key);
    },
  );
}

class OnboardingRouteArgs {
  const OnboardingRouteArgs({required this.onComplete, this.key});

  final _i5.VoidCallback onComplete;

  final _i5.Key? key;

  @override
  String toString() {
    return 'OnboardingRouteArgs{onComplete: $onComplete, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OnboardingRouteArgs) return false;
    return onComplete == other.onComplete && key == other.key;
  }

  @override
  int get hashCode => onComplete.hashCode ^ key.hashCode;
}

/// generated route for
/// [_i3.SearchPage]
class SearchRoute extends _i4.PageRouteInfo<SearchRouteArgs> {
  SearchRoute({
    _i6.SearchPurpose purpose = _i6.SearchPurpose.browse,
    _i5.Key? key,
    List<_i4.PageRouteInfo>? children,
  }) : super(
         SearchRoute.name,
         args: SearchRouteArgs(purpose: purpose, key: key),
         initialChildren: children,
       );

  static const String name = 'SearchRoute';

  static _i4.PageInfo page = _i4.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SearchRouteArgs>(
        orElse: () => const SearchRouteArgs(),
      );
      return _i3.SearchPage(purpose: args.purpose, key: args.key);
    },
  );
}

class SearchRouteArgs {
  const SearchRouteArgs({this.purpose = _i6.SearchPurpose.browse, this.key});

  final _i6.SearchPurpose purpose;

  final _i5.Key? key;

  @override
  String toString() {
    return 'SearchRouteArgs{purpose: $purpose, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SearchRouteArgs) return false;
    return purpose == other.purpose && key == other.key;
  }

  @override
  int get hashCode => purpose.hashCode ^ key.hashCode;
}

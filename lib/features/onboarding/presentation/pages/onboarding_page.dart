import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/app/router/app_router.gr.dart';
import 'package:weather_app/app/theme/extensions/condition_tint.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_breakpoints.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/app_button.dart';
import 'package:weather_app/core/widgets/error_action.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:weather_app/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:weather_app/features/onboarding/presentation/widgets/location_access_sheet.dart';
import 'package:weather_app/features/search/domain/entities/search_purpose.dart';
import 'package:weather_app/gen/assets.gen.dart';

/// The first-launch screen that asks for location, or a home city instead
/// (F2, DESIGN.md §6.2).
@RoutePage()
class OnboardingPage extends StatelessWidget {
  /// Creates the onboarding page.
  const new({required this.onComplete, super.key});

  /// Called once when onboarding finishes. The guard passes `resolver.next`,
  /// which resumes the pending navigation to the main shell (F1
  /// `redirectUntil`).
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<OnboardingCubit>(),
    child: _OnboardingView(onComplete: onComplete),
  );
}

class _OnboardingView extends StatefulWidget {
  const new({required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  void _onState(BuildContext context, OnboardingState state) {
    // BlocListener fires only on a state change, so a rebuild never calls
    // onComplete twice (auto_route asserts if the resolver resumes twice).
    switch (state) {
      case OnboardingLocationBlocked(:final failure):
        unawaited(_showSheet(failure));
      case OnboardingCompleted():
        widget.onComplete();
      case OnboardingIdle() || OnboardingRequestingLocation():
        break;
    }
  }

  Future<void> _showSheet(Failure failure) async {
    final cubit = context.read<OnboardingCubit>();
    final action = await showLocationAccessSheet(context, failure: failure);
    if (!mounted) return;
    switch (action) {
      case ErrorAction.openAppSettings:
        unawaited(cubit.openAppSettings());
      case ErrorAction.enableLocationService:
        unawaited(cubit.openLocationSettings());
      case ErrorAction.search:
        await _pickHomeCity();
      // This sheet never offers retry or a new permission request; null
      // means it was dismissed.
      case ErrorAction.retry || ErrorAction.requestLocationPermission || null:
        break;
    }
  }

  Future<void> _pickHomeCity() async {
    final cubit = context.read<OnboardingCubit>();
    final city = await context.router.push<City>(
      SearchRoute(purpose: SearchPurpose.pickHomeCity),
    );
    if (!mounted || city == null) return;
    unawaited(cubit.homeCityPicked(city));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OnboardingCubit, OnboardingState>(
      listener: _onState,
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => _OnboardingLayout(
              padding: _horizontalPadding(
                AppBreakpoints.windowSizeOf(constraints.maxWidth),
              ),
              onSearch: () => unawaited(_pickHomeCity()),
            ),
          ),
        ),
      ),
    );
  }
}

/// Onboarding uses 24 on phones, not the usual 16 page padding (DESIGN.md
/// §6.2).
double _horizontalPadding(WindowSizeClass sizeClass) => switch (sizeClass) {
  WindowSizeClass.compact || WindowSizeClass.medium => AppSpacing.s6,
  WindowSizeClass.expanded => AppSpacing.s8,
};

/// One centred column, at most `maxContentWidth` wide. When it fits, the
/// illustration takes the spare height; when it doesn't (large text, small
/// phones), the illustration drops to its minimum and the page scrolls.
class _OnboardingLayout extends StatelessWidget {
  const new({required this.padding, required this.onSearch});

  final double padding;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.maxContentWidth,
        ),
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  padding,
                  AppSpacing.s6,
                  padding,
                  AppSpacing.s8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Expanded(child: _Illustration()),
                    const SizedBox(height: AppSpacing.s6),
                    const _Header(),
                    const SizedBox(height: AppSpacing.s6),
                    _Actions(onSearch: onSearch),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The clear-day panel with a weather icon.
///
/// The condition tint is a deliberate exception to the hero-only rule
/// (DESIGN.md §6.2). Phase 8 swaps the static icon for a Lottie animation.
class _Illustration extends StatelessWidget {
  const new();

  /// The weather icon's size.
  static const double iconSize = 160;

  /// The smallest the panel gets: the icon plus breathing room.
  static const double minHeight = iconSize + AppSpacing.s8 * 2;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: minHeight),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.conditions.of(ConditionTintKey.clearDay).container,
          borderRadius: AppRadius.borderXl,
        ),
        child: Center(
          child: Assets.icons.weather.partlyCloudyDay.svg(
            width: iconSize,
            height: iconSize,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.onboardingTitle, style: context.text.displaySmall),
        ),
        const SizedBox(height: AppSpacing.s3),
        Text(
          l10n.onboardingBody,
          style: context.text.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const new({required this.onSearch});

  final VoidCallback onSearch;

  static bool _isRequesting(OnboardingState state) => switch (state) {
    OnboardingRequestingLocation() => true,
    OnboardingIdle() ||
    OnboardingLocationBlocked() ||
    OnboardingCompleted() => false,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlocBuilder<OnboardingCubit, OnboardingState>(
          buildWhen: (previous, current) =>
              _isRequesting(previous) != _isRequesting(current),
          builder: (context, state) => AppButton.primary(
            label: l10n.onboardingUseLocation,
            icon: Icons.my_location_rounded,
            expanded: true,
            isLoading: _isRequesting(state),
            onPressed: () =>
                unawaited(context.read<OnboardingCubit>().useMyLocation()),
          ),
        ),
        const SizedBox(height: AppSpacing.s3),
        AppButton.secondary(
          label: l10n.onboardingSearchInstead,
          expanded: true,
          onPressed: onSearch,
        ),
        const SizedBox(height: AppSpacing.s3),
        Text(
          l10n.onboardingPrivacyNote,
          style: context.text.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

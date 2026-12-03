import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/core/widgets/offline_banner.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_cubit.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_state.dart';

/// Shows the app-wide offline strip (DESIGN.md §5.1) above every route.
///
/// `App` puts it in `MaterialApp.builder`, inside `FlavorBanner`, so it stays
/// put across pushes and above sheets and dialogs. While the strip shows, it
/// takes the status bar's place in the layout, so routes aren't padded twice.
class OfflineBannerHost extends StatelessWidget {
  /// Wraps [child], the navigator, with the strip.
  const new({required this.child, super.key});

  /// The routes.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Unknown and online both hide it: an online start never flashes it.
    final offline = context.select<ConnectivityCubit, bool>(
      (cubit) => cubit.state is ConnectivityOffline,
    );
    final media = MediaQuery.of(context);
    final theme = Theme.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: offline ? 1 : 0),
      // Same timing as OfflineBanner's slide, so the inset handover and the
      // strip move together (zero under reduce motion).
      duration: AppDurations.resolve(context, AppDurations.base),
      curve: AppDurations.baseCurve,
      child: child,
      builder: (context, t, route) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatusBarFill(
            height: media.padding.top * t,
            brightness: theme.brightness,
          ),
          // Above the navigator there is no Material, so the strip's text
          // would inherit WidgetsApp's error style.
          Material(
            type: MaterialType.transparency,
            child: OfflineBanner(visible: offline),
          ),
          Expanded(
            child: MediaQuery(
              data: media.copyWith(
                padding: media.padding.copyWith(
                  top: media.padding.top * (1 - t),
                ),
                viewPadding: media.viewPadding.copyWith(
                  top: media.viewPadding.top * (1 - t),
                ),
              ),
              child: route!,
            ),
          ),
        ],
      ),
    );
  }
}

/// The status-bar area above the strip: page background, with the status-bar
/// icons following the theme because the route's app bar no longer sits
/// under them.
class _StatusBarFill extends StatelessWidget {
  const new({required this.height, required this.brightness});

  final double height;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: brightness == Brightness.light
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surface,
        child: SizedBox(height: height),
      ),
    );
  }
}

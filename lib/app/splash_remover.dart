import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:weather_app/app/native_splash.dart';

/// Removes the native splash once, after the start route's first frame.
///
/// The router pushes the start route only after its guards resolve, so the
/// splash never gives way to an empty navigator (F1). Later pushes, nested
/// navigators and theme rebuilds never remove it again.
class SplashRemover {
  /// Creates a remover for [_splash].
  new(this._splash);

  final NativeSplash _splash;
  bool _scheduled = false;

  /// A fresh observer for one navigator.
  ///
  /// auto_route asks for observers again for every nested navigator, and one
  /// observer can't watch two navigators, so each gets its own while the
  /// one-shot flag lives here.
  NavigatorObserver newObserver() => _RemoveOnFirstPush(_onRoutePushed);

  void _onRoutePushed() {
    if (_scheduled) return;
    _scheduled = true;
    // After the frame that lays out the route, so it's ready when shown. The
    // push may come from an async guard with no frame pending, so ask for one.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _splash.remove())
      ..ensureVisualUpdate();
  }
}

class _RemoveOnFirstPush extends AutoRouterObserver {
  new(this._onPush);

  final VoidCallback _onPush;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _onPush();
}

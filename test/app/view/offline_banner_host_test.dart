import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/app/view/adaptive_scaffold.dart';
import 'package:weather_app/app/view/offline_banner_host.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/offline_banner.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_cubit.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_state.dart';

import '../../helpers/connectivity_helper.dart';

const _statusBar = 24.0;
const _enText = "You're offline · Showing saved weather";
const _hiText = 'आप ऑफ़लाइन हैं · सहेजा गया मौसम दिख रहा है';

/// Reads the route's top inset, the way a page's AppBar would.
class _Probe extends StatelessWidget {
  const new(this.onBuild);

  final void Function(double padding, double viewPadding) onBuild;

  @override
  Widget build(BuildContext context) {
    onBuild(
      MediaQuery.paddingOf(context).top,
      MediaQuery.viewPaddingOf(context).top,
    );
    return const SizedBox.expand(key: Key('route'));
  }
}

void main() {
  late StreamController<ConnectivityState> states;
  late double probePadding;
  late double probeViewPadding;

  setUp(() {
    states = StreamController<ConnectivityState>.broadcast();
    probePadding = -1;
    probeViewPadding = -1;
  });

  tearDown(() => states.close());

  Future<void> pumpHost(
    WidgetTester tester, {
    ConnectivityState initial = const ConnectivityState.unknown(),
    ThemeData? theme,
    Locale locale = const Locale('en'),
    double textScale = 1,
    bool disableAnimations = false,
    Size size = const Size(390, 844),
    Widget? home,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: _statusBar)
      ..viewPadding = const FakeViewPadding(top: _statusBar);
    addTearDown(tester.view.reset);
    final cubit = connectivityCubitWith(initial, changes: states.stream);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.light(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: disableAnimations,
          ),
          child: BlocProvider<ConnectivityCubit>.value(
            value: cubit,
            child: OfflineBannerHost(child: child!),
          ),
        ),
        home:
            home ??
            _Probe((padding, view) {
              probePadding = padding;
              probeViewPadding = view;
            }),
      ),
    );
  }

  double bannerHeight(WidgetTester tester) =>
      tester.getSize(find.byType(OfflineBanner)).height;

  group('OfflineBannerHost', () {
    testWidgets('hides the strip while unknown', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpHost(tester);

      expect(bannerHeight(tester), 0);
      expect(find.bySemanticsLabel(_enText), findsNothing);
      expect(probePadding, _statusBar);
      handle.dispose();
    });

    testWidgets('hides the strip while online', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpHost(tester, initial: const ConnectivityState.online());

      expect(bannerHeight(tester), 0);
      expect(find.bySemanticsLabel(_enText), findsNothing);
      expect(probePadding, _statusBar);
      handle.dispose();
    });

    testWidgets('shows the strip under the status-bar area while offline', (
      tester,
    ) async {
      await pumpHost(tester, initial: const ConnectivityState.offline());
      await tester.pumpAndSettle();

      final strip = tester.getRect(find.byType(OfflineBanner));
      expect(strip.top, _statusBar);
      expect(strip.height, greaterThanOrEqualTo(OfflineBanner.minHeight));
      expect(probePadding, 0);
      expect(probeViewPadding, 0);
      expect(find.text(_enText), findsOneWidget);
    });

    testWidgets('restores the route inset when the network returns', (
      tester,
    ) async {
      await pumpHost(tester, initial: const ConnectivityState.offline());
      await tester.pumpAndSettle();

      states.add(const ConnectivityState.online());
      await tester.pumpAndSettle();

      expect(probePadding, _statusBar);
      expect(bannerHeight(tester), 0);
    });

    testWidgets('moves the inset with the slide', (tester) async {
      await pumpHost(tester, initial: const ConnectivityState.online());
      states.add(const ConnectivityState.offline());
      await tester.pump();
      await tester.pump(AppDurations.base ~/ 2);

      final strip = bannerHeight(tester);
      expect(strip, greaterThan(0));
      expect(strip, lessThan(OfflineBanner.minHeight));
      expect(probePadding, inExclusiveRange(0, _statusBar));
      final fill = tester
          .getRect(find.byType(OfflineBannerHost))
          .top; // host starts at the top edge
      expect(fill, 0);
      final routeTop = tester.getTopLeft(find.byKey(const Key('route'))).dy;
      // Fill + strip sit above the route, and the route's own inset is what
      // is left of the status bar: the total top never drops below it.
      expect(routeTop + probePadding, greaterThanOrEqualTo(_statusBar));
    });

    testWidgets('switches at once under disableAnimations', (tester) async {
      await pumpHost(
        tester,
        initial: const ConnectivityState.online(),
        disableAnimations: true,
      );
      states.add(const ConnectivityState.offline());
      await tester.pump();
      await tester.pump();

      expect(
        bannerHeight(tester),
        greaterThanOrEqualTo(OfflineBanner.minHeight),
      );
      expect(probePadding, 0);
    });

    testWidgets('announces once per offline transition', (tester) async {
      final announcements = <Object?>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, (
            message,
          ) async {
            announcements.add(message);
            return null;
          });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<dynamic>(
              SystemChannels.accessibility,
              null,
            ),
      );
      await pumpHost(tester, initial: const ConnectivityState.online());

      Future<int> change(ConnectivityState state) async {
        final before = announcements.length;
        states.add(state);
        await tester.pumpAndSettle();
        return announcements.length - before;
      }

      expect(await change(const ConnectivityState.offline()), 1);
      expect(await change(const ConnectivityState.online()), 0);
      expect(await change(const ConnectivityState.offline()), 1);
    });

    testWidgets('shows Hindi text', (tester) async {
      await pumpHost(
        tester,
        initial: const ConnectivityState.offline(),
        locale: const Locale('hi'),
      );
      await tester.pumpAndSettle();

      expect(find.text(_hiText), findsOneWidget);
    });

    testWidgets('draws the strip text without the fallback underline', (
      tester,
    ) async {
      await pumpHost(tester, initial: const ConnectivityState.offline());
      await tester.pumpAndSettle();

      final text = tester.widget<RichText>(
        find.descendant(
          of: find.byType(OfflineBanner),
          matching: find.byWidgetPredicate(
            (w) => w is RichText && w.text.toPlainText() == _enText,
          ),
        ),
      );
      final decoration = text.text.style?.decoration;
      expect(decoration == null || decoration == TextDecoration.none, isTrue);
    });

    for (final width in [700.0, 1194.0]) {
      testWidgets('puts the strip above the rail at $width', (tester) async {
        await pumpHost(
          tester,
          initial: const ConnectivityState.offline(),
          size: Size(width, 834),
          home: AdaptiveScaffold(
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            child: const SizedBox.expand(),
          ),
        );
        await tester.pumpAndSettle();

        final strip = tester.getRect(find.byType(OfflineBanner));
        final rail = tester.getRect(find.byType(NavigationRail));
        expect(strip.width, width);
        expect(strip.bottom, lessThanOrEqualTo(rail.top));
      });
    }

    testWidgets('spans the full width at 390', (tester) async {
      await pumpHost(tester, initial: const ConnectivityState.offline());
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(OfflineBanner)).width, 390);
    });

    for (final (size, scale) in [
      (const Size(390, 844), 1.3),
      (const Size(390, 844), 1.6),
      (const Size(320, 568), 2.0),
    ]) {
      testWidgets('grows and does not overflow at text scale $scale on '
          '${size.width}', (tester) async {
        await pumpHost(
          tester,
          initial: const ConnectivityState.offline(),
          size: size,
          textScale: scale,
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(bannerHeight(tester), greaterThanOrEqualTo(36));
        if (scale == 2.0) expect(bannerHeight(tester), greaterThan(36));
      });
    }

    for (final (name, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      testWidgets('uses the bg fill and matching status-bar icons ($name)', (
        tester,
      ) async {
        await pumpHost(
          tester,
          initial: const ConnectivityState.offline(),
          theme: theme,
        );
        await tester.pumpAndSettle();

        final box = tester.widget<ColoredBox>(
          find
              .descendant(
                of: find.byType(OfflineBannerHost),
                matching: find.byType(ColoredBox),
              )
              .first,
        );
        expect(box.color, theme.colorScheme.surface);
        final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
        );
        expect(
          region.value,
          theme.brightness == Brightness.light
              ? SystemUiOverlayStyle.dark
              : SystemUiOverlayStyle.light,
        );
      });

      testWidgets('meets the contrast guideline ($name)', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpHost(
          tester,
          initial: const ConnectivityState.offline(),
          theme: theme,
        );
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  });
}

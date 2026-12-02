import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/extensions/app_colors.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/core/widgets/offline_banner.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('OfflineBanner', () {
    const message = "You're offline · Showing saved weather";

    Widget subject({required bool visible}) =>
        Column(children: [OfflineBanner(visible: visible)]);

    double bannerHeight(WidgetTester tester) =>
        tester.getSize(find.byType(OfflineBanner)).height;

    testWidgets('shows the offline strip at 36 dp when visible', (
      tester,
    ) async {
      await tester.pumpApp(subject(visible: true));
      await tester.pumpAndSettle();

      expect(find.text(message), findsOneWidget);
      expect(find.byIcon(Icons.cloud_off_rounded), findsOneWidget);
      expect(bannerHeight(tester), OfflineBanner.minHeight);
      expect(
        tester.getSize(find.byIcon(Icons.cloud_off_rounded)).width,
        OfflineBanner.iconSize,
      );
    });

    for (final (name, theme, colors) in [
      ('light', AppTheme.light(), AppColors.light),
      ('dark', AppTheme.dark(), AppColors.dark),
    ]) {
      testWidgets('uses the offline colours ($name)', (tester) async {
        await tester.pumpApp(subject(visible: true), theme: theme);

        final box = tester.widget<ColoredBox>(
          find.descendant(
            of: find.byType(OfflineBanner),
            matching: find.byType(ColoredBox),
          ),
        );
        expect(box.color, colors.offline);
        expect(
          tester.widget<Text>(find.text(message)).style?.color,
          colors.onOffline,
        );
        expect(
          tester.widget<Icon>(find.byIcon(Icons.cloud_off_rounded)).color,
          colors.onOffline,
        );
      });
    }

    testWidgets('takes no space and is hidden from screen readers when '
        'not visible', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(subject(visible: false));
      await tester.pumpAndSettle();

      expect(bannerHeight(tester), 0);
      expect(find.bySemanticsLabel(message), findsNothing);
      handle.dispose();
    });

    testWidgets('slides in over motion-base', (tester) async {
      await tester.pumpApp(subject(visible: false));
      await tester.pumpApp(subject(visible: true));

      await tester.pump(AppDurations.base ~/ 2);
      final midway = bannerHeight(tester);
      expect(midway, greaterThan(0));
      expect(midway, lessThan(OfflineBanner.minHeight));

      await tester.pump(AppDurations.base);
      expect(bannerHeight(tester), OfflineBanner.minHeight);
    });

    testWidgets('appears at once when animations are disabled', (tester) async {
      await tester.pumpApp(subject(visible: false), disableAnimations: true);
      await tester.pumpApp(subject(visible: true), disableAnimations: true);
      await tester.pump();

      expect(bannerHeight(tester), OfflineBanner.minHeight);
    });

    testWidgets('grows with the text scale instead of clipping', (
      tester,
    ) async {
      await tester.pumpApp(subject(visible: true), textScale: 2);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(bannerHeight(tester), greaterThan(OfflineBanner.minHeight));
    });

    group('announcement', () {
      testWidgets('is made once when it starts visible', (tester) async {
        await tester.pumpApp(subject(visible: true));
        await tester.pump();

        final announcements = tester.takeAnnouncements();
        expect(announcements, hasLength(1));
        expect(announcements.single.message, message);
        expect(announcements.single.textDirection, TextDirection.ltr);

        await tester.pumpApp(subject(visible: true));
        await tester.pump();
        expect(tester.takeAnnouncements(), isEmpty);
      });

      testWidgets('is made each time it goes from hidden to visible', (
        tester,
      ) async {
        await tester.pumpApp(subject(visible: false));
        await tester.pump();
        expect(tester.takeAnnouncements(), isEmpty);

        await tester.pumpApp(subject(visible: true));
        await tester.pump();
        expect(tester.takeAnnouncements(), hasLength(1));

        await tester.pumpApp(subject(visible: false));
        await tester.pump();
        expect(tester.takeAnnouncements(), isEmpty);

        await tester.pumpApp(subject(visible: true));
        await tester.pump();
        expect(tester.takeAnnouncements(), hasLength(1));
      });

      testWidgets('is not repeated when the theme changes', (tester) async {
        await tester.pumpApp(subject(visible: true));
        await tester.pump();
        expect(tester.takeAnnouncements(), hasLength(1));

        await tester.pumpApp(subject(visible: true), theme: AppTheme.dark());
        await tester.pump();
        expect(tester.takeAnnouncements(), isEmpty);
      });
    });
  });
}

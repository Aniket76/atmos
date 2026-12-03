import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/core/widgets/app_button.dart';
import 'package:weather_app/core/widgets/empty_state_view.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('EmptyStateView', () {
    EmptyStateView subject({
      StateViewAction? primary,
      StateViewAction? secondary,
      String? hint,
      bool isPrimaryLoading = false,
    }) {
      return EmptyStateView(
        icon: Icons.star_rounded,
        title: 'No favourite cities yet',
        body: 'Save cities to check their weather at a glance.',
        primaryAction: primary,
        secondaryAction: secondary,
        hint: hint,
        isPrimaryLoading: isPrimaryLoading,
      );
    }

    testWidgets('shows the primary button loading when isPrimaryLoading is '
        'set', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        subject(
          primary: (label: 'Enable', onPressed: () => taps++),
          isPrimaryLoading: true,
        ),
      );

      expect(
        tester.widget<AppButton>(find.byType(AppButton)).isLoading,
        isTrue,
      );
      await tester.tap(find.byType(AppButton), warnIfMissed: false);
      expect(taps, 0);
    });

    testWidgets('shows the icon in a 120 surface-2 circle', (tester) async {
      await tester.pumpApp(subject());

      final icon = tester.widget<Icon>(find.byIcon(Icons.star_rounded));
      expect(icon.size, EmptyStateView.iconSize);
      expect(icon.color, AppTheme.lightScheme.onSurfaceVariant);

      final well = find.ancestor(
        of: find.byIcon(Icons.star_rounded),
        matching: find.byType(Container),
      );
      expect(tester.getSize(well), const Size.square(120));
      final decoration =
          tester.widget<Container>(well).decoration! as BoxDecoration;
      expect(decoration.color, AppTheme.lightScheme.surfaceContainer);
      expect(decoration.shape, BoxShape.circle);
    });

    testWidgets('shows the title as a header and the body muted', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(subject());

      expect(
        tester.getSemantics(find.text('No favourite cities yet')),
        matchesSemantics(label: 'No favourite cities yet', isHeader: true),
      );
      final body = tester.widget<Text>(
        find.text('Save cities to check their weather at a glance.'),
      );
      expect(body.style?.color, AppTheme.lightScheme.onSurfaceVariant);
      handle.dispose();
    });

    testWidgets('has no buttons or hint unless given', (tester) async {
      await tester.pumpApp(subject());

      expect(find.byType(AppButton), findsNothing);
      expect(find.byType(Text), findsNWidgets(2));
    });

    testWidgets('shows the hint under the body', (tester) async {
      await tester.pumpApp(subject(hint: 'A dev hint'));

      expect(find.text('A dev hint'), findsOneWidget);
    });

    testWidgets('draws primary and secondary actions and calls them', (
      tester,
    ) async {
      final taps = <String>[];
      await tester.pumpApp(
        subject(
          primary: (label: 'Enable location', onPressed: () => taps.add('p')),
          secondary: (label: 'Search a city', onPressed: () => taps.add('s')),
        ),
      );

      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.byType(OutlinedButton), findsOneWidget);
      await tester.tap(find.text('Enable location'));
      await tester.tap(find.text('Search a city'));
      expect(taps, ['p', 's']);
    });

    testWidgets('centres the content and caps its width at 320', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(1194, 834));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpApp(
        subject(primary: (label: 'Search a city', onPressed: () {})),
      );

      expect(
        tester.getSize(find.byType(FilledButton)).width,
        EmptyStateView.maxContentWidth,
      );
      final title = tester.getCenter(find.text('No favourite cities yet'));
      expect(title.dx, 1194 / 2);
    });

    testWidgets('scrolls instead of overflowing at 2.0× text scale', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 480));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpApp(
        subject(
          primary: (label: 'Enable location', onPressed: () {}),
          secondary: (label: 'Search a city', onPressed: () {}),
          hint: 'A dev hint',
        ),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('takes its content height in an unbounded parent', (
      tester,
    ) async {
      await tester.pumpApp(ListView(children: [subject()]));

      expect(tester.takeException(), isNull);
      expect(find.text('No favourite cities yet'), findsOneWidget);
    });
  });
}

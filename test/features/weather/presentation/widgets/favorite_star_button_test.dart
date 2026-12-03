import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/extensions/app_colors.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/features/weather/presentation/widgets/favorite_star_button.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  Widget star({
    bool isFavorite = false,
    bool isAtLimit = false,
    VoidCallback? onPressed,
  }) => Center(
    child: FavoriteStarButton(
      isFavorite: isFavorite,
      isAtLimit: isAtLimit,
      onPressed: onPressed,
    ),
  );

  Color? iconColor(WidgetTester tester) => tester
      .widget<IconButton>(find.byType(IconButton))
      .style
      ?.foregroundColor
      ?.resolve({});

  group('FavoriteStarButton', () {
    for (final (name, theme, colors) in [
      ('light', AppTheme.light(), AppColors.light),
      ('dark', AppTheme.dark(), AppColors.dark),
    ]) {
      testWidgets(
        'shows an ink outline star with "Add to favourites" when not a '
        'favourite ($name)',
        (tester) async {
          await tester.pumpApp(star(onPressed: () {}), theme: theme);

          expect(find.byIcon(Icons.star_outline_rounded), findsOneWidget);
          expect(find.byTooltip('Add to favourites'), findsOneWidget);
          expect(iconColor(tester), theme.colorScheme.onSurface);
        },
      );

      testWidgets(
        'shows a sun filled star with "Remove from favourites" when a '
        'favourite ($name)',
        (tester) async {
          await tester.pumpApp(
            star(isFavorite: true, onPressed: () {}),
            theme: theme,
          );

          expect(find.byIcon(Icons.star_rounded), findsOneWidget);
          expect(find.byTooltip('Remove from favourites'), findsOneWidget);
          expect(iconColor(tester), colors.sun);
        },
      );

      testWidgets(
        'shows an ink-faint outline star at the limit and stays enabled '
        '($name)',
        (tester) async {
          var taps = 0;
          await tester.pumpApp(
            star(isAtLimit: true, onPressed: () => taps++),
            theme: theme,
          );

          expect(find.byIcon(Icons.star_outline_rounded), findsOneWidget);
          expect(iconColor(tester), colors.inkFaint);
          await tester.tap(find.byType(IconButton));
          expect(taps, 1);
        },
      );
    }

    testWidgets('is one semantics node: button, label and toggled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(star(isFavorite: true, onPressed: () {}));

      expect(
        tester.getSemantics(find.byType(FavoriteStarButton)),
        matchesSemantics(
          label: 'Remove from favourites',
          isButton: true,
          hasToggledState: true,
          isToggled: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('is not toggled when it is not a favourite', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(star(onPressed: () {}));

      expect(
        tester.getSemantics(find.byType(FavoriteStarButton)),
        matchesSemantics(
          label: 'Add to favourites',
          isButton: true,
          hasToggledState: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('is disabled when onPressed is null', (tester) async {
      await tester.pumpApp(star());

      expect(
        tester.widget<IconButton>(find.byType(IconButton)).onPressed,
        isNull,
      );
    });

    testWidgets('has a 48 × 48 hit area', (tester) async {
      await tester.pumpApp(star(onPressed: () {}));

      expect(tester.getSize(find.byType(IconButton)), const Size.square(48));
    });

    testWidgets('bounces when isFavorite changes', (tester) async {
      await tester.pumpApp(star(onPressed: () {}));
      await tester.pumpApp(star(isFavorite: true, onPressed: () {}));

      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        FavoriteStarButton.bounceScale,
      );

      await tester.pump(AppDurations.fast);
      await tester.pump(AppDurations.fast);

      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
    });

    testWidgets('does not bounce with animations disabled', (tester) async {
      await tester.pumpApp(star(onPressed: () {}), disableAnimations: true);
      await tester.pumpApp(
        star(isFavorite: true, onPressed: () {}),
        disableAnimations: true,
      );

      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
    });

    testWidgets('uses Hindi tooltips under hi', (tester) async {
      await tester.pumpApp(star(onPressed: () {}), locale: const Locale('hi'));

      expect(find.byTooltip('पसंदीदा में जोड़ें'), findsOneWidget);
    });
  });
}

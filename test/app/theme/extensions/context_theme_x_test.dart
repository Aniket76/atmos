import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/extensions/app_colors.dart';
import 'package:weather_app/app/theme/extensions/app_shadows.dart';
import 'package:weather_app/app/theme/extensions/aqi_colors.dart';
import 'package:weather_app/app/theme/extensions/condition_colors.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';

void main() {
  group('ContextThemeX', () {
    Future<BuildContext> pumpWith(WidgetTester tester, ThemeData theme) async {
      late BuildContext captured;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              captured = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      return captured;
    }

    testWidgets('exposes the light extensions under the light theme', (
      tester,
    ) async {
      final context = await pumpWith(tester, AppTheme.light());

      expect(context.colors, same(AppColors.light));
      expect(context.conditions, same(ConditionColors.light));
      expect(context.aqi, same(AqiColors.light));
      expect(context.shadows, same(AppShadows.light));
      expect(context.text, Theme.of(context).textTheme);
    });

    testWidgets('exposes the dark extensions under the dark theme', (
      tester,
    ) async {
      final context = await pumpWith(tester, AppTheme.dark());

      expect(context.colors, same(AppColors.dark));
      expect(context.conditions, same(ConditionColors.dark));
      expect(context.aqi, same(AqiColors.dark));
      expect(context.shadows, same(AppShadows.dark));
    });
  });
}

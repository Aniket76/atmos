import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/extensions/app_colors.dart';
import 'package:weather_app/app/theme/extensions/app_shadows.dart';
import 'package:weather_app/app/theme/extensions/aqi_colors.dart';
import 'package:weather_app/app/theme/extensions/condition_colors.dart';
import 'package:weather_app/app/theme/tokens/app_palette.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_typography.dart';
import 'package:weather_app/gen/fonts.gen.dart';

const Set<WidgetState> _selected = {WidgetState.selected};
const Set<WidgetState> _idle = {};

void main() {
  group('AppTheme', () {
    test('light and dark have matching brightness', () {
      expect(AppTheme.light().brightness, Brightness.light);
      expect(AppTheme.dark().brightness, Brightness.dark);
    });

    group('ColorScheme follows DESIGN.md §4.2', () {
      test('light', () {
        final s = AppTheme.light().colorScheme;
        expect(s.surface, AppPalette.bgLight);
        expect(s.surfaceContainerLowest, AppPalette.surfaceLight);
        expect(s.surfaceContainer, AppPalette.surface2Light);
        expect(s.surfaceContainerHigh, AppPalette.surface3Light);
        expect(s.onSurface, AppPalette.inkLight);
        expect(s.onSurfaceVariant, AppPalette.inkMutedLight);
        expect(s.outline, AppPalette.borderStrongLight);
        expect(s.outlineVariant, AppPalette.borderLight);
        expect(s.primary, AppPalette.primaryLight);
        expect(s.onPrimary, AppPalette.onPrimaryLight);
        expect(s.primaryContainer, AppPalette.primaryContainerLight);
        expect(s.onPrimaryContainer, AppPalette.onPrimaryContainerLight);
        expect(s.error, AppPalette.dangerLight);
        expect(s.onError, AppPalette.onDangerLight);
        expect(s.scrim, AppPalette.scrimLight);
        expect(s.inverseSurface, AppPalette.inkLight);
        expect(s.onInverseSurface, AppPalette.bgLight);
      });

      test('dark', () {
        final s = AppTheme.dark().colorScheme;
        expect(s.surface, AppPalette.bgDark);
        expect(s.surfaceContainerLowest, AppPalette.surfaceDark);
        expect(s.surfaceContainer, AppPalette.surface2Dark);
        expect(s.surfaceContainerHigh, AppPalette.surface3Dark);
        expect(s.onSurface, AppPalette.inkDark);
        expect(s.onSurfaceVariant, AppPalette.inkMutedDark);
        expect(s.outline, AppPalette.borderStrongDark);
        expect(s.outlineVariant, AppPalette.borderDark);
        expect(s.primary, AppPalette.primaryDark);
        expect(s.onPrimary, AppPalette.onPrimaryDark);
        expect(s.primaryContainer, AppPalette.primaryContainerDark);
        expect(s.onPrimaryContainer, AppPalette.onPrimaryContainerDark);
        expect(s.error, AppPalette.dangerDark);
        expect(s.onError, AppPalette.onDangerDark);
        expect(s.scrim, AppPalette.scrimDark);
        expect(s.inverseSurface, AppPalette.inkDark);
        expect(s.onInverseSurface, AppPalette.bgDark);
      });

      test('secondary reuses primary so Material defaults stay on-palette', () {
        final s = AppTheme.light().colorScheme;
        expect(s.secondary, s.primary);
        expect(s.secondaryContainer, s.primaryContainer);
      });
    });

    test('registers every Atmos extension for its brightness', () {
      final light = AppTheme.light();
      final dark = AppTheme.dark();
      expect(light.extension<AppColors>(), same(AppColors.light));
      expect(light.extension<ConditionColors>(), same(ConditionColors.light));
      expect(light.extension<AqiColors>(), same(AqiColors.light));
      expect(light.extension<AppShadows>(), same(AppShadows.light));
      expect(dark.extension<AppColors>(), same(AppColors.dark));
      expect(dark.extension<ConditionColors>(), same(ConditionColors.dark));
      expect(dark.extension<AqiColors>(), same(AqiColors.dark));
      expect(dark.extension<AppShadows>(), same(AppShadows.dark));
    });

    group('text theme', () {
      final theme = AppTheme.light();
      final text = theme.textTheme;

      void expectStyle(TextStyle? actual, TextStyle token) {
        expect(actual?.fontFamily, token.fontFamily);
        expect(actual?.fontSize, token.fontSize);
        expect(actual?.height, token.height);
        expect(actual?.fontWeight, token.fontWeight);
        expect(actual?.letterSpacing, token.letterSpacing);
        expect(actual?.fontFamilyFallback, AppTextStyles.fontFamilyFallback);
      }

      test('maps the Atmos scale onto Material slots', () {
        expectStyle(text.displaySmall, AppTextStyles.display);
        expectStyle(text.headlineSmall, AppTextStyles.headline);
        expectStyle(text.titleLarge, AppTextStyles.titleLarge);
        expectStyle(text.titleMedium, AppTextStyles.title);
        expectStyle(text.bodyLarge, AppTextStyles.bodyLarge);
        expectStyle(text.bodyMedium, AppTextStyles.body);
        expectStyle(text.bodySmall, AppTextStyles.caption);
        expectStyle(text.labelLarge, AppTextStyles.label);
        expectStyle(text.labelSmall, AppTextStyles.overline);
      });

      test('slots outside the scale still use Mukta with the fallback', () {
        for (final style in [
          text.displayLarge,
          text.displayMedium,
          text.headlineLarge,
          text.headlineMedium,
          text.titleSmall,
          text.labelMedium,
        ]) {
          expect(style?.fontFamily, FontFamily.mukta);
          expect(style?.fontFamilyFallback, AppTextStyles.fontFamilyFallback);
        }
      });

      test('every slot is coloured ink', () {
        for (final style in [
          text.displaySmall,
          text.headlineSmall,
          text.titleMedium,
          text.bodyMedium,
          text.bodySmall,
          text.labelSmall,
        ]) {
          expect(style?.color, theme.colorScheme.onSurface);
        }
        expect(AppTheme.dark().textTheme.bodyMedium?.color, AppPalette.inkDark);
      });

      test('temperature styles use Anek with tabular figures', () {
        for (final style in [
          AppTextStyles.tempHero,
          AppTextStyles.tempLarge,
          AppTextStyles.tempTile,
        ]) {
          expect(style.fontFamily, FontFamily.anekLatin);
          expect(style.fontFamilyFallback, AppTextStyles.fontFamilyFallback);
          expect(style.fontFeatures, [const FontFeature.tabularFigures()]);
        }
        expect(AppTextStyles.tempHero.fontSize, 96);
        expect(AppTextStyles.tempLarge.fontSize, 40);
        expect(AppTextStyles.tempTile.fontSize, 28);
        expect(AppTextStyles.tempTile.height, 32 / 28);
      });
    });

    group('component themes', () {
      final theme = AppTheme.light();
      final scheme = theme.colorScheme;

      test('app bar is flat on bg with a title-lg title', () {
        expect(theme.appBarTheme.backgroundColor, scheme.surface);
        expect(theme.appBarTheme.scrolledUnderElevation, 0);
        expect(theme.appBarTheme.titleTextStyle, theme.textTheme.titleLarge);
      });

      test('buttons are stadium-shaped with a 48 dp minimum', () {
        for (final style in [
          theme.filledButtonTheme.style!,
          theme.outlinedButtonTheme.style!,
          theme.textButtonTheme.style!,
        ]) {
          expect(style.shape?.resolve(_idle), const StadiumBorder());
          expect(style.minimumSize?.resolve(_idle), const Size(48, 48));
          expect(style.textStyle?.resolve(_idle), theme.textTheme.labelLarge);
        }
        expect(
          theme.outlinedButtonTheme.style!.side?.resolve(_idle)?.color,
          scheme.outline,
        );
      });

      test('cards are flat surface with a 1 dp border and radius-lg', () {
        final card = theme.cardTheme;
        expect(card.color, scheme.surfaceContainerLowest);
        expect(card.elevation, 0);
        expect(
          card.shape,
          RoundedRectangleBorder(
            borderRadius: AppRadius.borderLg,
            side: BorderSide(color: scheme.outlineVariant),
          ),
        );
      });

      test('navigation bar and rail use a primary-container indicator', () {
        final bar = theme.navigationBarTheme;
        // 72, not the canvas's earlier 80: decided in specs/phase-2-core.md
        // (Q2-A2).
        expect(AppTheme.navigationBarHeight, 72);
        expect(bar.height, AppTheme.navigationBarHeight);
        expect(bar.backgroundColor, scheme.surfaceContainerLowest);
        expect(bar.indicatorColor, scheme.primaryContainer);
        final selectedLabel = bar.labelTextStyle?.resolve(_selected);
        expect(selectedLabel?.fontWeight, FontWeight.w700);
        expect(selectedLabel?.color, scheme.onSurface);
        expect(
          bar.labelTextStyle?.resolve(_idle)?.color,
          scheme.onSurfaceVariant,
        );
        expect(
          bar.iconTheme?.resolve(_selected)?.color,
          scheme.onPrimaryContainer,
        );
        expect(bar.iconTheme?.resolve(_idle)?.color, scheme.onSurfaceVariant);

        final rail = theme.navigationRailTheme;
        expect(rail.indicatorColor, scheme.primaryContainer);
        expect(rail.labelType, NavigationRailLabelType.all);
        expect(rail.selectedLabelTextStyle?.fontWeight, FontWeight.w700);
        expect(rail.unselectedIconTheme?.color, scheme.onSurfaceVariant);
      });

      test('bottom sheets have radius-xl top corners and a drag handle', () {
        final sheet = theme.bottomSheetTheme;
        expect(
          sheet.shape,
          const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
        );
        expect(sheet.showDragHandle, isTrue);
        expect(sheet.dragHandleSize, AppTheme.dragHandleSize);
        expect(sheet.dragHandleColor, scheme.outline);
        expect(sheet.modalBarrierColor, scheme.scrim);
      });

      test('dialogs use radius-lg and title-lg', () {
        expect(
          theme.dialogTheme.shape,
          const RoundedRectangleBorder(borderRadius: AppRadius.borderLg),
        );
        expect(theme.dialogTheme.titleTextStyle, theme.textTheme.titleLarge);
      });

      test('snackbars float on the inverse surface with radius-md', () {
        final snack = theme.snackBarTheme;
        expect(snack.behavior, SnackBarBehavior.floating);
        expect(snack.backgroundColor, scheme.inverseSurface);
        expect(snack.contentTextStyle?.color, scheme.onInverseSurface);
        expect(snack.actionTextColor, scheme.inversePrimary);
        expect(
          snack.shape,
          const RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
        );
      });

      test('inputs are filled surface-2 pills with a 2 dp primary focus', () {
        final input = theme.inputDecorationTheme;
        expect(input.filled, isTrue);
        expect(input.fillColor, scheme.surfaceContainer);
        expect(input.enabledBorder?.borderSide, BorderSide.none);
        expect(input.focusedBorder?.borderSide.color, scheme.primary);
        expect(input.focusedBorder?.borderSide.width, 2);
      });

      test('list tiles are at least 56 high with title / body styles', () {
        final tile = theme.listTileTheme;
        expect(tile.minTileHeight, 56);
        expect(tile.titleTextStyle, theme.textTheme.titleMedium);
        expect(tile.subtitleTextStyle?.color, scheme.onSurfaceVariant);
      });

      test('switches and radios use primary when selected', () {
        final switches = theme.switchTheme;
        expect(switches.trackColor?.resolve(_selected), scheme.primary);
        expect(
          switches.trackColor?.resolve(_idle),
          scheme.surfaceContainerHigh,
        );
        expect(switches.thumbColor?.resolve(_selected), scheme.onPrimary);
        expect(switches.thumbColor?.resolve(_idle), scheme.outline);
        expect(
          switches.trackOutlineColor?.resolve(_selected),
          Colors.transparent,
        );
        expect(switches.trackOutlineColor?.resolve(_idle), scheme.outline);

        final radio = theme.radioTheme;
        expect(radio.fillColor?.resolve(_selected), scheme.primary);
        expect(radio.fillColor?.resolve(_idle), scheme.outline);
      });

      test('dividers and progress indicators use tokens', () {
        expect(theme.dividerTheme.color, scheme.outlineVariant);
        expect(theme.dividerTheme.thickness, 1);
        expect(theme.progressIndicatorTheme.color, scheme.primary);
        expect(
          theme.progressIndicatorTheme.linearTrackColor,
          scheme.surfaceContainer,
        );
      });

      test('tap targets are padded to 48 dp on every platform', () {
        expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);
      });
    });
  });

  group('focus ring (DESIGN.md §7)', () {
    for (final (name, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      final scheme = theme.colorScheme;
      const focused = {WidgetState.focused};

      void expectRing(BorderSide? side) {
        expect(side, isNotNull, reason: name);
        expect(side!.color, scheme.primary, reason: name);
        expect(side.width, AppTheme.focusRingWidth, reason: name);
        expect(side.strokeAlign, BorderSide.strokeAlignOutside, reason: name);
      }

      test('$name button themes draw a 2 dp primary ring when focused', () {
        final sides = [
          theme.filledButtonTheme.style!.side!,
          theme.outlinedButtonTheme.style!.side!,
          theme.textButtonTheme.style!.side!,
          theme.iconButtonTheme.style!.side!,
        ];
        for (final side in sides) {
          expectRing(side.resolve(focused));
        }
      });

      test('$name filled, text and icon buttons have no side when idle', () {
        expect(theme.filledButtonTheme.style!.side!.resolve(_idle), isNull);
        expect(theme.textButtonTheme.style!.side!.resolve(_idle), isNull);
        expect(theme.iconButtonTheme.style!.side!.resolve(_idle), isNull);
      });

      test('$name outlined button keeps its 1 dp outline when idle', () {
        final side = theme.outlinedButtonTheme.style!.side!.resolve(_idle)!;
        expect(side.color, scheme.outline);
        expect(side.width, 1);
      });

      test('$name focusColor is primary at the focus overlay opacity', () {
        expect(
          theme.focusColor,
          scheme.primary.withValues(alpha: AppTheme.focusOverlayOpacity),
        );
      });
    }
  });
}

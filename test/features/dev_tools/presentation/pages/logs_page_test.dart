import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/features/dev_tools/presentation/pages/logs_page.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  late Talker talker;

  setUp(() {
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    ThemeData? theme,
    Locale locale = const Locale('en'),
  }) => tester.pumpApp(
    RepositoryProvider<AppLogger>.value(
      value: AppLogger(talker),
      child: const LogsPage(),
    ),
    theme: theme,
    locale: locale,
  );

  group('LogsPage', () {
    testWidgets('shows a message logged through the app Talker', (
      tester,
    ) async {
      talker.info('hello logs');

      await pumpPage(tester);
      await tester.pump();

      expect(find.textContaining('hello logs'), findsWidgets);
    });

    testWidgets('titles the page "Logs"', (tester) async {
      await pumpPage(tester);

      expect(find.text('Logs'), findsOneWidget);
    });

    testWidgets('shows "Logs" in Hindi too', (tester) async {
      await pumpPage(tester, locale: const Locale('hi'));

      expect(find.text('लॉग'), findsOneWidget);
    });

    for (final (name, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      testWidgets('colours the screen from Atmos tokens in $name', (
        tester,
      ) async {
        await pumpPage(tester, theme: theme);

        final context = tester.element(find.byType(TalkerScreen));
        final scheme = Theme.of(context).colorScheme;
        final screen = tester.widget<TalkerScreen>(find.byType(TalkerScreen));
        final colors = screen.theme.logColors;
        expect(screen.theme.backgroundColor, scheme.surface);
        expect(screen.theme.cardColor, scheme.surfaceContainerLowest);
        expect(screen.theme.textColor, scheme.onSurface);
        expect(colors[TalkerKey.error], scheme.error);
        expect(colors[TalkerKey.httpError], scheme.error);
        expect(colors[TalkerKey.warning], context.colors.warning);
        expect(colors[TalkerKey.info], scheme.onSurface);
        expect(colors[TalkerKey.debug], scheme.onSurfaceVariant);
        expect(colors[TalkerKey.httpRequest], scheme.primary);
        expect(colors[TalkerKey.route], scheme.primary);
        expect(colors[TalkerKey.blocEvent], context.colors.success);
      });
    }

    testWidgets('uses a monospace text theme', (tester) async {
      await pumpPage(tester);

      final context = tester.element(find.byType(TalkerScreen));
      expect(Theme.of(context).textTheme.bodyMedium?.fontFamily, 'monospace');
    });
  });
}

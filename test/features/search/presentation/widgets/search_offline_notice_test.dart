import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/features/search/presentation/widgets/search_offline_notice.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows the offline title and body', (tester) async {
    await tester.pumpApp(const SearchOfflineNotice());

    expect(find.text("Can't search while offline"), findsOneWidget);
    expect(
      find.text('Your recent cities still open with their saved weather.'),
      findsOneWidget,
    );
  });

  testWidgets('is a live region', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(const SearchOfflineNotice());

    final node = tester.getSemantics(find.byType(SearchOfflineNotice));

    expect(node, isSemantics(isLiveRegion: true));
    handle.dispose();
  });

  testWidgets('does not overflow at text scale 2.0 on 320 wide', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpApp(const SearchOfflineNotice(), textScale: 2);

    expect(tester.takeException(), isNull);
  });

  testWidgets('renders in dark', (tester) async {
    await tester.pumpApp(const SearchOfflineNotice(), theme: AppTheme.dark());

    expect(find.byType(SearchOfflineNotice), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

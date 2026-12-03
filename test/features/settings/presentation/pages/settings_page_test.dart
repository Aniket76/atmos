import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/settings/presentation/pages/settings_page.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('builds', (tester) async {
    await tester.pumpApp(const SettingsPage());

    expect(find.byType(SettingsPage), findsOneWidget);
  });
}

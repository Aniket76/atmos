import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/favorites/presentation/pages/favorites_page.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('builds', (tester) async {
    await tester.pumpApp(const FavoritesPage());

    expect(find.byType(FavoritesPage), findsOneWidget);
  });
}

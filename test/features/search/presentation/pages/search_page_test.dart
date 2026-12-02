import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/search/domain/entities/search_purpose.dart';
import 'package:weather_app/features/search/presentation/pages/search_page.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  group('SearchPage', () {
    test('defaults to the browse purpose', () {
      expect(const SearchPage().purpose, SearchPurpose.browse);
    });

    testWidgets('renders a page with a back-capable app bar', (tester) async {
      await tester.pumpApp(
        const SearchPage(purpose: SearchPurpose.pickHomeCity),
      );

      expect(find.byType(AppBar), findsOneWidget);
    });
  });
}

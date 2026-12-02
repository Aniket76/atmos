import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/font_licenses.dart';
import 'package:weather_app/gen/fonts.gen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(LicenseRegistry.reset);

  test('registers the OFL for every bundled font family', () async {
    registerFontLicenses();

    final entries = await LicenseRegistry.licenses.toList();
    final byFamily = {
      for (final entry in entries)
        for (final package in entry.packages) package: entry,
    };

    for (final family in [
      FontFamily.anekLatin,
      FontFamily.anekDevanagari,
      FontFamily.mukta,
    ]) {
      final entry = byFamily[family];
      expect(entry, isNotNull, reason: family);
      final text = entry!.paragraphs.map((p) => p.text).join(' ');
      expect(text, contains('SIL OPEN FONT LICENSE'), reason: family);
    }
  });
}

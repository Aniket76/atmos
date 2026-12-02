import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:weather_app/gen/assets.gen.dart';
import 'package:weather_app/gen/fonts.gen.dart';

/// Adds the SIL Open Font License of every bundled font to the
/// [LicenseRegistry], so it appears on the licences page.
///
/// The OFL requires the licence to travel with the fonts. Registration is
/// lazy: the files are only read when the licences page is opened.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    final licenses = Assets.fonts.licenses;
    final entries = <(String, String)>[
      (FontFamily.anekLatin, licenses.oflAnekLatin),
      (FontFamily.anekDevanagari, licenses.oflAnekDevanagari),
      (FontFamily.mukta, licenses.oflMukta),
    ];
    for (final (family, asset) in entries) {
      final text = await rootBundle.loadString(asset);
      yield LicenseEntryWithLineBreaks([family], text);
    }
  });
}

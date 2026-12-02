import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/tokens/app_palette.dart';

/// The `flutter_native_splash:` block of pubspec.yaml as `path: value`
/// pairs (`android_12.color`, …).
///
/// A small line scan instead of a YAML parser, which would be a new
/// dependency. Enough for the flat, two-level block this file owns.
Map<String, String> _splashConfig() {
  final lines = File('pubspec.yaml').readAsLinesSync();
  final start = lines.indexOf('flutter_native_splash:');
  if (start == -1) throw StateError('pubspec has no flutter_native_splash');

  final config = <String, String>{};
  String? parent;
  for (final line in lines.skip(start + 1)) {
    if (line.trim().isEmpty) continue;
    if (!line.startsWith(' ')) break;
    final nested = line.startsWith('    ');
    final [key, value] = line.trim().split(RegExp(r':\s*'));
    if (!nested) parent = value.isEmpty ? key : null;
    // A parent key is kept too (empty value), so its presence can be checked.
    final path = nested ? '$parent.$key' : key;
    config[path] = value.replaceAll('"', '');
  }
  return config;
}

String _hex(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

void main() {
  final config = _splashConfig();

  group('native splash config', () {
    test('splash light colours equal AppPalette.bgLight', () {
      expect(config['color'], _hex(AppPalette.bgLight));
      expect(config['android_12.color'], _hex(AppPalette.bgLight));
    });

    test('splash dark colours equal AppPalette.bgDark', () {
      expect(config['color_dark'], _hex(AppPalette.bgDark));
      expect(config['android_12.color_dark'], _hex(AppPalette.bgDark));
    });

    test('splash images exist on disk', () {
      for (final key in ['image', 'android_12.image']) {
        expect(config[key], isNotNull, reason: key);
        expect(File(config[key]!).existsSync(), isTrue, reason: config[key]);
      }
    });

    test('the splash config is the same for every flavor', () {
      expect(config, isNot(contains('flavors')));
    });
  });
}

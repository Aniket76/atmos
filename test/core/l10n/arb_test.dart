import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the ARB files themselves: what `flutter gen-l10n` doesn't enforce.
///
/// Every `app_*.arb` in the folder is checked, so a new locale is covered
/// without touching this file.
void main() {
  const arbDir = 'lib/core/l10n/arb';
  const templateLocale = 'en';

  final files = {
    for (final file in Directory(arbDir).listSync().whereType<File>())
      if (file.path.endsWith('.arb'))
        _localeOf(file.path):
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
  };
  final template = files[templateLocale]!;
  final translations = {
    for (final entry in files.entries)
      if (entry.key != templateLocale) entry.key: entry.value,
  };
  final templateMessages = _messages(template);

  group('ARB files', () {
    test('include the English template and the Hindi translation', () {
      expect(files.keys, unorderedEquals(['en', 'hi']));
    });

    test('declare the locale their file name says', () {
      for (final MapEntry(key: locale, value: arb) in files.entries) {
        expect(arb['@@locale'], locale, reason: 'app_$locale.arb');
      }
    });

    test('translations have exactly the template keys', () {
      for (final MapEntry(key: locale, value: arb) in translations.entries) {
        final keys = _messages(arb).keys.toSet();
        final expected = templateMessages.keys.toSet();
        expect(
          expected.difference(keys),
          isEmpty,
          reason: 'missing in app_$locale.arb',
        );
        expect(
          keys.difference(expected),
          isEmpty,
          reason: 'not in the template, found in app_$locale.arb',
        );
      }
    });

    test('template messages use exactly the placeholders they declare', () {
      for (final MapEntry(:key, value: message) in templateMessages.entries) {
        final metadata = template['@$key'] as Map<String, dynamic>?;
        final declared =
            (metadata?['placeholders'] as Map<String, dynamic>?)?.keys
                .toSet() ??
            const <String>{};
        expect(_arguments(message), declared, reason: key);
      }
    });

    test('translations use the same placeholders as the template', () {
      for (final MapEntry(key: locale, value: arb) in translations.entries) {
        for (final MapEntry(:key, value: message) in _messages(arb).entries) {
          expect(
            _arguments(message),
            _arguments(templateMessages[key]!),
            reason: '$key in app_$locale.arb',
          );
        }
      }
    });

    test('translations take their metadata from the template', () {
      for (final MapEntry(key: locale, value: arb) in translations.entries) {
        final metadata = arb.keys.where(
          (key) => key.startsWith('@') && key != '@@locale',
        );
        expect(metadata, isEmpty, reason: 'app_$locale.arb');
      }
    });
  });

  group('copy rules (DESIGN.md §8.1)', () {
    test('no message has an exclamation mark', () {
      for (final MapEntry(key: locale, value: arb) in files.entries) {
        for (final MapEntry(:key, value: message) in _messages(arb).entries) {
          expect(message, isNot(contains('!')), reason: '$key ($locale)');
        }
      }
    });

    test('titles are one sentence with no closing full stop', () {
      // `.`, `?` and `!` end a sentence, and so does the Hindi danda `।`.
      final secondSentence = RegExp(r'[.?!।]\s+\S');
      for (final MapEntry(key: locale, value: arb) in files.entries) {
        final titles = _messages(arb).entries
            .where((entry) => entry.key.endsWith('Title'));
        expect(titles, isNotEmpty);
        for (final MapEntry(:key, value: title) in titles) {
          final reason = '$key ($locale): "$title"';
          expect(secondSentence.hasMatch(title), isFalse, reason: reason);
          expect(title, isNot(endsWith('.')), reason: reason);
          expect(title, isNot(endsWith('।')), reason: reason);
        }
      }
    });
  });
}

/// `lib/core/l10n/arb/app_hi.arb` → `hi`.
String _localeOf(String path) {
  final name = path.split(Platform.pathSeparator).last;
  return name.substring('app_'.length, name.length - '.arb'.length);
}

/// The translatable messages: every key that isn't `@`-metadata.
Map<String, String> _messages(Map<String, dynamic> arb) => {
  for (final MapEntry(:key, :value) in arb.entries)
    if (!key.startsWith('@')) key: value as String,
};

/// Top-level ICU argument names in [message]: `{temp}` and the `count` of
/// `{count, plural, …}`. Arguments nested inside plural or select branches
/// repeat a top-level one, so they're skipped.
Set<String> _arguments(String message) {
  final names = <String>{};
  final argumentName = RegExp(r'\s*(\w+)\s*[,}]');
  var depth = 0;
  for (var i = 0; i < message.length; i++) {
    switch (message[i]) {
      case '{':
        if (depth == 0) {
          final match = argumentName.matchAsPrefix(message, i + 1);
          if (match != null) names.add(match.group(1)!);
        }
        depth++;
      case '}':
        depth--;
    }
  }
  return names;
}

import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/network/redaction.dart';

void main() {
  group('redactApiKey', () {
    test('hides the key when appid is the first query parameter', () {
      expect(
        redactApiKey('https://api.example.com/x?appid=secret&units=metric'),
        'https://api.example.com/x?appid=***&units=metric',
      );
    });

    test('hides the key when appid comes later in the query', () {
      expect(
        redactApiKey('https://api.example.com/x?q=Pune&appid=secret'),
        'https://api.example.com/x?q=Pune&appid=***',
      );
    });

    test('hides every occurrence, including inside a longer message', () {
      expect(
        redactApiKey(
          'Connection closed, uri = /a?appid=one#top; retry /b?x=1&appid=two',
        ),
        'Connection closed, uri = /a?appid=***#top; retry /b?x=1&appid=***',
      );
    });

    test('leaves text without an appid parameter unchanged', () {
      const text = 'https://api.example.com/x?myappid=1&units=metric';

      expect(redactApiKey(text), text);
    });
  });
}

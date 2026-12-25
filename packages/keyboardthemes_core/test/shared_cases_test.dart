import 'dart:io';

import 'package:keyboardthemes_core/keyboardthemes_core.dart';
import 'package:test/test.dart';

List<List<String>> cases(String name) => [
      for (final line in File('test_cases/$name').readAsLinesSync())
        if (line.isNotEmpty && !line.startsWith('#')) line.split('\t'),
    ];

void main() {
  group('hangul', () {
    for (final [name, keys, text, open] in cases('hangul.tsv')) {
      test(name, () {
        final composer = HangulComposer();
        var done = '';
        for (final rune in keys.runes) {
          final key = String.fromCharCode(rune);
          if (key == '⌫') {
            if (!composer.backspace() && done.isNotEmpty) {
              done = done.substring(0, done.length - 1);
            }
          } else if (key == '␣') {
            done += '${composer.finish()} ';
          } else {
            done += composer.press(key);
          }
        }
        expect(done + composer.composing, text);
        expect(composer.composing, open);
      });
    }
  });

  group('password field', () {
    for (final [name, platform, type, secure, password] in cases(
      'password.tsv',
    )) {
      test('$platform $name', () {
        final result = platform == 'android'
            ? isAndroidPasswordField(int.parse(type))
            : isIosPasswordField(
                secure: secure == 'true',
                contentType: type == '-' ? '' : type,
              );
        expect(result, password == 'true');
      });
    }
  });
}

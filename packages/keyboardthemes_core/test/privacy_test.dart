import 'dart:io';

import 'package:test/test.dart';

/// Guards the promise that typed text is never saved, logged or sent: the
/// keyboard sources may not contain any way to do so.
void main() {
  const banned = {
    '../../android/app/src/main/kotlin': [
      'Log.',
      'println',
      'print(',
      'printStackTrace',
      'SharedPreferences',
      'writeText',
      'writeBytes',
      'OutputStream',
      'FileWriter',
      'java.net',
      'ClipboardManager',
      'getTextBeforeCursor',
      'getTextAfterCursor',
      'getExtractedText',
      'getSelectedText',
    ],
    '../../ios/Keyboard': [
      'print(',
      'NSLog',
      'Logger',
      'os_log',
      'dump(',
      'UserDefaults',
      '.write(',
      'createFile',
      'URLSession',
      'import Network',
      'UIPasteboard',
    ],
  };

  for (final MapEntry(key: folder, value: words) in banned.entries) {
    test('nothing in $folder can keep or send input', () {
      final files = Directory(folder)
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.kt') || f.path.endsWith('.swift'))
          .toList();
      expect(files, isNotEmpty);
      for (final file in files) {
        final source = file.readAsStringSync();
        for (final word in words) {
          expect(source.contains(word), isFalse, reason: '${file.path}: $word');
        }
      }
    });
  }

  test('the release build has no network permission', () {
    final manifest = File('../../android/app/src/main/AndroidManifest.xml');
    expect(manifest.readAsStringSync(), isNot(contains('permission.INTERNET')));
  });
}

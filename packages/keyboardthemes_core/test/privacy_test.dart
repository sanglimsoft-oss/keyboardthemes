import 'dart:io';

import 'package:test/test.dart';

/// Guards the promise that typed text is never saved, logged or sent: the
/// keyboard sources may not contain any way to do so. Reading the field is also
/// banned, apart from the exact expressions in [allowed].
void main() {
  // Each may appear once. Android only checks whether a character is there, so
  // the cursor stops at either end; iOS only checks that the open syllable is
  // still before the cursor, so another character is not deleted.
  const allowed = {
    'KeyboardService.kt': [
      'connection.getTextBeforeCursor(1, 0)',
      'connection.getTextAfterCursor(1, 0)',
    ],
    'KeyboardViewController.swift': [
      '(textDocumentProxy.documentContextBeforeInput ?? "").hasSuffix(open)',
    ],
  };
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
      'documentContext',
      'selectedText',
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
        var source = file.readAsStringSync();
        for (final use in allowed[file.uri.pathSegments.last] ?? <String>[]) {
          source = source.replaceFirst(use, '');
        }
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

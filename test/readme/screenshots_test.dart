// Walks through the screens of the app; the system keyboard itself cannot be
// drawn here. To save them for the README: SHOTS=1 flutter test test/readme
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keyboardthemes/app.dart';
import 'package:keyboardthemes/data/config_controller.dart';
import 'package:keyboardthemes/data/platform.dart';
import 'package:keyboardthemes/data/store.dart';

import 'shot.dart';

class FakePlatform implements KeyboardPlatform {
  @override
  Future<String?> sharedDirectory() async => null;
  @override
  Future<KeyboardStatus?> status() async => (enabled: true, selected: false);
  @override
  Future<void> openSettings() async {}
  @override
  Future<void> showPicker() async {}
  @override
  Future<String?> pickPhoto() async => null;
}

void main() {
  setUpAll(loadShotFonts);

  testWidgets('screenshots', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          platformProvider.overrideWithValue(FakePlatform()),
          storeProvider.overrideWithValue(MemoryStore()),
        ],
        child: const App(locale: Locale('en')),
      ),
    );
    await tester.pumpAndSettle();
    await saveShot(tester, 'themes');

    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Make my own'));
    await tester.pumpAndSettle();
    await saveShot(tester, 'editor');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set up'));
    await tester.pumpAndSettle();
    await saveShot(tester, 'setup');
  });
}

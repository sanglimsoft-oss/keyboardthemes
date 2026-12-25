import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keyboardthemes/app.dart';
import 'package:keyboardthemes/data/config_controller.dart';
import 'package:keyboardthemes/data/platform.dart';
import 'package:keyboardthemes/data/store.dart';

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

Future<MemoryStore> pump(WidgetTester tester, Locale locale) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = MemoryStore();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        platformProvider.overrideWithValue(FakePlatform()),
        storeProvider.overrideWithValue(store),
      ],
      child: App(locale: locale),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

void main() {
  for (final locale in const [Locale('en'), Locale('ko')]) {
    final ko = locale.languageCode == 'ko';
    testWidgets('choose, copy and save a theme ($locale)', (tester) async {
      final store = await pump(tester, locale);
      await tester.tap(find.byType(PopupMenuButton<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(ko ? '복사해서 만들기' : 'Make my own'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ko ? '저장' : 'Save'));
      await tester.pumpAndSettle();
      expect((await store.load()).custom, hasLength(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('phrases, setup and settings fit ($locale)', (tester) async {
      final store = await pump(tester, locale);
      await tester.tap(find.text(ko ? '빠른 문구' : 'Phrases'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ko ? '문구 추가' : 'Add phrase'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'long phrase ' * 20);
      await tester.tap(find.text(ko ? '저장' : 'Save'));
      await tester.pumpAndSettle();
      expect((await store.load()).phrases, hasLength(1));
      await tester.tap(find.text(ko ? '켜기' : 'Set up'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ko ? '숫자 줄' : 'Number row'));
      await tester.pumpAndSettle();
      expect((await store.load()).numberRow, isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}

import 'package:keyboardthemes_core/keyboardthemes_core.dart';
import 'package:test/test.dart';

void main() {
  test('there are at least 30 themes with unique ids', () {
    expect(presetThemes.length, greaterThanOrEqualTo(30));
    expect({for (final t in presetThemes) t.id}.length, presetThemes.length);
  });

  test('config survives a JSON round trip', () {
    final config = const KeyboardConfig(numberRow: true)
        .saveTheme(presetThemes[3].copyWith(id: 'mine', photo: 'a.jpg'))
        .addPhrase('  hello  ');
    final back = KeyboardConfig.fromJson(config.toJson());
    expect(back.theme.id, 'mine');
    expect(back.theme.photo, 'a.jpg');
    expect(back.numberRow, isTrue);
    expect(back.phrases, ['hello']);
  });

  test('removing the selected theme falls back to the first', () {
    final config = const KeyboardConfig()
        .saveTheme(presetThemes[1].copyWith(id: 'mine'))
        .removeTheme('mine');
    expect(config.theme.id, presetThemes.first.id);
  });

  test('damaged parts are reported and the rest is kept', () {
    var broken = false;
    final config = KeyboardConfig.fromJson({
      'custom': [
        {'id': 'x'},
      ],
      'phrases': ['a', 3, ' '],
    }, onBroken: () => broken = true);
    expect(broken, isTrue);
    expect(config.custom, isEmpty);
    expect(config.phrases, ['a']);
  });
}

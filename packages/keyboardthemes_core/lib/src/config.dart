import 'presets.dart';
import 'theme.dart';

/// Everything the app saves and the keyboards read. It holds only what the
/// user set up in the app; the keyboards never write to it.
class KeyboardConfig {
  const KeyboardConfig({
    this.selected = 'paper',
    this.custom = const [],
    this.numberRow = false,
    this.keyPreview = true,
    this.startKorean = false,
    this.phrases = const [],
  });

  final String selected;
  final List<KeyboardTheme> custom;
  final bool numberRow;
  final bool keyPreview;
  final bool startKorean;
  final List<String> phrases;

  static const version = 1;
  static const maxPhrases = 50;
  static const maxPhraseLength = 500;

  KeyboardTheme get theme => [
        ...custom,
        ...presetThemes,
      ].firstWhere((t) => t.id == selected, orElse: () => presetThemes.first);

  KeyboardConfig copyWith({
    String? selected,
    List<KeyboardTheme>? custom,
    bool? numberRow,
    bool? keyPreview,
    bool? startKorean,
    List<String>? phrases,
  }) =>
      KeyboardConfig(
        selected: selected ?? this.selected,
        custom: custom ?? this.custom,
        numberRow: numberRow ?? this.numberRow,
        keyPreview: keyPreview ?? this.keyPreview,
        startKorean: startKorean ?? this.startKorean,
        phrases: phrases ?? this.phrases,
      );

  /// Adds or replaces a user theme and selects it.
  KeyboardConfig saveTheme(KeyboardTheme theme) => copyWith(
        selected: theme.id,
        custom: custom.any((t) => t.id == theme.id)
            ? [for (final t in custom) t.id == theme.id ? theme : t]
            : [...custom, theme],
      );

  KeyboardConfig removeTheme(String id) => copyWith(
        selected: selected == id ? presetThemes.first.id : selected,
        custom: [
          for (final t in custom)
            if (t.id != id) t,
        ],
      );

  /// Ignores blank phrases and phrases beyond [maxPhrases].
  KeyboardConfig addPhrase(String phrase) {
    final text = _trim(phrase);
    if (text.isEmpty || phrases.length >= maxPhrases) return this;
    return copyWith(phrases: [...phrases, text]);
  }

  KeyboardConfig setPhrase(int index, String phrase) {
    final text = _trim(phrase);
    if (text.isEmpty) return this;
    return copyWith(phrases: [...phrases]..[index] = text);
  }

  KeyboardConfig removePhrase(int index) =>
      copyWith(phrases: [...phrases]..removeAt(index));

  /// [to] is the position after the phrase was taken out.
  KeyboardConfig movePhrase(int from, int to) {
    final next = [...phrases];
    final moved = next.removeAt(from);
    next.insert(to, moved);
    return copyWith(phrases: next);
  }

  static String _trim(String phrase) {
    final text = phrase.trim();
    if (text.runes.length <= maxPhraseLength) return text;
    return String.fromCharCodes(text.runes.take(maxPhraseLength));
  }

  Map<String, Object?> toJson() => {
        'version': version,
        'selected': selected,
        'custom': [for (final t in custom) t.toJson()],
        // The keyboards read this and need no list of built-in themes.
        'theme': theme.toJson(),
        'numberRow': numberRow,
        'keyPreview': keyPreview,
        'startKorean': startKorean,
        'phrases': phrases,
      };

  /// Keeps what can be read and reports the rest through [onBroken].
  factory KeyboardConfig.fromJson(Object? json, {void Function()? onBroken}) {
    if (json is! Map) {
      onBroken?.call();
      return const KeyboardConfig();
    }
    final custom = <KeyboardTheme>[];
    final rawCustom = json['custom'];
    if (rawCustom is List) {
      for (final item in rawCustom) {
        try {
          custom.add(KeyboardTheme.fromJson(item));
        } on FormatException {
          onBroken?.call();
        }
      }
    }
    final rawPhrases = json['phrases'];
    final selected = json['selected'];
    return KeyboardConfig(
      selected: selected is String ? selected : 'paper',
      custom: custom,
      numberRow: json['numberRow'] == true,
      keyPreview: json['keyPreview'] != false,
      startKorean: json['startKorean'] == true,
      phrases: [
        if (rawPhrases is List)
          for (final p in rawPhrases)
            if (p is String && p.trim().isNotEmpty) _trim(p),
      ],
    );
  }
}

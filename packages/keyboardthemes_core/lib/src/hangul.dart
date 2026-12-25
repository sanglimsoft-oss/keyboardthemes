/// Two-set (dubeolsik) Hangul composition.
///
/// The Kotlin and Swift keyboards implement the same rules, and all three are
/// tested with `test_cases/hangul.tsv`. Only the syllable being composed is
/// held, in memory; nothing typed is kept after it is committed.
class HangulComposer {
  static const _initials = 'ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ';
  static const _vowels = 'ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ';
  // Index 0 is "no final consonant".
  static const _finals = ' ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ';

  static const _vowelPairs = {
    'ㅗㅏ': 'ㅘ',
    'ㅗㅐ': 'ㅙ',
    'ㅗㅣ': 'ㅚ',
    'ㅜㅓ': 'ㅝ',
    'ㅜㅔ': 'ㅞ',
    'ㅜㅣ': 'ㅟ',
    'ㅡㅣ': 'ㅢ',
  };
  static const _finalPairs = {
    'ㄱㅅ': 'ㄳ',
    'ㄴㅈ': 'ㄵ',
    'ㄴㅎ': 'ㄶ',
    'ㄹㄱ': 'ㄺ',
    'ㄹㅁ': 'ㄻ',
    'ㄹㅂ': 'ㄼ',
    'ㄹㅅ': 'ㄽ',
    'ㄹㅌ': 'ㄾ',
    'ㄹㅍ': 'ㄿ',
    'ㄹㅎ': 'ㅀ',
    'ㅂㅅ': 'ㅄ',
  };

  String _initial = '';
  String _vowel = '';
  String _final = '';

  /// The syllable still open for changes; empty when there is none.
  String get composing {
    if (_vowel.isEmpty) return _initial;
    if (_initial.isEmpty) return _vowel;
    final code = 0xAC00 +
        (_initials.indexOf(_initial) * 21 + _vowels.indexOf(_vowel)) * 28 +
        (_final.isEmpty ? 0 : _finals.indexOf(_final));
    return String.fromCharCode(code);
  }

  static bool isJamo(String key) =>
      key.length == 1 && (_vowels.contains(key) || _isConsonant(key));

  static bool _isConsonant(String key) =>
      _initials.contains(key) || (key != ' ' && _finals.contains(key));

  /// Adds one jamo key and returns the text that became final because of it.
  String press(String jamo) =>
      _vowels.contains(jamo) ? _pressVowel(jamo) : _pressConsonant(jamo);

  String _pressConsonant(String c) {
    if (_vowel.isNotEmpty && _initial.isNotEmpty) {
      if (_final.isEmpty) {
        if (_finals.contains(c)) {
          _final = c;
          return '';
        }
      } else {
        final pair = _finalPairs['$_final$c'];
        if (pair != null) {
          _final = pair;
          return '';
        }
      }
    }
    final done = finish();
    _initial = c;
    return done;
  }

  String _pressVowel(String v) {
    if (_vowel.isEmpty) {
      _vowel = v;
      return '';
    }
    if (_final.isEmpty) {
      final pair = _vowelPairs['$_vowel$v'];
      if (pair != null) {
        _vowel = pair;
        return '';
      }
      final done = finish();
      _vowel = v;
      return done;
    }
    // The final consonant moves on to start the next syllable.
    final split = _split(_finalPairs, _final);
    final moved = split?.$2 ?? _final;
    _final = split?.$1 ?? '';
    final done = finish();
    _initial = moved;
    _vowel = v;
    return done;
  }

  /// Removes the last key of the open syllable. Returns false when there was
  /// no open syllable, so the caller deletes from the text field instead.
  bool backspace() {
    if (_final.isNotEmpty) {
      _final = _split(_finalPairs, _final)?.$1 ?? '';
    } else if (_vowel.isNotEmpty) {
      _vowel = _split(_vowelPairs, _vowel)?.$1 ?? '';
    } else if (_initial.isNotEmpty) {
      _initial = '';
    } else {
      return false;
    }
    return true;
  }

  /// Closes the open syllable and returns it.
  String finish() {
    final done = composing;
    reset();
    return done;
  }

  void reset() {
    _initial = '';
    _vowel = '';
    _final = '';
  }

  static (String, String)? _split(Map<String, String> pairs, String joined) {
    for (final entry in pairs.entries) {
      if (entry.value == joined) return (entry.key[0], entry.key[1]);
    }
    return null;
  }
}

/// Two-set Hangul composition. Same rules as the Dart and Kotlin versions; all
/// are tested with `test_cases/hangul.tsv`. Only the open syllable is held, in
/// memory.
struct HangulComposer {
  private var initial = ""
  private var vowel = ""
  private var final = ""

  private static let initials = Array("ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ").map(String.init)
  private static let vowels = Array("ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ").map(String.init)
  private static let finals = Array(" ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ").map(String.init)
  private static let vowelPairs = [
    "ㅗㅏ": "ㅘ", "ㅗㅐ": "ㅙ", "ㅗㅣ": "ㅚ", "ㅜㅓ": "ㅝ", "ㅜㅔ": "ㅞ", "ㅜㅣ": "ㅟ", "ㅡㅣ": "ㅢ",
  ]
  private static let finalPairs = [
    "ㄱㅅ": "ㄳ", "ㄴㅈ": "ㄵ", "ㄴㅎ": "ㄶ", "ㄹㄱ": "ㄺ", "ㄹㅁ": "ㄻ", "ㄹㅂ": "ㄼ",
    "ㄹㅅ": "ㄽ", "ㄹㅌ": "ㄾ", "ㄹㅍ": "ㄿ", "ㄹㅎ": "ㅀ", "ㅂㅅ": "ㅄ",
  ]

  static func isJamo(_ key: String) -> Bool {
    key != " " && (vowels.contains(key) || initials.contains(key) || finals.contains(key))
  }

  /// The syllable still open for changes; empty when there is none.
  var composing: String {
    if vowel.isEmpty { return initial }
    if initial.isEmpty { return vowel }
    let head = Self.initials.firstIndex(of: initial) ?? 0
    let middle = Self.vowels.firstIndex(of: vowel) ?? 0
    let tail = final.isEmpty ? 0 : Self.finals.firstIndex(of: final) ?? 0
    return String(UnicodeScalar(0xAC00 + (head * 21 + middle) * 28 + tail)!)
  }

  /// Adds one jamo key and returns the text that became final because of it.
  mutating func press(_ jamo: String) -> String {
    Self.vowels.contains(jamo) ? pressVowel(jamo) : pressConsonant(jamo)
  }

  private mutating func pressConsonant(_ c: String) -> String {
    if !vowel.isEmpty && !initial.isEmpty {
      if final.isEmpty {
        if Self.finals.contains(c) {
          final = c
          return ""
        }
      } else if let pair = Self.finalPairs[final + c] {
        final = pair
        return ""
      }
    }
    let done = finish()
    initial = c
    return done
  }

  private mutating func pressVowel(_ v: String) -> String {
    if vowel.isEmpty {
      vowel = v
      return ""
    }
    if final.isEmpty {
      if let pair = Self.vowelPairs[vowel + v] {
        vowel = pair
        return ""
      }
      let done = finish()
      vowel = v
      return done
    }
    // The final consonant moves on to start the next syllable.
    let split = Self.split(Self.finalPairs, final)
    let moved = split?.1 ?? final
    final = split?.0 ?? ""
    let done = finish()
    initial = moved
    vowel = v
    return done
  }

  /// Returns false when there was no open syllable.
  mutating func backspace() -> Bool {
    if !final.isEmpty {
      final = Self.split(Self.finalPairs, final)?.0 ?? ""
    } else if !vowel.isEmpty {
      vowel = Self.split(Self.vowelPairs, vowel)?.0 ?? ""
    } else if !initial.isEmpty {
      initial = ""
    } else {
      return false
    }
    return true
  }

  mutating func finish() -> String {
    let done = composing
    reset()
    return done
  }

  mutating func reset() {
    initial = ""
    vowel = ""
    final = ""
  }

  private static func split(_ pairs: [String: String], _ joined: String) -> (String, String)? {
    guard let key = pairs.first(where: { $0.value == joined })?.key else { return nil }
    return (String(key.prefix(1)), String(key.suffix(1)))
  }
}

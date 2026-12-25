import Foundation

enum KeyType {
  case text, spacer, shift, delete, space, enter, language, symbols, more, letters, emoji, category, globe
}

struct Key {
  let type: KeyType
  var label = ""
  var weight: Double = 1
  var shifted: String
  var index = 0

  init(_ type: KeyType, _ label: String = "", _ weight: Double = 1, shifted: String? = nil, index: Int = 0) {
    self.type = type
    self.label = label
    self.weight = weight
    self.shifted = shifted ?? label
    self.index = index
  }
}

enum Page { case letters, symbols, more, emoji }

enum Layouts {
  private static func texts(_ chars: String) -> [Key] { chars.map { Key(.text, String($0)) } }

  private static func pairs(_ plain: String, _ shifted: String) -> [Key] {
    zip(plain, shifted).map { Key(.text, String($0), shifted: String($1)) }
  }

  private static let delete = Key(.delete, "⌫", 1.5)
  private static let half = Key(.spacer, "", 0.5)

  private static let emoji: [(String, [String])] = [
    ("😀", "😀 😃 😄 😁 😆 😅 🤣 😂 🙂 🙃 😉 😊 😇 🥰 😍 🤩 😘 😋 😜 🤪 🤗 🤔 🤐 😐 😴 😷 🥳 😎 😢 😭 😡 😱"),
    ("👍", "👍 👎 👌 ✌️ 🤞 🤟 🤘 🤙 👈 👉 👆 👇 ✋ 🤚 🖐️ 🖖 👋 👏 🙌 👐 🤲 🤝 🙏 ✍️ 💪 👀 👂 👃 🧠 👶 🧒 🧑"),
    ("🐶", "🐶 🐱 🐭 🐹 🐰 🦊 🐻 🐼 🐨 🐯 🦁 🐮 🐷 🐸 🐵 🐔 🐧 🐦 🦆 🦉 🐺 🐴 🦄 🐝 🦋 🐢 🐍 🐙 🐠 🐬 🐳 🌸"),
    ("🍎", "🍎 🍐 🍊 🍋 🍌 🍉 🍇 🍓 🍒 🍑 🥭 🍍 🥝 🍅 🥑 🥕 🌽 🍞 🧀 🍳 🍔 🍟 🍕 🌭 🍜 🍣 🍚 🍰 🍫 🍩 ☕ 🍺"),
    ("⚽", "⚽ 🏀 🏈 ⚾ 🎾 🏐 🏓 🏸 🥊 🎯 🎮 🎲 🎨 🎬 🎤 🎧 🎸 🎹 🚗 🚕 🚌 🚲 ✈️ 🚀 🚢 🏠 🏢 🏝️ ⛰️ 🌧️ ☀️ 🌙"),
    ("❤️", "❤️ 🧡 💛 💚 💙 💜 🖤 🤍 💔 💕 💯 ✅ ❌ ❓ ❗ ⭐ 🌟 ✨ 🔥 🎉 🎁 🎂 📌 📎 ✏️ 📅 ⏰ 💡 🔒 🔑 📞 💬"),
  ].map { ($0.0, $0.1.components(separatedBy: " ")) }

  static func rows(page: Page, korean: Bool, numberRow: Bool, category: Int, globe: Bool) -> [[Key]] {
    var bottom = [
      page == .letters ? Key(.symbols, "?123", 1.5) : Key(.letters, korean ? "가" : "ABC", 1.5),
      Key(.language, korean ? "한" : "EN", 1.2),
      Key(.emoji, "☺"),
      Key(.text, ","),
      Key(.space, korean ? "한국어" : "English", 3.5),
      Key(.text, "."),
      Key(.enter, "⏎", 1.8),
    ]
    if globe { bottom.insert(Key(.globe, "🌐"), at: 1) }
    switch page {
    case .letters:
      let letters: [[Key]] =
        korean
        ? [
          pairs("ㅂㅈㄷㄱㅅㅛㅕㅑㅐㅔ", "ㅃㅉㄸㄲㅆㅛㅕㅑㅒㅖ"),
          [half] + texts("ㅁㄴㅇㄹㅎㅗㅓㅏㅣ") + [half],
          [Key(.shift, "⇧", 1.5)] + texts("ㅋㅌㅊㅍㅠㅜㅡ") + [delete],
        ]
        : [
          pairs("qwertyuiop", "QWERTYUIOP"),
          [half] + pairs("asdfghjkl", "ASDFGHJKL") + [half],
          [Key(.shift, "⇧", 1.5)] + pairs("zxcvbnm", "ZXCVBNM") + [delete],
        ]
      return (numberRow ? [texts("1234567890")] : []) + letters + [bottom]
    case .symbols:
      return [
        texts("1234567890"),
        texts("@#₩_&-+()/"),
        [Key(.more, "=\\<", 1.5)] + texts("*\"':;!?") + [delete],
        bottom,
      ]
    case .more:
      return [
        texts("~`|•√π÷×^°"),
        texts("£€$¥={}[]\\"),
        [Key(.symbols, "?123", 1.5)] + texts("%©®™✓<>") + [delete],
        bottom,
      ]
    case .emoji:
      let list = emoji[category].1
      let grid = stride(from: 0, to: list.count, by: 8).map { start in
        list[start..<min(start + 8, list.count)].map { Key(.text, $0) }
      }
      let tabs =
        [Key(.letters, korean ? "가" : "ABC", 1.5)]
        + emoji.indices.map { Key(.category, emoji[$0].0, index: $0) }
        + [delete]
      return grid + [tabs]
    }
  }
}

/// One-shot Shift, and Caps Lock on a quick double tap.
struct ShiftState {
  private(set) var shifted = false
  private(set) var locked = false
  private var lastTap = 0.0

  mutating func tap(now: Double) {
    if locked {
      locked = false
      shifted = false
    } else if shifted && now - lastTap < 0.35 {
      locked = true
    } else {
      shifted.toggle()
    }
    lastTap = now
  }

  mutating func typed() {
    if !locked { shifted = false }
  }

  mutating func reset() {
    shifted = false
    locked = false
  }
}

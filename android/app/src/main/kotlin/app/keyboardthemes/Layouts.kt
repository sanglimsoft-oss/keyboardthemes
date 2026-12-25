package app.keyboardthemes

enum class KeyType { TEXT, SPACER, SHIFT, DELETE, SPACE, ENTER, LANGUAGE, SYMBOLS, MORE, LETTERS, EMOJI, CATEGORY }

data class Key(
    val type: KeyType,
    val label: String = "",
    val weight: Float = 1f,
    val shifted: String = label,
    val index: Int = 0,
)

enum class Page { LETTERS, SYMBOLS, MORE, EMOJI }

object Layouts {
    private fun texts(chars: String) = chars.map { Key(KeyType.TEXT, it.toString()) }

    private fun pairs(plain: String, shifted: String) =
        plain.indices.map { Key(KeyType.TEXT, plain[it].toString(), shifted = shifted[it].toString()) }

    private val delete = Key(KeyType.DELETE, "⌫", 1.5f)
    private val half = Key(KeyType.SPACER, weight = 0.5f)

    private val emoji = listOf(
        "😀" to "😀 😃 😄 😁 😆 😅 🤣 😂 🙂 🙃 😉 😊 😇 🥰 😍 🤩 😘 😋 😜 🤪 🤗 🤔 🤐 😐 😴 😷 🥳 😎 😢 😭 😡 😱",
        "👍" to "👍 👎 👌 ✌️ 🤞 🤟 🤘 🤙 👈 👉 👆 👇 ✋ 🤚 🖐️ 🖖 👋 👏 🙌 👐 🤲 🤝 🙏 ✍️ 💪 👀 👂 👃 🧠 👶 🧒 🧑",
        "🐶" to "🐶 🐱 🐭 🐹 🐰 🦊 🐻 🐼 🐨 🐯 🦁 🐮 🐷 🐸 🐵 🐔 🐧 🐦 🦆 🦉 🐺 🐴 🦄 🐝 🦋 🐢 🐍 🐙 🐠 🐬 🐳 🌸",
        "🍎" to "🍎 🍐 🍊 🍋 🍌 🍉 🍇 🍓 🍒 🍑 🥭 🍍 🥝 🍅 🥑 🥕 🌽 🍞 🧀 🍳 🍔 🍟 🍕 🌭 🍜 🍣 🍚 🍰 🍫 🍩 ☕ 🍺",
        "⚽" to "⚽ 🏀 🏈 ⚾ 🎾 🏐 🏓 🏸 🥊 🎯 🎮 🎲 🎨 🎬 🎤 🎧 🎸 🎹 🚗 🚕 🚌 🚲 ✈️ 🚀 🚢 🏠 🏢 🏝️ ⛰️ 🌧️ ☀️ 🌙",
        "❤️" to "❤️ 🧡 💛 💚 💙 💜 🖤 🤍 💔 💕 💯 ✅ ❌ ❓ ❗ ⭐ 🌟 ✨ 🔥 🎉 🎁 🎂 📌 📎 ✏️ 📅 ⏰ 💡 🔒 🔑 📞 💬",
    ).map { it.first to it.second.split(" ") }

    fun rows(page: Page, korean: Boolean, numberRow: Boolean, category: Int): List<List<Key>> {
        val bottom = listOf(
            if (page == Page.LETTERS) Key(KeyType.SYMBOLS, "?123", 1.5f) else Key(KeyType.LETTERS, if (korean) "가" else "ABC", 1.5f),
            Key(KeyType.LANGUAGE, if (korean) "한" else "EN", 1.2f),
            Key(KeyType.EMOJI, "☺"),
            Key(KeyType.TEXT, ","),
            Key(KeyType.SPACE, if (korean) "한국어" else "English", 3.5f),
            Key(KeyType.TEXT, "."),
            Key(KeyType.ENTER, "⏎", 1.8f),
        )
        return when (page) {
            Page.LETTERS -> {
                val letters = if (korean) listOf(
                    pairs("ㅂㅈㄷㄱㅅㅛㅕㅑㅐㅔ", "ㅃㅉㄸㄲㅆㅛㅕㅑㅒㅖ"),
                    listOf(half) + texts("ㅁㄴㅇㄹㅎㅗㅓㅏㅣ") + half,
                    listOf(Key(KeyType.SHIFT, "⇧", 1.5f)) + texts("ㅋㅌㅊㅍㅠㅜㅡ") + delete,
                ) else listOf(
                    pairs("qwertyuiop", "QWERTYUIOP"),
                    listOf(half) + pairs("asdfghjkl", "ASDFGHJKL") + half,
                    listOf(Key(KeyType.SHIFT, "⇧", 1.5f)) + pairs("zxcvbnm", "ZXCVBNM") + delete,
                )
                (if (numberRow) listOf(texts("1234567890")) else emptyList()) + letters + listOf(bottom)
            }
            Page.SYMBOLS -> listOf(
                texts("1234567890"),
                texts("@#₩_&-+()/"),
                listOf(Key(KeyType.MORE, "=\\<", 1.5f)) + texts("*\"':;!?") + delete,
                bottom,
            )
            Page.MORE -> listOf(
                texts("~`|•√π÷×^°"),
                texts("£€\$¥={}[]\\"),
                listOf(Key(KeyType.SYMBOLS, "?123", 1.5f)) + texts("%©®™✓<>") + delete,
                bottom,
            )
            Page.EMOJI -> {
                val grid = emoji[category].second.chunked(8).map { row -> row.map { Key(KeyType.TEXT, it) } }
                val tabs = listOf(Key(KeyType.LETTERS, if (korean) "가" else "ABC", 1.5f)) +
                    emoji.indices.map { Key(KeyType.CATEGORY, emoji[it].first, index = it) } +
                    delete
                grid + listOf(tabs)
            }
        }
    }
}

/** One-shot Shift, and Caps Lock on a quick double tap. */
class ShiftState {
    var shifted = false
        private set
    var locked = false
        private set
    private var lastTap = 0L

    fun tap(now: Long) {
        when {
            locked -> {
                locked = false
                shifted = false
            }
            shifted && now - lastTap < 350 -> locked = true
            else -> shifted = !shifted
        }
        lastTap = now
    }

    fun typed() {
        if (!locked) shifted = false
    }

    fun reset() {
        shifted = false
        locked = false
    }
}

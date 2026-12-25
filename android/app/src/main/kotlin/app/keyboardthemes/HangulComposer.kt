package app.keyboardthemes

/**
 * Two-set Hangul composition. Same rules as the Dart and Swift versions; all are
 * tested with `test_cases/hangul.tsv`. Only the open syllable is held, in memory.
 */
class HangulComposer {
    private var initial = ""
    private var vowel = ""
    private var final = ""

    val composing: String
        get() {
            if (vowel.isEmpty()) return initial
            if (initial.isEmpty()) return vowel
            val tail = if (final.isEmpty()) 0 else FINALS.indexOf(final)
            val code = 0xAC00 + (INITIALS.indexOf(initial) * 21 + VOWELS.indexOf(vowel)) * 28 + tail
            return code.toChar().toString()
        }

    /** Adds one jamo key and returns the text that became final because of it. */
    fun press(jamo: String): String =
        if (VOWELS.contains(jamo)) pressVowel(jamo) else pressConsonant(jamo)

    private fun pressConsonant(c: String): String {
        if (vowel.isNotEmpty() && initial.isNotEmpty()) {
            if (final.isEmpty()) {
                if (FINALS.contains(c)) {
                    final = c
                    return ""
                }
            } else {
                val pair = FINAL_PAIRS[final + c]
                if (pair != null) {
                    final = pair
                    return ""
                }
            }
        }
        val done = finish()
        initial = c
        return done
    }

    private fun pressVowel(v: String): String {
        if (vowel.isEmpty()) {
            vowel = v
            return ""
        }
        if (final.isEmpty()) {
            val pair = VOWEL_PAIRS[vowel + v]
            if (pair != null) {
                vowel = pair
                return ""
            }
            val done = finish()
            vowel = v
            return done
        }
        // The final consonant moves on to start the next syllable.
        val split = split(FINAL_PAIRS, final)
        val moved = split?.second ?: final
        final = split?.first ?: ""
        val done = finish()
        initial = moved
        vowel = v
        return done
    }

    /** Returns false when there was no open syllable. */
    fun backspace(): Boolean {
        when {
            final.isNotEmpty() -> final = split(FINAL_PAIRS, final)?.first ?: ""
            vowel.isNotEmpty() -> vowel = split(VOWEL_PAIRS, vowel)?.first ?: ""
            initial.isNotEmpty() -> initial = ""
            else -> return false
        }
        return true
    }

    fun finish(): String {
        val done = composing
        reset()
        return done
    }

    fun reset() {
        initial = ""
        vowel = ""
        final = ""
    }

    private fun split(pairs: Map<String, String>, joined: String): Pair<String, String>? =
        pairs.entries.firstOrNull { it.value == joined }
            ?.let { it.key.substring(0, 1) to it.key.substring(1) }

    companion object {
        private const val INITIALS = "ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ"
        private const val VOWELS = "ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ"
        private const val FINALS = " ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ"
        private val VOWEL_PAIRS = mapOf(
            "ㅗㅏ" to "ㅘ", "ㅗㅐ" to "ㅙ", "ㅗㅣ" to "ㅚ", "ㅜㅓ" to "ㅝ",
            "ㅜㅔ" to "ㅞ", "ㅜㅣ" to "ㅟ", "ㅡㅣ" to "ㅢ",
        )
        private val FINAL_PAIRS = mapOf(
            "ㄱㅅ" to "ㄳ", "ㄴㅈ" to "ㄵ", "ㄴㅎ" to "ㄶ", "ㄹㄱ" to "ㄺ",
            "ㄹㅁ" to "ㄻ", "ㄹㅂ" to "ㄼ", "ㄹㅅ" to "ㄽ", "ㄹㅌ" to "ㄾ",
            "ㄹㅍ" to "ㄿ", "ㄹㅎ" to "ㅀ", "ㅂㅅ" to "ㅄ",
        )

        fun isJamo(key: String): Boolean =
            key.length == 1 && key != " " &&
                (VOWELS.contains(key) || INITIALS.contains(key) || FINALS.contains(key))
    }
}

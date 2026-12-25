package app.keyboardthemes

import org.junit.Assert.assertEquals
import org.junit.Test
import java.io.File

class SharedCasesTest {
    private fun cases(name: String) =
        File("../../packages/keyboardthemes_core/test_cases/$name").readLines()
            .filter { it.isNotEmpty() && !it.startsWith("#") }
            .map { it.split("\t") }

    @Test
    fun hangul() {
        for ((name, keys, text, open) in cases("hangul.tsv")) {
            val composer = HangulComposer()
            var done = ""
            for (key in keys.map { it.toString() }) {
                when (key) {
                    "⌫" -> if (!composer.backspace()) done = done.dropLast(1)
                    "␣" -> done += composer.finish() + " "
                    else -> done += composer.press(key)
                }
            }
            assertEquals(name, text, done + composer.composing)
            assertEquals(name, open, composer.composing)
        }
    }

    @Test
    fun password() {
        for ((name, platform, type, _, expected) in cases("password.tsv")) {
            if (platform != "android") continue
            assertEquals(name, expected.toBoolean(), FieldRules.isPassword(type.toInt()))
        }
    }
}

package app.keyboardthemes

import org.json.JSONException
import org.json.JSONObject
import java.io.File

/** Read-only view of the file the app writes. The keyboard never writes. */
data class Settings(
    val background: Int = 0xFFE9E7E2.toInt(),
    val key: Int = 0xFFFFFFFF.toInt(),
    val specialKey: Int = 0xFFD3D0C9.toInt(),
    val accent: Int = 0xFF4A6572.toInt(),
    val text: Int = 0xFF1F1F1F.toInt(),
    val accentText: Int = 0xFFFFFFFF.toInt(),
    val shadowColor: Int = 0x40000000,
    val shape: String = "rounded",
    val radius: Float = 6f,
    val gap: Float = 5f,
    val shadow: Float = 1f,
    val heightScale: Float = 1f,
    val fontScale: Float = 1f,
    val keyOpacity: Float = 1f,
    val photo: String? = null,
    val numberRow: Boolean = false,
    val keyPreview: Boolean = true,
    val startKorean: Boolean = false,
    val phrases: List<String> = emptyList(),
) {
    companion object {
        const val FILE_NAME = "keyboard.json"

        fun load(directory: File): Settings {
            val file = File(directory, FILE_NAME)
            if (!file.exists()) return Settings()
            return try {
                parse(JSONObject(file.readText()))
            } catch (_: JSONException) {
                Settings()
            } catch (_: java.io.IOException) {
                Settings()
            }
        }

        private fun parse(root: JSONObject): Settings {
            val d = Settings()
            val theme = root.optJSONObject("theme") ?: JSONObject()
            fun color(name: String, fallback: Int) =
                if (theme.has(name)) theme.optLong(name, fallback.toLong()).toInt() else fallback
            fun size(name: String, fallback: Float) = theme.optDouble(name, fallback.toDouble()).toFloat()
            val phrases = root.optJSONArray("phrases")
            return Settings(
                background = color("background", d.background),
                key = color("key", d.key),
                specialKey = color("specialKey", d.specialKey),
                accent = color("accent", d.accent),
                text = color("text", d.text),
                accentText = color("accentText", d.accentText),
                shadowColor = color("shadowColor", d.shadowColor),
                shape = theme.optString("shape", d.shape),
                radius = size("radius", d.radius),
                gap = size("gap", d.gap),
                shadow = size("shadow", d.shadow),
                heightScale = size("heightScale", d.heightScale),
                fontScale = size("fontScale", d.fontScale),
                keyOpacity = size("keyOpacity", d.keyOpacity),
                photo = if (theme.isNull("photo")) null else theme.optString("photo"),
                numberRow = root.optBoolean("numberRow", false),
                keyPreview = root.optBoolean("keyPreview", true),
                startKorean = root.optBoolean("startKorean", false),
                phrases = (0 until (phrases?.length() ?: 0)).mapNotNull { phrases?.optString(it) },
            )
        }
    }
}

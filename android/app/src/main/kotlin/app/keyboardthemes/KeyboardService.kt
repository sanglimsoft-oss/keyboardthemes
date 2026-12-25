package app.keyboardthemes

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.drawable.GradientDrawable
import android.inputmethodservice.InputMethodService
import android.os.SystemClock
import android.view.Gravity
import android.view.KeyEvent
import android.view.View
import android.view.inputmethod.EditorInfo
import android.widget.HorizontalScrollView
import android.widget.LinearLayout
import android.widget.TextView
import java.io.File

/**
 * The keyboard. What is typed goes straight to the text field: it is not saved,
 * logged or sent anywhere, and the app has no network permission.
 */
class KeyboardService : InputMethodService() {
    private val composer = HangulComposer()
    private val shift = ShiftState()
    private var settings = Settings()
    private var page = Page.LETTERS
    private var category = 0
    private var korean: Boolean? = null
    private var password = false
    private var strip: HorizontalScrollView? = null
    private var keys: KeyboardView? = null
    // Both files are read again only after the app has written them.
    private var settingsStamp: Pair<Long, Long>? = null
    private var photoStamp: Triple<String, Long, Long>? = null
    private var photo: Bitmap? = null

    override fun onCreateInputView(): View {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            clipChildren = false
        }
        strip = HorizontalScrollView(this).apply { isHorizontalScrollBarEnabled = false }
        keys = KeyboardView(this, ::press, ::moveCursor).also { it.shift = shift }
        root.addView(strip)
        root.addView(keys)
        return root
    }

    override fun onStartInputView(info: EditorInfo, restarting: Boolean) {
        super.onStartInputView(info, restarting)
        composer.reset()
        shift.reset()
        loadSettings()
        if (korean == null) korean = settings.startKorean
        password = FieldRules.isPassword(info.inputType)
        page = if (FieldRules.isNumeric(info.inputType)) Page.SYMBOLS else Page.LETTERS
        keys?.let {
            it.settings = settings
            it.photo = loadPhoto()
            it.preview = settings.keyPreview && !password
            it.enterLabel = enterLabel(info)
        }
        showPhrases()
        showRows()
    }

    override fun onFinishInputView(finishingInput: Boolean) {
        flush()
        super.onFinishInputView(finishingInput)
    }

    override fun onUpdateSelection(
        oldSelStart: Int, oldSelEnd: Int, newSelStart: Int, newSelEnd: Int,
        candidatesStart: Int, candidatesEnd: Int,
    ) {
        super.onUpdateSelection(oldSelStart, oldSelEnd, newSelStart, newSelEnd, candidatesStart, candidatesEnd)
        // The cursor moved away from the open syllable, or the field was cleared.
        if (composer.composing.isNotEmpty() && (newSelStart != candidatesEnd || newSelEnd != candidatesEnd)) {
            flush()
        }
    }

    private fun loadSettings() {
        val file = File(filesDir, Settings.FILE_NAME)
        val stamp = file.lastModified() to file.length()
        if (stamp == settingsStamp) return
        settings = Settings.load(filesDir)
        settingsStamp = stamp
    }

    private fun loadPhoto(): Bitmap? {
        val name = settings.photo ?: run {
            photoStamp = null
            photo = null
            return null
        }
        val file = File(filesDir, name)
        val stamp = Triple(name, file.lastModified(), file.length())
        if (stamp != photoStamp || photo == null) {
            photo = decode(file)
            photoStamp = stamp
        }
        return photo
    }

    private fun decode(file: File) = if (!file.exists()) null else {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(file.path, bounds)
        var sample = 1
        while (maxOf(bounds.outWidth, bounds.outHeight) / sample > 1600) sample *= 2
        BitmapFactory.decodeFile(file.path, BitmapFactory.Options().apply { inSampleSize = sample })
    }

    private fun action(info: EditorInfo): Int? {
        if (info.imeOptions and EditorInfo.IME_FLAG_NO_ENTER_ACTION != 0) return null
        val action = info.imeOptions and EditorInfo.IME_MASK_ACTION
        return action.takeIf { it != EditorInfo.IME_ACTION_NONE && it != EditorInfo.IME_ACTION_UNSPECIFIED }
    }

    private fun enterLabel(info: EditorInfo): String {
        val ko = resources.configuration.locales[0].language == "ko"
        return when (action(info)) {
            EditorInfo.IME_ACTION_GO -> if (ko) "이동" else "Go"
            EditorInfo.IME_ACTION_SEARCH -> if (ko) "검색" else "Search"
            EditorInfo.IME_ACTION_SEND -> if (ko) "보내기" else "Send"
            EditorInfo.IME_ACTION_NEXT -> if (ko) "다음" else "Next"
            EditorInfo.IME_ACTION_DONE -> if (ko) "완료" else "Done"
            EditorInfo.IME_ACTION_PREVIOUS -> if (ko) "이전" else "Previous"
            else -> "⏎"
        }
    }

    private fun showPhrases() {
        val strip = strip ?: return
        strip.removeAllViews()
        // Quick phrases are not offered on password fields.
        if (password || settings.phrases.isEmpty()) {
            strip.visibility = View.GONE
            return
        }
        strip.visibility = View.VISIBLE
        strip.setBackgroundColor(settings.background)
        val density = resources.displayMetrics.density
        val row = LinearLayout(this)
        for (phrase in settings.phrases) {
            val chip = TextView(this).apply {
                text = phrase.replace('\n', ' ')
                maxLines = 1
                maxWidth = (200 * density).toInt()
                ellipsize = android.text.TextUtils.TruncateAt.END
                gravity = Gravity.CENTER
                textSize = 14 * settings.fontScale
                setTextColor(settings.text)
                setPadding((12 * density).toInt(), 0, (12 * density).toInt(), 0)
                background = GradientDrawable().apply {
                    setColor(settings.key)
                    cornerRadius = 16 * density
                }
                setOnClickListener {
                    flush()
                    currentInputConnection?.commitText(phrase, 1)
                }
            }
            row.addView(chip, LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, (32 * density).toInt()).apply {
                setMargins((4 * density).toInt(), (4 * density).toInt(), 0, (4 * density).toInt())
            })
        }
        strip.addView(row)
    }

    private fun showRows() {
        keys?.rows = Layouts.rows(page, korean == true, settings.numberRow, category)
    }

    /** Leaves the open syllable in the field as ordinary text. */
    private fun flush() {
        if (composer.composing.isEmpty()) return
        composer.reset()
        currentInputConnection?.finishComposingText()
    }

    /** Moves the cursor by [steps] characters, leaving an open syllable as it is. */
    private fun moveCursor(steps: Int) {
        val connection = currentInputConnection ?: return
        flush()
        repeat(kotlin.math.abs(steps)) {
            // Stopping at either end keeps the arrow key from leaving the field.
            val next = if (steps < 0) connection.getTextBeforeCursor(1, 0) else connection.getTextAfterCursor(1, 0)
            if (next.isNullOrEmpty()) return
            sendDownUpKeyEvents(if (steps < 0) KeyEvent.KEYCODE_DPAD_LEFT else KeyEvent.KEYCODE_DPAD_RIGHT)
        }
    }

    private fun press(key: Key) {
        val connection = currentInputConnection ?: return
        when (key.type) {
            KeyType.TEXT -> {
                val text = if (shift.shifted) key.shifted else key.label
                if (HangulComposer.isJamo(text)) {
                    val done = composer.press(text)
                    connection.beginBatchEdit()
                    if (done.isNotEmpty()) connection.commitText(done, 1)
                    connection.setComposingText(composer.composing, 1)
                    connection.endBatchEdit()
                } else {
                    flush()
                    connection.commitText(text, 1)
                }
                shift.typed()
            }
            KeyType.DELETE -> if (composer.backspace()) {
                connection.setComposingText(composer.composing, 1)
                if (composer.composing.isEmpty()) connection.finishComposingText()
            } else {
                sendDownUpKeyEvents(KeyEvent.KEYCODE_DEL)
            }
            KeyType.SPACE -> {
                flush()
                connection.commitText(" ", 1)
            }
            KeyType.ENTER -> {
                flush()
                val action = currentInputEditorInfo?.let(::action)
                if (action != null) connection.performEditorAction(action) else sendDownUpKeyEvents(KeyEvent.KEYCODE_ENTER)
            }
            KeyType.SHIFT -> shift.tap(SystemClock.uptimeMillis())
            KeyType.SPACER -> {}
            else -> {
                flush()
                shift.reset()
                when (key.type) {
                    KeyType.LANGUAGE -> {
                        korean = korean != true
                        page = Page.LETTERS
                    }
                    KeyType.SYMBOLS -> page = Page.SYMBOLS
                    KeyType.MORE -> page = Page.MORE
                    KeyType.LETTERS -> page = Page.LETTERS
                    KeyType.EMOJI -> page = Page.EMOJI
                    KeyType.CATEGORY -> category = key.index
                    else -> {}
                }
                showRows()
            }
        }
        keys?.invalidate()
    }
}

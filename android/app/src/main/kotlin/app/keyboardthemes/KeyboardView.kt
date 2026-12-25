package app.keyboardthemes

import android.annotation.SuppressLint
import android.content.Context
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Rect
import android.graphics.RectF
import android.os.Handler
import android.os.Looper
import android.view.MotionEvent
import android.view.View

/** Draws the keys with the chosen theme and reports taps. */
class KeyboardView(
    context: Context,
    private val onKey: (Key) -> Unit,
    private val onCursor: (Int) -> Unit,
) : View(context) {
    var settings = Settings()
    var photo: Bitmap? = null
    var preview = true
    var enterLabel = "⏎"
    var shift = ShiftState()
    var rows: List<List<Key>> = emptyList()
        set(value) {
            cancelTouches()
            field = value
            requestLayout()
            invalidate()
        }

    private val density = resources.displayMetrics.density
    private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val cells = mutableListOf<Pair<RectF, Key>>()
    private val pressed = linkedMapOf<Int, Key>()
    private val handler = Handler(Looper.getMainLooper())
    private var repeating: Key? = null
    private val drags = mutableMapOf<Int, CursorDrag>()
    private val repeat = object : Runnable {
        override fun run() {
            val key = repeating ?: return
            onKey(key)
            handler.postDelayed(this, 50)
        }
    }

    private fun dp(value: Float) = value * density

    private val rowHeight: Float
        get() {
            val landscape = resources.configuration.orientation == Configuration.ORIENTATION_LANDSCAPE
            return dp(if (landscape) 38f else 52f) * settings.heightScale
        }

    override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
        // The emoji page keeps the height of the letter page.
        val count = if (settings.numberRow) 5 else 4
        setMeasuredDimension(MeasureSpec.getSize(widthMeasureSpec), (rowHeight * count + dp(8f)).toInt())
    }

    private fun arrange() {
        cells.clear()
        if (rows.isEmpty()) return
        val rowSize = (height - dp(8f)) / rows.size
        val side = dp(3f)
        rows.forEachIndexed { r, row ->
            val unit = (width - side * 2) / maxOf(10f, row.sumOf { it.weight.toDouble() }.toFloat())
            var x = side + (width - side * 2 - unit * row.sumOf { it.weight.toDouble() }.toFloat()) / 2
            val y = dp(4f) + r * rowSize
            for (key in row) {
                if (key.type != KeyType.SPACER) cells.add(RectF(x, y, x + unit * key.weight, y + rowSize) to key)
                x += unit * key.weight
            }
        }
    }

    override fun onDraw(canvas: Canvas) {
        arrange()
        paint.alpha = 255
        paint.color = settings.background
        canvas.drawRect(0f, 0f, width.toFloat(), height.toFloat(), paint)
        photo?.let { drawPhoto(canvas, it) }
        for ((cell, key) in cells) drawKey(canvas, cell, key)
        if (preview) {
            pressed.values.lastOrNull { it.type == KeyType.TEXT }?.let { drawPreview(canvas, it) }
        }
    }

    private fun drawPhoto(canvas: Canvas, bitmap: Bitmap) {
        val scale = maxOf(width.toFloat() / bitmap.width, height.toFloat() / bitmap.height)
        val w = (width / scale).toInt()
        val h = (height / scale).toInt()
        val left = (bitmap.width - w) / 2
        val top = (bitmap.height - h) / 2
        paint.color = -1
        canvas.drawBitmap(bitmap, Rect(left, top, left + w, top + h), Rect(0, 0, width, height), paint)
    }

    private fun corner(box: RectF) = when (settings.shape) {
        "square" -> 0f
        "pill" -> box.height() / 2
        else -> dp(settings.radius)
    }

    private fun fill(color: Int) {
        paint.color = color
        paint.alpha = (paint.alpha * settings.keyOpacity).toInt()
    }

    private fun drawKey(canvas: Canvas, cell: RectF, key: Key) {
        val box = RectF(cell).apply { inset(dp(settings.gap) / 2, dp(settings.gap) / 2) }
        val down = pressed.containsValue(key)
        val active = key.type == KeyType.ENTER || (key.type == KeyType.SHIFT && shift.shifted)
        val color = when {
            down || active -> settings.accent
            key.type == KeyType.TEXT || key.type == KeyType.SPACE -> settings.key
            else -> settings.specialKey
        }
        if (settings.shape != "borderless" || down || active) {
            if (settings.shadow > 0) {
                fill(settings.shadowColor)
                val shadow = RectF(box).apply { offset(0f, dp(settings.shadow)) }
                canvas.drawRoundRect(shadow, corner(box), corner(box), paint)
            }
            fill(color)
            canvas.drawRoundRect(box, corner(box), corner(box), paint)
        }
        val label = when {
            key.type == KeyType.TEXT -> if (shift.shifted) key.shifted else key.label
            key.type == KeyType.SHIFT && shift.locked -> "⇪"
            key.type == KeyType.ENTER -> enterLabel
            else -> key.label
        }
        paint.color = if (down || active) settings.accentText else settings.text
        drawLabel(canvas, label, box, if (key.type == KeyType.TEXT) 22f else 15f)
    }

    private fun drawLabel(canvas: Canvas, label: String, box: RectF, size: Float) {
        paint.textAlign = Paint.Align.CENTER
        paint.textSize = dp(size) * settings.fontScale
        val wide = paint.measureText(label)
        val room = box.width() - dp(2f)
        if (wide > room) paint.textSize *= room / wide
        canvas.drawText(label, box.centerX(), box.centerY() - (paint.ascent() + paint.descent()) / 2, paint)
    }

    private fun drawPreview(canvas: Canvas, key: Key) {
        val cell = cells.firstOrNull { it.second == key }?.first ?: return
        val box = RectF(cell.left, cell.top - cell.height(), cell.right, cell.top)
        box.inset(-dp(4f), 0f)
        // The top row has only the phrase strip above it to draw into.
        if (box.top < -top) box.offset(0f, -top - box.top)
        paint.color = settings.accent
        canvas.drawRoundRect(box, dp(8f), dp(8f), paint)
        paint.color = settings.accentText
        drawLabel(canvas, if (shift.shifted) key.shifted else key.label, box, 28f)
    }

    private fun keyAt(x: Float, y: Float) = cells.firstOrNull { it.first.contains(x, y) }?.second

    private fun cancelTouches() {
        pressed.clear()
        drags.clear()
        repeating = null
        handler.removeCallbacks(repeat)
    }

    override fun onDetachedFromWindow() {
        cancelTouches()
        super.onDetachedFromWindow()
    }

    @SuppressLint("ClickableViewAccessibility")
    override fun onTouchEvent(event: MotionEvent): Boolean {
        val i = event.actionIndex
        val id = event.getPointerId(i)
        when (event.actionMasked) {
            MotionEvent.ACTION_DOWN, MotionEvent.ACTION_POINTER_DOWN -> {
                // A second finger going down types the first key, keeping the order.
                for (other in pressed.keys.toList()) {
                    val key = pressed[other] ?: continue
                    if (key.type != KeyType.DELETE) {
                        pressed.remove(other)
                        if (drags.remove(other)?.moved != true) onKey(key)
                    }
                }
                val key = keyAt(event.getX(i), event.getY(i)) ?: return true
                pressed[id] = key
                if (key.type == KeyType.SPACE) drags[id] = CursorDrag(event.getX(i), dp(CursorDrag.STEP_DP))
                if (key.type == KeyType.DELETE) {
                    onKey(key)
                    repeating = key
                    handler.postDelayed(repeat, 400)
                }
            }
            MotionEvent.ACTION_MOVE -> for (p in 0 until event.pointerCount) {
                val pointer = event.getPointerId(p)
                val old = pressed[pointer] ?: continue
                drags[pointer]?.let { drag ->
                    val steps = drag.moveTo(event.getX(p))
                    if (steps != 0) onCursor(steps)
                }
                val now = keyAt(event.getX(p), event.getY(p)) ?: continue
                if (old.type == KeyType.TEXT && now.type == KeyType.TEXT) pressed[pointer] = now
            }
            MotionEvent.ACTION_UP, MotionEvent.ACTION_POINTER_UP -> {
                val key = pressed.remove(id)
                // A space bar that moved the cursor types nothing.
                if (drags.remove(id)?.moved == true) {
                    invalidate()
                    return true
                }
                if (key?.type == KeyType.DELETE) {
                    repeating = null
                    handler.removeCallbacks(repeat)
                } else if (key != null) {
                    onKey(key)
                }
            }
            MotionEvent.ACTION_CANCEL -> cancelTouches()
        }
        invalidate()
        return true
    }
}

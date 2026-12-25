package app.keyboardthemes

/** Turns a sideways drag that starts at [start] into whole cursor steps. */
class CursorDrag(private val start: Float, private val step: Float) {
    private var applied = 0

    /** True once the cursor has been moved at least once. */
    var moved = false
        private set

    /** The steps to move now that the finger is at [x]; negative is left. */
    fun moveTo(x: Float): Int {
        val total = ((x - start) / step).toInt()
        val delta = total - applied
        applied = total
        if (delta != 0) moved = true
        return delta
    }

    companion object {
        const val STEP_DP = 12f
    }
}

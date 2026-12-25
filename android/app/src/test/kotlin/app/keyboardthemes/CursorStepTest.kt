package app.keyboardthemes

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class CursorStepTest {
    @Test
    fun dragBecomesSteps() {
        val drag = CursorDrag(100f, 10f)
        assertEquals(0, drag.moveTo(109f))
        assertFalse(drag.moved)
        assertEquals(2, drag.moveTo(125f))
        assertEquals(-4, drag.moveTo(75f))
        assertTrue(drag.moved)
    }
}

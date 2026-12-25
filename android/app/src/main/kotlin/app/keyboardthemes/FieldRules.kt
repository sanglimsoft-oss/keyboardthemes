package app.keyboardthemes

/** `EditorInfo.inputType` rules, tested with `test_cases/password.tsv`. */
object FieldRules {
    fun isPassword(inputType: Int): Boolean {
        val kind = inputType and 0x0000000f
        val variation = inputType and 0x00000ff0
        if (kind == 1) return variation == 0x80 || variation == 0x90 || variation == 0xe0
        return kind == 2 && variation == 0x10
    }

    /** Number, phone and date fields open on the symbol page. */
    fun isNumeric(inputType: Int): Boolean = (inputType and 0x0000000f) in 2..4
}

/// Decides whether a text field holds a password. On such fields the keyboards
/// hide the quick phrases and the key preview.
///
/// Kotlin uses the Android rule, Swift the iOS rule. All are tested with
/// `test_cases/password.tsv`.
library;

/// [inputType] is Android's `EditorInfo.inputType`.
bool isAndroidPasswordField(int inputType) {
  final kind = inputType & 0x0000000f;
  final variation = inputType & 0x00000ff0;
  // Text: password, visible password, web password.
  if (kind == 1) {
    return variation == 0x80 || variation == 0x90 || variation == 0xe0;
  }
  // Number: password.
  return kind == 2 && variation == 0x10;
}

/// [contentType] is the raw value of iOS `UITextContentType`, or empty.
bool isIosPasswordField({required bool secure, String contentType = ''}) =>
    secure ||
    const {
      'password',
      'newpassword',
    }.contains(contentType.toLowerCase().replaceAll('-', ''));

/// Password field rule, tested with `test_cases/password.tsv`. `contentType` is
/// the raw value of `UITextContentType`, or empty.
enum FieldRules {
  static func isPassword(secure: Bool, contentType: String) -> Bool {
    let type = contentType.lowercased().replacingOccurrences(of: "-", with: "")
    return secure || type == "password" || type == "newpassword"
  }
}

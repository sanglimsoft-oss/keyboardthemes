import XCTest

/// The keyboard sources are compiled into this target; the case files are its
/// resources, shared with the Dart and Kotlin tests.
final class RunnerTests: XCTestCase {
  private func cases(_ name: String) throws -> [[String]] {
    let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: name, withExtension: "tsv"))
    return try String(contentsOf: url, encoding: .utf8)
      .components(separatedBy: "\n")
      .filter { !$0.isEmpty && !$0.hasPrefix("#") }
      .map { $0.components(separatedBy: "\t") }
  }

  func testHangul() throws {
    for row in try cases("hangul") {
      var composer = HangulComposer()
      var done = ""
      for character in row[1] {
        switch character {
        case "⌫": if !composer.backspace() && !done.isEmpty { done.removeLast() }
        case "␣": done += composer.finish() + " "
        default: done += composer.press(String(character))
        }
      }
      XCTAssertEqual(done + composer.composing, row[2], row[0])
      XCTAssertEqual(composer.composing, row[3], row[0])
    }
  }

  func testCursorStep() {
    XCTAssertEqual(CursorStep.count(9), 0)
    XCTAssertEqual(CursorStep.count(25), 2)
    XCTAssertEqual(CursorStep.count(-31), -3)
  }

  func testPassword() throws {
    for row in try cases("password") where row[1] == "ios" {
      let result = FieldRules.isPassword(secure: row[3] == "true", contentType: row[2] == "-" ? "" : row[2])
      XCTAssertEqual(result, row[4] == "true", row[0])
    }
  }
}

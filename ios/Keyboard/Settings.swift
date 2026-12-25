import UIKit

/// Read-only view of the file the app writes into the shared container. The
/// keyboard never writes.
struct Settings {
  var background = 0xFFE9E7E2
  var key = 0xFFFF_FFFF
  var specialKey = 0xFFD3_D0C9
  var accent = 0xFF4A_6572
  var text = 0xFF1F_1F1F
  var accentText = 0xFFFF_FFFF
  var shadowColor = 0x4000_0000
  var shape = "rounded"
  var radius = 6.0
  var gap = 5.0
  var shadow = 1.0
  var heightScale = 1.0
  var fontScale = 1.0
  var keyOpacity = 1.0
  var photo: URL?
  var numberRow = false
  var keyPreview = true
  var startKorean = false
  var phrases: [String] = []

  static let appGroup = "group.app.keyboardthemes"

  static func load() -> Settings {
    var settings = Settings()
    guard
      let folder = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup),
      let data = try? Data(contentsOf: folder.appendingPathComponent("keyboard.json")),
      let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else { return settings }
    let theme = root["theme"] as? [String: Any] ?? [:]
    func color(_ name: String, _ fallback: Int) -> Int { (theme[name] as? NSNumber)?.intValue ?? fallback }
    func size(_ name: String, _ fallback: Double) -> Double { (theme[name] as? NSNumber)?.doubleValue ?? fallback }
    settings.background = color("background", settings.background)
    settings.key = color("key", settings.key)
    settings.specialKey = color("specialKey", settings.specialKey)
    settings.accent = color("accent", settings.accent)
    settings.text = color("text", settings.text)
    settings.accentText = color("accentText", settings.accentText)
    settings.shadowColor = color("shadowColor", settings.shadowColor)
    settings.shape = theme["shape"] as? String ?? settings.shape
    settings.radius = size("radius", settings.radius)
    settings.gap = size("gap", settings.gap)
    settings.shadow = size("shadow", settings.shadow)
    settings.heightScale = size("heightScale", settings.heightScale)
    settings.fontScale = size("fontScale", settings.fontScale)
    settings.keyOpacity = size("keyOpacity", settings.keyOpacity)
    settings.photo = (theme["photo"] as? String).map { folder.appendingPathComponent($0) }
    settings.numberRow = root["numberRow"] as? Bool ?? false
    settings.keyPreview = root["keyPreview"] as? Bool ?? true
    settings.startKorean = root["startKorean"] as? Bool ?? false
    settings.phrases = root["phrases"] as? [String] ?? []
    return settings
  }
}

extension UIColor {
  convenience init(argb: Int) {
    self.init(
      red: CGFloat((argb >> 16) & 0xFF) / 255,
      green: CGFloat((argb >> 8) & 0xFF) / 255,
      blue: CGFloat(argb & 0xFF) / 255,
      alpha: CGFloat((argb >> 24) & 0xFF) / 255
    )
  }
}

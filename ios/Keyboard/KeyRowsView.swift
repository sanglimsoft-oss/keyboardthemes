import UIKit

/// One key: the whole cell takes touches, the drawn cap is inset by the gap.
final class KeyButton: UIControl {
  let key: Key
  let cap = UIView()
  let title = UILabel()
  var onHighlight: (() -> Void)?

  init(key: Key) {
    self.key = key
    super.init(frame: .zero)
    cap.isUserInteractionEnabled = false
    title.textAlignment = .center
    title.adjustsFontSizeToFitWidth = true
    title.minimumScaleFactor = 0.5
    addSubview(cap)
    addSubview(title)
    isAccessibilityElement = true
    accessibilityTraits = .keyboardKey
  }

  required init?(coder: NSCoder) { nil }

  override var isHighlighted: Bool {
    didSet { if oldValue != isHighlighted { onHighlight?() } }
  }
}

/// Lays the keys out by weight and paints them with the chosen theme.
final class KeyRowsView: UIView {
  private var rows: [[KeyButton?]] = []
  private var weights: [[Double]] = []
  private let preview = UILabel()
  var settings = Settings()
  var previewEnabled = true
  var enterLabel = "⏎"
  var shift = ShiftState()

  func show(_ keys: [[Key]], configure: (KeyButton) -> Void) {
    subviews.forEach { $0.removeFromSuperview() }
    rows = keys.map { row in
      row.map { key in
        guard key.type != .spacer else { return nil }
        let button = KeyButton(key: key)
        button.onHighlight = { [weak self, weak button] in
          guard let self, let button else { return }
          self.paint(button)
          self.showPreview(button)
        }
        configure(button)
        addSubview(button)
        return button
      }
    }
    weights = keys.map { $0.map(\.weight) }
    preview.textAlignment = .center
    preview.layer.masksToBounds = true
    preview.layer.cornerRadius = 8
    preview.isHidden = true
    addSubview(preview)
    refresh()
    setNeedsLayout()
  }

  /// Updates labels and colors, keeping the buttons so touches are not lost.
  func refresh() {
    rows.joined().compactMap { $0 }.forEach(paint)
  }

  private func label(_ key: Key) -> String {
    switch key.type {
    case .text: return shift.shifted ? key.shifted : key.label
    case .shift: return shift.locked ? "⇪" : key.label
    case .enter: return enterLabel
    default: return key.label
    }
  }

  private func paint(_ button: KeyButton) {
    let key = button.key
    let active = button.isHighlighted || key.type == .enter || (key.type == .shift && shift.shifted)
    let plain = key.type == .text || key.type == .space
    let color = active ? settings.accent : plain ? settings.key : settings.specialKey
    let flat = settings.shape == "borderless" && !active
    button.cap.backgroundColor = flat ? .clear : UIColor(argb: color).withAlphaComponent(CGFloat(settings.keyOpacity))
    button.cap.layer.shadowColor = UIColor(argb: settings.shadowColor).cgColor
    button.cap.layer.shadowOpacity = flat || settings.shadow <= 0 ? 0 : 1
    button.cap.layer.shadowRadius = 0
    button.cap.layer.shadowOffset = CGSize(width: 0, height: settings.shadow)
    button.title.text = label(key)
    button.title.textColor = UIColor(argb: active ? settings.accentText : settings.text)
    button.title.font = .systemFont(ofSize: CGFloat((key.type == .text ? 22 : 15) * settings.fontScale))
    button.accessibilityLabel = label(key)
  }

  private func showPreview(_ button: KeyButton) {
    guard previewEnabled, button.key.type == .text, button.isHighlighted else {
      preview.isHidden = true
      return
    }
    preview.text = label(button.key)
    preview.font = .systemFont(ofSize: CGFloat(28 * settings.fontScale))
    preview.backgroundColor = UIColor(argb: settings.accent)
    preview.textColor = UIColor(argb: settings.accentText)
    preview.frame = button.frame.offsetBy(dx: 0, dy: -button.frame.height).insetBy(dx: -4, dy: 0)
    // An extension cannot draw above its own view.
    preview.frame.origin.y = max(preview.frame.origin.y, -frame.minY)
    preview.isHidden = false
    bringSubviewToFront(preview)
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    guard !rows.isEmpty else { return }
    let side: CGFloat = 3
    let height = (bounds.height - 8) / CGFloat(rows.count)
    for (r, row) in rows.enumerated() {
      let total = CGFloat(weights[r].reduce(0, +))
      let unit = (bounds.width - side * 2) / max(10, total)
      var x = side + (bounds.width - side * 2 - unit * total) / 2
      for (i, button) in row.enumerated() {
        let width = unit * CGFloat(weights[r][i])
        if let button {
          button.frame = CGRect(x: x, y: 4 + CGFloat(r) * height, width: width, height: height)
          let inset = CGFloat(settings.gap) / 2
          button.cap.frame = button.bounds.insetBy(dx: inset, dy: inset)
          button.title.frame = button.cap.frame.insetBy(dx: 1, dy: 0)
          switch settings.shape {
          case "square": button.cap.layer.cornerRadius = 0
          case "pill": button.cap.layer.cornerRadius = button.cap.frame.height / 2
          default: button.cap.layer.cornerRadius = min(CGFloat(settings.radius), button.cap.frame.height / 2)
          }
        }
        x += width
      }
    }
  }
}

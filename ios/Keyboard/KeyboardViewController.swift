import UIKit

/// The keyboard. What is typed goes straight to the text field: it is not saved,
/// logged or sent anywhere, and the extension does not ask for Full Access.
final class KeyboardViewController: UIInputViewController {
  private var composer = HangulComposer()
  private var settings = Settings()
  private var page = Page.letters
  private var category = 0
  private var korean: Bool?
  private var password = false
  private var deleteTimer: Timer?
  private var cursorSteps = 0
  private var cursorMoved = false

  private let background = UIImageView()
  private let strip = UIScrollView()
  private let chips = UIStackView()
  private let keys = KeyRowsView()
  private var stripHeight: NSLayoutConstraint!
  private var keysHeight: NSLayoutConstraint!

  override func viewDidLoad() {
    super.viewDidLoad()
    background.contentMode = .scaleAspectFill
    background.clipsToBounds = true
    strip.showsHorizontalScrollIndicator = false
    chips.spacing = 6
    for item in [background, strip, chips, keys] as [UIView] { item.translatesAutoresizingMaskIntoConstraints = false }
    view.addSubview(background)
    view.addSubview(strip)
    strip.addSubview(chips)
    view.addSubview(keys)
    stripHeight = strip.heightAnchor.constraint(equalToConstant: 0)
    keysHeight = keys.heightAnchor.constraint(equalToConstant: 216)
    keysHeight.priority = UILayoutPriority(999)
    NSLayoutConstraint.activate([
      background.topAnchor.constraint(equalTo: view.topAnchor),
      background.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      background.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      background.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      strip.topAnchor.constraint(equalTo: view.topAnchor),
      strip.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      strip.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      stripHeight,
      chips.topAnchor.constraint(equalTo: strip.contentLayoutGuide.topAnchor, constant: 4),
      chips.bottomAnchor.constraint(equalTo: strip.contentLayoutGuide.bottomAnchor, constant: -4),
      chips.leadingAnchor.constraint(equalTo: strip.contentLayoutGuide.leadingAnchor, constant: 6),
      chips.trailingAnchor.constraint(equalTo: strip.contentLayoutGuide.trailingAnchor, constant: -6),
      chips.heightAnchor.constraint(equalTo: strip.frameLayoutGuide.heightAnchor, constant: -8),
      keys.topAnchor.constraint(equalTo: strip.bottomAnchor),
      keys.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      keys.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      keys.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      keysHeight,
    ])
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    composer.reset()
    settings = Settings.load()
    if korean == nil { korean = settings.startKorean }
    let proxy = textDocumentProxy
    password = FieldRules.isPassword(
      secure: proxy.isSecureTextEntry ?? false,
      contentType: (proxy.textContentType ?? nil)?.rawValue ?? ""
    )
    switch proxy.keyboardType ?? .default {
    case .numberPad, .decimalPad, .phonePad, .asciiCapableNumberPad, .numbersAndPunctuation: page = .symbols
    default: page = .letters
    }
    keys.shift.reset()
    keys.settings = settings
    keys.previewEnabled = settings.keyPreview && !password
    keys.enterLabel = enterLabel()
    view.backgroundColor = UIColor(argb: settings.background)
    background.image = settings.photo.flatMap { UIImage(contentsOfFile: $0.path) }
    showPhrases()
    showRows()
  }

  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    stopDeleting()
    composer.reset()
  }

  override func viewWillLayoutSubviews() {
    super.viewWillLayoutSubviews()
    let landscape = view.bounds.width > 500 && traitCollection.verticalSizeClass == .compact
    let height = CGFloat((landscape ? 38 : 52) * settings.heightScale * (settings.numberRow ? 5 : 4) + 8)
    if keysHeight.constant != height { keysHeight.constant = height }
  }

  override func textDidChange(_ textInput: UITextInput?) {
    super.textDidChange(textInput)
    dropStaleSyllable()
    let label = enterLabel()
    if label != keys.enterLabel {
      keys.enterLabel = label
      keys.refresh()
    }
  }

  override func selectionDidChange(_ textInput: UITextInput?) {
    super.selectionDidChange(textInput)
    dropStaleSyllable()
  }

  /// Forgets the open syllable once the cursor is no longer right after it.
  private func dropStaleSyllable() {
    let open = composer.composing
    if !open.isEmpty && !(textDocumentProxy.documentContextBeforeInput ?? "").hasSuffix(open) {
      composer.reset()
    }
  }

  private func enterLabel() -> String {
    let korean = Locale.preferredLanguages.first?.hasPrefix("ko") ?? false
    switch textDocumentProxy.returnKeyType ?? .default {
    case .go: return korean ? "이동" : "Go"
    case .search, .google, .yahoo: return korean ? "검색" : "Search"
    case .send: return korean ? "보내기" : "Send"
    case .next: return korean ? "다음" : "Next"
    case .done: return korean ? "완료" : "Done"
    case .join: return korean ? "가입" : "Join"
    case .continue: return korean ? "계속" : "Continue"
    default: return "⏎"
    }
  }

  private func showPhrases() {
    chips.arrangedSubviews.forEach { $0.removeFromSuperview() }
    // Quick phrases are not offered on password fields.
    let phrases = password ? [] : settings.phrases
    stripHeight.constant = phrases.isEmpty ? 0 : 40
    strip.isHidden = phrases.isEmpty
    for phrase in phrases {
      var style = UIButton.Configuration.filled()
      style.baseBackgroundColor = UIColor(argb: settings.key)
      style.baseForegroundColor = UIColor(argb: settings.text)
      style.cornerStyle = .capsule
      style.title = phrase.replacingOccurrences(of: "\n", with: " ")
      style.titleLineBreakMode = .byTruncatingTail
      let chip = UIButton(
        configuration: style,
        primaryAction: UIAction { [weak self] _ in
          self?.composer.reset()
          self?.textDocumentProxy.insertText(phrase)
        }
      )
      chip.widthAnchor.constraint(lessThanOrEqualToConstant: 220).isActive = true
      chips.addArrangedSubview(chip)
    }
  }

  private func showRows() {
    stopDeleting()
    let rows = Layouts.rows(
      page: page, korean: korean == true, numberRow: settings.numberRow, category: category,
      globe: needsInputModeSwitchKey
    )
    keys.show(rows) { button in
      switch button.key.type {
      case .globe:
        button.addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)
      case .delete:
        button.addTarget(self, action: #selector(startDeleting), for: .touchDown)
        button.addTarget(self, action: #selector(stopDeleting), for: [.touchUpInside, .touchUpOutside, .touchCancel])
      default:
        button.addTarget(self, action: #selector(tapped(_:)), for: .touchUpInside)
        if button.key.type == .space {
          // The pan also begins on a small slip in any direction, so it must not cancel the
          // touch: the space is dropped only if the cursor really moved.
          let pan = UIPanGestureRecognizer(target: self, action: #selector(dragCursor(_:)))
          pan.cancelsTouchesInView = false
          button.addGestureRecognizer(pan)
          button.addTarget(self, action: #selector(startSpace), for: .touchDown)
        }
      }
    }
  }

  @objc private func startSpace() {
    cursorSteps = 0
    cursorMoved = false
  }

  @objc private func dragCursor(_ pan: UIPanGestureRecognizer) {
    guard pan.state == .began || pan.state == .changed else { return }
    let total = CursorStep.count(Double(pan.translation(in: view).x))
    if total != cursorSteps {
      composer.reset()
      cursorMoved = true
      textDocumentProxy.adjustTextPosition(byCharacterOffset: total - cursorSteps)
      cursorSteps = total
    }
  }

  @objc private func startDeleting() {
    stopDeleting()
    deleteOnce()
    deleteTimer = Timer.scheduledTimer(withTimeInterval: 0.4, repeats: false) { [weak self] _ in
      self?.deleteTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
        self?.deleteOnce()
      }
    }
  }

  @objc private func stopDeleting() {
    deleteTimer?.invalidate()
    deleteTimer = nil
  }

  private func deleteOnce() {
    let open = composer.composing
    if composer.backspace() {
      replace(open, with: composer.composing)
    } else {
      textDocumentProxy.deleteBackward()
    }
  }

  /// Swaps the open syllable at the cursor for new text.
  private func replace(_ open: String, with text: String) {
    if !open.isEmpty { textDocumentProxy.deleteBackward() }
    if !text.isEmpty { textDocumentProxy.insertText(text) }
  }

  @objc private func tapped(_ button: KeyButton) {
    let key = button.key
    // A space bar that moved the cursor types nothing.
    if key.type == .space && cursorMoved { return }
    switch key.type {
    case .text:
      let text = keys.shift.shifted ? key.shifted : key.label
      if HangulComposer.isJamo(text) {
        let open = composer.composing
        let done = composer.press(text)
        replace(open, with: done + composer.composing)
      } else {
        composer.reset()
        textDocumentProxy.insertText(text)
      }
      keys.shift.typed()
      keys.refresh()
    case .space:
      composer.reset()
      textDocumentProxy.insertText(" ")
    case .enter:
      composer.reset()
      textDocumentProxy.insertText("\n")
    case .shift:
      keys.shift.tap(now: ProcessInfo.processInfo.systemUptime)
      keys.refresh()
    case .spacer, .delete, .globe:
      break
    case .language, .symbols, .more, .letters, .emoji, .category:
      composer.reset()
      keys.shift.reset()
      switch key.type {
      case .language:
        korean = korean != true
        page = .letters
      case .symbols: page = .symbols
      case .more: page = .more
      case .emoji: page = .emoji
      case .category: category = key.index
      default: page = .letters
      }
      showRows()
    }
  }
}

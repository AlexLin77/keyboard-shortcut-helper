import AppKit
import ShortcutCore

private final class TipPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override func cancelOperation(_ sender: Any?) { close() }
    // The standard close button is hidden, which makes the default performClose beep.
    override func performClose(_ sender: Any?) { close() }
}

final class TipWindowController: NSObject, NSWindowDelegate {
    private let tips: [Tip]
    private let onShowEachDayChange: (Bool) -> Bool
    private var index = 0
    private var session: TryItSession?

    private let panel: TipPanel
    private let appRow = NSStackView()
    private let appLabel = NSTextField(labelWithString: "")
    private let keyRow = NSStackView()
    private let titleLabel = NSTextField(labelWithString: "")
    private let detailLabel = NSTextField(wrappingLabelWithString: "")
    private let statusLabel = NSTextField(wrappingLabelWithString: "")
    private let dailyCheckbox = NSButton(checkboxWithTitle: "Show each day", target: nil, action: nil)
    private let tryButton = NSButton(title: "Try It", target: nil, action: nil)

    init(tips: [Tip], canShowEachDay: Bool, showEachDay: Bool, onShowEachDayChange: @escaping (Bool) -> Bool) {
        self.tips = tips
        self.onShowEachDayChange = onShowEachDayChange
        panel = TipPanel(contentRect: NSRect(x: 0, y: 0, width: 500, height: 262),
                         styleMask: [.titled, .closable, .nonactivatingPanel],
                         backing: .buffered, defer: false)
        super.init()
        configurePanel()
        layOutContent(canShowEachDay: canShowEachDay)
        dailyCheckbox.state = showEachDay ? .on : .off
    }

    func show(tipAt index: Int, takingFocus: Bool) {
        display(index)
        if !panel.isVisible { panel.center() }
        if takingFocus {
            NSApp.activate(ignoringOtherApps: true)
            panel.makeKeyAndOrderFront(nil)
        } else {
            panel.orderFrontRegardless()
        }
    }

    // MARK: Layout

    private func configurePanel() {
        panel.title = "Alex's Shortcut of the Day"
        panel.delegate = self
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.isMovableByWindowBackground = true
        panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        for button in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
            panel.standardWindowButton(button)?.isHidden = true
        }

        let image = NSImage(systemSymbolName: "xmark", accessibilityDescription: "Close")!
        let close = NSButton(image: image, target: panel, action: #selector(NSWindow.performClose(_:)))
        close.isBordered = false
        close.toolTip = "Close"
        close.contentTintColor = .secondaryLabelColor
        close.frame = NSRect(x: 0, y: 0, width: 36, height: 28)
        let accessory = NSTitlebarAccessoryViewController()
        accessory.view = close
        accessory.layoutAttribute = .right
        panel.addTitlebarAccessoryViewController(accessory)
    }

    private func layOutContent(canShowEachDay: Bool) {
        appLabel.font = .systemFont(ofSize: 12, weight: .medium)
        appLabel.textColor = .secondaryLabelColor
        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        detailLabel.font = .systemFont(ofSize: 13)
        statusLabel.font = .systemFont(ofSize: 12)
        keyRow.spacing = 6
        appRow.spacing = 6

        dailyCheckbox.target = self
        dailyCheckbox.action = #selector(toggleShowEachDay)
        tryButton.target = self
        tryButton.action = #selector(toggleTryIt)
        let previous = NSButton(title: "Previous", target: self, action: #selector(showPrevious))
        let next = NSButton(title: "Next", target: self, action: #selector(showNext))

        let daily: NSView
        if canShowEachDay {
            daily = dailyCheckbox
        } else {
            let notice = NSTextField(wrappingLabelWithString: "Move me to Applications to get a shortcut each day.")
            notice.font = .systemFont(ofSize: 12)
            notice.textColor = .secondaryLabelColor
            notice.widthAnchor.constraint(lessThanOrEqualToConstant: 190).isActive = true
            daily = notice
        }

        let text = NSStackView(views: [appRow, keyRow, titleLabel, detailLabel, statusLabel])
        text.orientation = .vertical
        text.alignment = .leading
        text.spacing = 8
        text.setCustomSpacing(14, after: keyRow)
        let buttons = NSStackView(views: [tryButton, previous, next])

        let content = panel.contentView!
        for view in [text, daily, buttons] {
            view.translatesAutoresizingMaskIntoConstraints = false
            content.addSubview(view)
        }
        NSLayoutConstraint.activate([
            text.topAnchor.constraint(equalTo: content.topAnchor, constant: 14),
            text.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 22),
            text.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -22),
            text.bottomAnchor.constraint(lessThanOrEqualTo: buttons.topAnchor, constant: -10),
            daily.leadingAnchor.constraint(equalTo: text.leadingAnchor),
            daily.centerYAnchor.constraint(equalTo: buttons.centerYAnchor),
            buttons.trailingAnchor.constraint(equalTo: text.trailingAnchor),
            buttons.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -18),
            content.widthAnchor.constraint(equalToConstant: 500),
            content.heightAnchor.constraint(equalToConstant: 262),
        ])
    }

    // MARK: Tips

    private func display(_ newIndex: Int) {
        stopTryIt()
        index = newIndex
        let tip = tips[index]
        appLabel.stringValue = tip.app
        appRow.setViews(AppIcon.images(for: tip.app).map(AppIcon.view) + [appLabel], in: .leading)
        titleLabel.stringValue = tip.title
        detailLabel.stringValue = tip.detail
        keyRow.setViews(tip.keys.map { key in
            key == "then" ? NSTextField(labelWithString: "then") : KeycapView(key: key)
        }, in: .leading)
        tryButton.isEnabled = tip.check != .none
        setStatus(tip.check == .none ? "This one can't be checked here, so try it for real." : "")
    }

    @objc private func showPrevious() { display((index + tips.count - 1) % tips.count) }
    @objc private func showNext() { display((index + 1) % tips.count) }

    @objc private func toggleShowEachDay() {
        dailyCheckbox.state = onShowEachDayChange(dailyCheckbox.state == .on) ? .on : .off
    }

    private func setStatus(_ text: String, color: NSColor = .secondaryLabelColor) {
        statusLabel.stringValue = text
        statusLabel.textColor = color
        if !text.isEmpty {
            NSAccessibility.post(element: panel, notification: .announcementRequested,
                                 userInfo: [.announcement: text])
        }
    }

    // MARK: Try It

    @objc private func toggleTryIt() {
        if session != nil {
            stopTryIt()
            setStatus("")
            return
        }
        let tip = tips[index]
        panel.makeKey()
        tryButton.title = "Stop"
        setStatus(tip.check == .key ? "Press the shortcut now. Esc to stop."
                                    : "Try it on an empty part of this window. Esc to stop.")
        session = TryItSession(tip: tip, window: panel) { [weak self] in self?.handle($0) }
    }

    private func handle(_ outcome: TryIt.Outcome) {
        switch outcome {
        case .matched:
            stopTryIt()
            setStatus("That's it!", color: .systemGreen)
        case let .wrong(input):
            setStatus("Not quite. That was \(KeyLabel.text(for: input)). Try again.", color: .systemOrange)
        case .stopped:
            stopTryIt()
            setStatus("")
        case .waiting, .unrelated:
            break
        }
    }

    private func stopTryIt() {
        session?.stop()
        session = nil
        tryButton.title = "Try It"
    }

    func windowWillClose(_ notification: Notification) { stopTryIt() }

    func windowDidResignKey(_ notification: Notification) {
        guard session != nil else { return }
        stopTryIt()
        setStatus("")
    }
}

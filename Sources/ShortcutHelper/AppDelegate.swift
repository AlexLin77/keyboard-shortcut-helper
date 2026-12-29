import AppKit
import ShortcutCore

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var tips: [Tip] = []
    private var window: TipWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = makeMenu()
        do {
            guard let url = Bundle.main.url(forResource: "shortcuts", withExtension: "json") else {
                throw CocoaError(.fileNoSuchFile)
            }
            tips = try TipLibrary.load(from: url)
            guard !tips.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
        } catch {
            NSApp.activate(ignoringOtherApps: true)
            NSAlert(error: error).runModal()
            NSApp.terminate(nil)
            return
        }

        window = TipWindowController(
            tips: tips,
            canShowEachDay: LoginItem.appHasPermanentLocation,
            showEachDay: Settings.showEachDay,
            onShowEachDayChange: { [weak self] in self?.setShowEachDay($0) ?? false }
        )
        if LoginItem.appHasPermanentLocation {
            // Rewritten at each launch in case the app has moved.
            do { try LoginItem.setEnabled(Settings.showEachDay) } catch { NSLog("Login item: \(error)") }
        }

        let center = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.didWakeNotification, NSWorkspace.screensDidWakeNotification,
                     NSWorkspace.sessionDidBecomeActiveNotification] {
            center.addObserver(self, selector: #selector(showIfDue), name: name, object: nil)
        }

        if CommandLine.arguments.contains(LoginItem.launchArgument) {
            showIfDue()
        } else {
            showToday()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showToday()
        return false
    }

    @objc private func showIfDue() {
        guard Settings.showEachDay, Settings.lastRecord?.day != DailyTip.day(for: Date()) else { return }
        window?.show(tipAt: todaysIndex(), takingFocus: false)
    }

    private func showToday() {
        window?.show(tipAt: todaysIndex(), takingFocus: true)
    }

    private func todaysIndex() -> Int {
        let record = DailyTip.record(for: DailyTip.day(for: Date()), after: Settings.lastRecord, in: tips)
        Settings.lastRecord = record
        return tips.firstIndex { $0.id == record.tipID } ?? 0
    }

    /// Returns the setting now in effect.
    private func setShowEachDay(_ enabled: Bool) -> Bool {
        do {
            try LoginItem.setEnabled(enabled)
            Settings.showEachDay = enabled
        } catch {
            NSAlert(error: error).runModal()
        }
        return Settings.showEachDay
    }

    /// Never visible, because the app has no menu bar, but it provides Cmd-W and Cmd-Q.
    private func makeMenu() -> NSMenu {
        let items = NSMenu()
        items.addItem(withTitle: "Close", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        items.addItem(withTitle: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        let holder = NSMenuItem()
        holder.submenu = items
        let menu = NSMenu()
        menu.addItem(holder)
        return menu
    }
}

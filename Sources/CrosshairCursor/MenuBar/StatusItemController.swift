import AppKit

/// Menu bar icon with the commands Show Events, Settings, and Quit.
final class StatusItemController: NSObject, NSMenuItemValidation {
    private let openSettings: () -> Void
    private let isShowingEvents: () -> Bool
    private let toggleEvents: () -> Void
    private var statusItem: NSStatusItem?

    /// - Parameters:
    ///   - isShowingEvents: Returns the current state of the event display. The menu reads it each time it opens.
    ///   - toggleEvents: Turns the event display on or off.
    init(
        openSettings: @escaping () -> Void,
        isShowingEvents: @escaping () -> Bool,
        toggleEvents: @escaping () -> Void
    ) {
        self.openSettings = openSettings
        self.isShowingEvents = isShowingEvents
        self.toggleEvents = toggleEvents
    }

    func install() {
        let eventsItem = NSMenuItem(title: "Show Events", action: #selector(switchEvents), keyEquivalent: "")
        eventsItem.target = self
        let settingsItem = NSMenuItem(title: "Settings…", action: #selector(showSettings), keyEquivalent: ",")
        settingsItem.target = self

        let menu = NSMenu()
        menu.items = [
            eventsItem,
            settingsItem,
            .separator(),
            NSMenuItem(title: "Quit Crosshair Cursor", action: #selector(NSApplication.terminate), keyEquivalent: "q"),
        ]

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "scope", accessibilityDescription: "Crosshair Cursor")
        item.menu = menu
        statusItem = item
    }

    /// Shows a check mark at Show Events while the event display is on.
    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        if menuItem.action == #selector(switchEvents) {
            menuItem.state = isShowingEvents() ? .on : .off
        }
        return true
    }

    @objc private func switchEvents() {
        toggleEvents()
    }

    @objc private func showSettings() {
        openSettings()
    }
}

import AppKit

/// Menu bar icon with the commands Settings and Quit.
final class StatusItemController: NSObject {
    private let openSettings: () -> Void
    private var statusItem: NSStatusItem?

    init(openSettings: @escaping () -> Void) {
        self.openSettings = openSettings
    }

    func install() {
        let settingsItem = NSMenuItem(title: "Settings…", action: #selector(showSettings), keyEquivalent: ",")
        settingsItem.target = self

        let menu = NSMenu()
        menu.items = [
            settingsItem,
            .separator(),
            NSMenuItem(title: "Quit Crosshair Cursor", action: #selector(NSApplication.terminate), keyEquivalent: "q"),
        ]

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "scope", accessibilityDescription: "Crosshair Cursor")
        item.menu = menu
        statusItem = item
    }

    @objc private func showSettings() {
        openSettings()
    }
}

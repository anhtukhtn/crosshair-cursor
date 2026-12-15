import AppKit
import SwiftUI

/// Owns the single settings window.
final class SettingsWindowController {
    private let window: NSWindow

    init(store: StyleStore, loginItem: LoginItem) {
        let view = SettingsView(store: store, loginItem: loginItem)
        window = NSWindow(contentViewController: NSHostingController(rootView: view))
        window.title = "Crosshair Cursor Settings"
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.collectionBehavior = .moveToActiveSpace
        window.center()
    }

    func show() {
        NSApplication.shared.activate()
        window.makeKeyAndOrderFront(nil)
    }
}

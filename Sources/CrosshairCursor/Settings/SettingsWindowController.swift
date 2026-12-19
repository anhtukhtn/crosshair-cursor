import AppKit
import SwiftUI

/// Owns the single settings window.
final class SettingsWindowController {
    private let window: NSWindow

    init(store: StyleStore, clickEffect: ClickEffect, typingEffect: TypingEffect, eventDisplay: EventDisplay,
        loginItem: LoginItem) {
        let view = SettingsView(
            store: store,
            clickEffect: clickEffect,
            typingEffect: typingEffect,
            eventDisplay: eventDisplay,
            loginItem: loginItem
        )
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
        // macOS can refuse the activation. The window then opens behind the active app without this call.
        window.orderFrontRegardless()
    }
}

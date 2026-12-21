import AppKit

/// Creates the modules and connects them to the shared state.
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let store = StyleStore()
    private let loginItem = LoginItem()
    private let pointerMotion = PointerMotion()
    // A moving pointer shows the lines at full Line Alpha, also during text input.
    private lazy var overlays: OverlayController = OverlayController(
        store: store,
        lineAlphaLimit: { [unowned self] in
            pointerMotion.isMoving(at: NSEvent.mouseLocation) ? 1 : typingEffect.currentLineAlphaLimit
        }
    )
    private lazy var clickEffect = ClickEffect(show: { [unowned self] in overlays.pulse($0, at: $1) })
    private lazy var caretLine = CaretLine(store: store)
    private lazy var typingEffect: TypingEffect = TypingEffect(
        moveCaretLine: { [unowned self] in
            caretLine.move(
                to: $0,
                position: typingEffect.caretLinePosition,
                width: typingEffect.caretLineWidth,
                heightScale: typingEffect.caretLineHeight
            )
        },
        show: { [unowned self] in overlays.pulse($0, at: $1) }
    )
    private lazy var eventDisplay: EventDisplay = EventDisplay(show: { [unowned self] in eventPanel.show() })
    private lazy var eventPanel = EventPanel(display: eventDisplay)
    private lazy var settings = SettingsWindowController(
        store: store,
        clickEffect: clickEffect,
        typingEffect: typingEffect,
        eventDisplay: eventDisplay,
        loginItem: loginItem
    )
    private lazy var statusItem = StatusItemController(
        openSettings: { [unowned self] in settings.show() },
        isShowingEvents: { [unowned self] in eventDisplay.isEnabled },
        toggleEvents: { [unowned self] in eventDisplay.isEnabled.toggle() }
    )

    func applicationDidFinishLaunching(_ notification: Notification) {
        overlays.start()
        clickEffect.refresh()
        typingEffect.refresh()
        eventDisplay.refresh()
        statusItem.install()
    }

    /// Opening the running app again shows the settings.
    /// This gives access when the notch hides the menu bar icon.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        settings.show()
        return false
    }
}

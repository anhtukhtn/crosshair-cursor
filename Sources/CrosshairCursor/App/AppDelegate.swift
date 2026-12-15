import AppKit

/// Creates the modules and connects them to the shared state.
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let store = StyleStore()
    private let loginItem = LoginItem()
    private lazy var overlays = OverlayController(store: store)
    private lazy var settings = SettingsWindowController(store: store, loginItem: loginItem)
    private lazy var statusItem = StatusItemController(openSettings: { [unowned self] in settings.show() })

    func applicationDidFinishLaunching(_ notification: Notification) {
        overlays.start()
        statusItem.install()
    }

    /// Opening the running app again shows the settings.
    /// This gives access when the notch hides the menu bar icon.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        settings.show()
        return false
    }
}

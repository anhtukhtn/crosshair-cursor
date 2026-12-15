import AppKit

/// Keeps exactly one overlay per connected screen.
final class OverlayController: NSObject {
    private let store: StyleStore
    private var overlays: [ScreenOverlay] = []

    init(store: StyleStore) {
        self.store = store
    }

    func start() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(rebuild),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
        rebuild()
    }

    @objc private func rebuild() {
        overlays.forEach { $0.stop() }
        overlays = NSScreen.screens.map { ScreenOverlay(screen: $0, store: store) }
    }
}

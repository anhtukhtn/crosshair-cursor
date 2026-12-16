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

    /// Shows a pulse at a point in AppKit screen coordinates.
    func pulse(_ shape: PulseShape, at point: CGPoint) {
        overlays.forEach { $0.pulse(shape, at: point) }
    }

    @objc private func rebuild() {
        overlays.forEach { $0.stop() }
        overlays = NSScreen.screens.map { ScreenOverlay(screen: $0, store: store) }
    }
}

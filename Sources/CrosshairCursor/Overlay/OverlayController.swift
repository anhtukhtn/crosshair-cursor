import AppKit

/// Keeps exactly one overlay per connected screen.
final class OverlayController: NSObject {
    private let store: StyleStore
    private let lineAlphaLimit: () -> Double
    private var overlays: [ScreenOverlay] = []

    /// - Parameter lineAlphaLimit: Returns the highest alpha that the lines can have now. Every frame calls it.
    init(store: StyleStore, lineAlphaLimit: @escaping () -> Double) {
        self.store = store
        self.lineAlphaLimit = lineAlphaLimit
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
        overlays = NSScreen.screens.map { ScreenOverlay(screen: $0, store: store, lineAlphaLimit: lineAlphaLimit) }
    }
}

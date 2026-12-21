import AppKit

/// Redraws the lines of one screen in step with the refresh rate of that screen.
final class ScreenOverlay: NSObject {
    private let screenFrame: CGRect
    private let scale: CGFloat
    private let store: StyleStore
    private let lineAlphaLimit: () -> Double
    private let view: CrosshairView
    private let window: OverlayWindow
    private var displayLink: CADisplayLink?
    private var geometry: CrosshairGeometry?
    private var style: CrosshairStyle?
    private var lineOpacity = 1.0

    init(screen: NSScreen, store: StyleStore, lineAlphaLimit: @escaping () -> Double) {
        screenFrame = screen.frame
        scale = screen.backingScaleFactor
        self.store = store
        self.lineAlphaLimit = lineAlphaLimit
        view = CrosshairView(frame: CGRect(origin: .zero, size: screen.frame.size))
        window = OverlayWindow(frame: screen.frame, contentView: view)
        super.init()

        window.orderFrontRegardless()
        // The .common mode keeps the lines moving while a menu or a slider tracks the mouse.
        displayLink = screen.displayLink(target: self, selector: #selector(tick))
        displayLink?.add(to: .main, forMode: .common)
    }

    /// Must be called before release, because the display link retains this object.
    func stop() {
        displayLink?.invalidate()
        displayLink = nil
        window.close()
    }

    /// Shows a pulse when `point` is on this screen.
    func pulse(_ shape: PulseShape, at point: CGPoint) {
        guard NSMouseInRect(point, screenFrame, false) else { return }
        view.pulse(
            shape,
            at: CGPoint(x: point.x - screenFrame.minX, y: point.y - screenFrame.minY),
            color: store.style.color
        )
    }

    @objc private func tick() {
        updateGeometry()
        updateStyle()
        updateLineOpacity()
    }

    private func updateGeometry() {
        let current = CrosshairGeometry(
            cursor: NSEvent.mouseLocation,
            screenFrame: screenFrame,
            scale: scale,
            thickness: store.style.lineWidth
        )
        guard current != geometry else { return }
        geometry = current
        view.move(to: current)
    }

    private func updateStyle() {
        let current = store.style
        guard current != style else { return }
        style = current
        view.setColor(current.color)
        // Window alpha applies to both lines as one image.
        // Alpha on each line would make the intersection darker.
        window.alphaValue = current.alpha
    }

    private func updateLineOpacity() {
        let current = store.style.opacity(limitedTo: lineAlphaLimit())
        guard current != lineOpacity else { return }
        lineOpacity = current
        view.setLineOpacity(current)
    }
}

import AppKit

/// Redraws the lines of one screen in step with the refresh rate of that screen.
final class ScreenOverlay: NSObject {
    private struct Frame: Equatable {
        let geometry: CrosshairGeometry?
        let style: CrosshairStyle
    }

    private let screenFrame: CGRect
    private let scale: CGFloat
    private let store: StyleStore
    private let view: CrosshairView
    private let window: OverlayWindow
    private var displayLink: CADisplayLink?
    private var lastFrame: Frame?

    init(screen: NSScreen, store: StyleStore) {
        screenFrame = screen.frame
        scale = screen.backingScaleFactor
        self.store = store
        view = CrosshairView(frame: CGRect(origin: .zero, size: screen.frame.size))
        window = OverlayWindow(screen: screen, contentView: view)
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

    @objc private func tick() {
        let frame = Frame(
            geometry: CrosshairGeometry(cursor: NSEvent.mouseLocation, screenFrame: screenFrame, scale: scale),
            style: store.style
        )
        guard frame != lastFrame else { return }
        lastFrame = frame

        view.render(geometry: frame.geometry, color: frame.style.color)
        // Window alpha applies to both lines as one image.
        // Alpha on each line would make the intersection darker.
        window.alphaValue = frame.style.alpha
    }
}

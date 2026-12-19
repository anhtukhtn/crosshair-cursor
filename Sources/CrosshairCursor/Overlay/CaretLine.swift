import AppKit

/// Covers the blinking insertion point of other apps with a steady line in the configured color.
final class CaretLine {
    private let store: StyleStore
    private let line = NSView()
    private let window: OverlayWindow

    init(store: StyleStore) {
        self.store = store
        let content = NSView()
        line.wantsLayer = true
        content.addSubview(line)
        window = OverlayWindow(frame: .zero, contentView: content)
    }

    /// Hides the line when `caret` is `nil`.
    /// - Parameters:
    ///   - caret: Drawn area of the caret. The origin is the top-left corner of the primary screen.
    ///   - position: Distance between the left edges of the caret and the line. A positive value moves the line right.
    ///   - width: Line width in points.
    ///   - heightScale: Line height as a multiple of the caret height.
    func move(to caret: CGRect?, position: CGFloat, width: CGFloat, heightScale: CGFloat) {
        guard let caret, let primaryScreen = NSScreen.screens.first else {
            window.orderOut(nil)
            return
        }
        let frame = CaretLineGeometry.frame(
            covering: caret,
            position: position,
            width: width,
            heightScale: heightScale,
            primaryScreenHeight: primaryScreen.frame.height
        )
        // macOS moves windows to whole points only. The line inside the window keeps its exact position.
        window.setFrame(frame.integral, display: false)
        line.frame = window.contentView?.backingAlignedRect(
            window.convertFromScreen(frame),
            options: [.alignMinXOutward, .alignWidthNearest, .alignMinYOutward, .alignMaxYOutward]
        ) ?? .zero
        // The line has no alpha, because the insertion point below it must stay hidden.
        line.layer?.backgroundColor = store.style.color.cgColor
        if !window.isVisible { window.orderFrontRegardless() }
        // Without this call, the new position reaches the screen several milliseconds later.
        CATransaction.flush()
    }
}

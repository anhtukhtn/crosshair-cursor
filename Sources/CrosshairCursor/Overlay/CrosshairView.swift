import AppKit

/// Draws the two lines as solid layers, and the pulses above them.
final class CrosshairView: NSView {
    private let horizontalLine = CALayer()
    private let verticalLine = CALayer()

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        [horizontalLine, verticalLine].forEach { layer?.addSublayer($0) }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    /// Hides both lines when `geometry` is `nil`.
    func move(to geometry: CrosshairGeometry?) {
        withoutAnimation {
            horizontalLine.frame = geometry?.horizontal ?? .zero
            verticalLine.frame = geometry?.vertical ?? .zero
        }
    }

    func setColor(_ color: NSColor) {
        withoutAnimation {
            horizontalLine.backgroundColor = color.cgColor
            verticalLine.backgroundColor = color.cgColor
        }
    }

    func pulse(_ shape: PulseShape, at center: CGPoint, color: NSColor) {
        guard let layer else { return }
        Pulse.run(shape, at: center, color: color, in: layer)
    }

    private func withoutAnimation(_ changes: () -> Void) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        changes()
        CATransaction.commit()
    }
}

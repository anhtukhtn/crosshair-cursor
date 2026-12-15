import AppKit

/// Draws the two lines as solid layers.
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
    func render(geometry: CrosshairGeometry?, color: NSColor) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        horizontalLine.frame = geometry?.horizontal ?? .zero
        verticalLine.frame = geometry?.vertical ?? .zero
        horizontalLine.backgroundColor = color.cgColor
        verticalLine.backgroundColor = color.cgColor
        CATransaction.commit()
    }
}

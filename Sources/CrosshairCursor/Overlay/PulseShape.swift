import AppKit

/// Shapes that a pulse can show. `size` is the width and the height in points at the start of the pulse.
enum PulseShape: Equatable {
    /// Marks a typed character.
    case crosshair(size: CGFloat)
    /// Marks a click.
    case circle(size: CGFloat)

    /// Line thickness in points.
    private static let thickness: CGFloat = 2

    func makeLayer(color: NSColor) -> CALayer {
        let layer = CALayer()
        switch self {
        case .crosshair(let size):
            layer.bounds = CGRect(x: 0, y: 0, width: size, height: size)
            let inset = (size - Self.thickness) / 2
            layer.sublayers = [layer.bounds.insetBy(dx: 0, dy: inset), layer.bounds.insetBy(dx: inset, dy: 0)].map {
                let line = CALayer()
                line.frame = $0
                line.backgroundColor = color.cgColor
                return line
            }
        case .circle(let size):
            layer.bounds = CGRect(x: 0, y: 0, width: size, height: size)
            layer.cornerRadius = size / 2
            layer.borderWidth = Self.thickness
            layer.borderColor = color.cgColor
        }
        return layer
    }
}

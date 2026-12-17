import Foundation

/// Rectangle of the caret line in AppKit screen coordinates.
enum CaretLineGeometry {
    /// - Parameters:
    ///   - caret: Drawn area of the caret. The origin is the top-left corner of the primary screen.
    ///   - position: Distance between the left edges of the caret and the line. A positive value moves the line right.
    ///   - width: Line width in points.
    ///   - primaryScreenHeight: Height of the primary screen in points.
    static func frame(
        covering caret: CGRect, position: CGFloat, width: CGFloat, primaryScreenHeight: CGFloat
    ) -> CGRect {
        CGRect(
            x: caret.minX + position,
            y: (primaryScreenHeight - caret.maxY).rounded(.down),
            width: width,
            height: caret.height.rounded(.up)
        )
    }
}

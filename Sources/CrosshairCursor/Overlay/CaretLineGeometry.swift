import Foundation

/// Rectangle of the caret line in AppKit screen coordinates.
enum CaretLineGeometry {
    /// - Parameters:
    ///   - caret: Drawn area of the caret. The origin is the top-left corner of the primary screen.
    ///   - position: Distance between the left edges of the caret and the line. A positive value moves the line right.
    ///   - width: Line width in points.
    ///   - heightScale: Line height as a multiple of the caret height. The line and the caret have the same vertical center.
    ///   - primaryScreenHeight: Height of the primary screen in points.
    static func frame(
        covering caret: CGRect, position: CGFloat, width: CGFloat, heightScale: CGFloat, primaryScreenHeight: CGFloat
    ) -> CGRect {
        let height = caret.height * heightScale
        return CGRect(
            x: caret.minX + position,
            y: (primaryScreenHeight - caret.midY - height / 2).rounded(.down),
            width: width,
            height: height.rounded(.up)
        )
    }
}

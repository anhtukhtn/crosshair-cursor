import Foundation

/// Line rectangles for one screen, in screen-local coordinates with a bottom-left origin.
struct CrosshairGeometry: Equatable {
    let horizontal: CGRect
    let vertical: CGRect

    /// Returns `nil` when the cursor is on another screen.
    /// - Parameter thickness: Line width in points.
    init?(cursor: CGPoint, screenFrame: CGRect, scale: CGFloat, thickness: CGFloat = 1) {
        // NSMouseInRect includes the top pixel row, where cursor.y == screenFrame.maxY.
        // CGRect.contains excludes that row.
        guard NSMouseInRect(cursor, screenFrame, false) else { return nil }

        let size = screenFrame.size
        horizontal = CGRect(
            x: 0,
            y: Self.lineOrigin(
                center: cursor.y - screenFrame.minY, length: size.height, scale: scale, thickness: thickness
            ),
            width: size.width,
            height: thickness
        )
        vertical = CGRect(
            x: Self.lineOrigin(
                center: cursor.x - screenFrame.minX, length: size.width, scale: scale, thickness: thickness
            ),
            y: 0,
            width: thickness,
            height: size.height
        )
    }

    /// Centers the line on the cursor, aligns it to device pixels, and keeps it fully on the screen.
    private static func lineOrigin(center: CGFloat, length: CGFloat, scale: CGFloat, thickness: CGFloat) -> CGFloat {
        let aligned = ((center - thickness / 2) * scale).rounded() / scale
        return min(max(aligned, 0), length - thickness)
    }
}

import AppKit
import SwiftUI

/// Shows the event history at the bottom-right corner of the screen with the pointer.
final class EventPanel {
    /// Area of the panel in points. The entries use only the part that they need.
    private static let size = CGSize(width: 600, height: 320)
    /// Distance in points to the screen edges, the Dock, and the menu bar.
    private static let margin: CGFloat = 20

    private let window: OverlayWindow

    init(display: EventDisplay) {
        let view = NSHostingView(rootView: EventPanelView(display: display))
        // The window keeps its own size instead of the size of the entries.
        view.sizingOptions = []
        window = OverlayWindow(frame: CGRect(origin: .zero, size: Self.size), contentView: view)
    }

    /// Moves the panel to the screen with the pointer and shows it.
    func show() {
        let pointer = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { NSMouseInRect(pointer, $0.frame, false) }) ?? NSScreen.main
        else { return }
        window.setFrame(Self.frame(in: screen.visibleFrame), display: false)
        if !window.isVisible { window.orderFrontRegardless() }
    }

    /// - Parameter visibleFrame: Screen area without the menu bar and the Dock.
    static func frame(in visibleFrame: CGRect) -> CGRect {
        CGRect(
            x: visibleFrame.maxX - margin - size.width,
            y: visibleFrame.minY + margin,
            width: size.width,
            height: size.height
        )
    }
}

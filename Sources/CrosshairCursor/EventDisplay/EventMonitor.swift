import AppKit

/// Event monitoring that `EventDisplay` needs. Tests replace the system monitor through this protocol.
protocol EventMonitoring {
    /// - Parameter showsKeys: Includes key events. macOS delivers them only with the Accessibility permission.
    func start(showsKeys: Bool, onLabel: @escaping (InputLabel) -> Void)
    func stop()
}

/// Reports keys, clicks, pointer moves, scrolls, and trackpad gestures in other apps.
/// It does not store or forward the events. macOS does not deliver keys from password fields.
final class EventMonitor: EventMonitoring {
    private static let pointerEvents: NSEvent.EventTypeMask = [
        .leftMouseDown, .rightMouseDown, .otherMouseDown, .mouseMoved, .leftMouseDragged,
        .scrollWheel, .magnify, .rotate, .swipe, .smartMagnify,
    ]

    private var monitor: Any?
    private var showsKeys = false

    func start(showsKeys: Bool, onLabel: @escaping (InputLabel) -> Void) {
        guard monitor == nil || showsKeys != self.showsKeys else { return }
        stop()
        self.showsKeys = showsKeys
        let events = showsKeys ? Self.pointerEvents.union(.keyDown) : Self.pointerEvents
        monitor = NSEvent.addGlobalMonitorForEvents(matching: events) { event in
            EventLabel.label(for: event).map(onLabel)
        }
    }

    func stop() {
        monitor.map(NSEvent.removeMonitor)
        monitor = nil
    }
}

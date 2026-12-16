import AppKit

/// Click operations that `ClickEffect` needs. Tests replace the system monitor through this protocol.
protocol ClickMonitoring {
    func start(onClick: @escaping (CGPoint) -> Void)
    func stop()
}

/// Reports the position of each mouse click, for every button. It needs no system permission.
final class ClickMonitor: ClickMonitoring {
    private static let clicks: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown]

    private var monitors: [Any] = []

    /// - Parameter onClick: Receives the position in AppKit screen coordinates.
    func start(onClick: @escaping (CGPoint) -> Void) {
        guard monitors.isEmpty else { return }
        // The global monitor receives clicks in other apps. The local monitor receives clicks in this app.
        monitors = [
            NSEvent.addGlobalMonitorForEvents(matching: Self.clicks) { _ in onClick(NSEvent.mouseLocation) },
            NSEvent.addLocalMonitorForEvents(matching: Self.clicks) { event in
                onClick(NSEvent.mouseLocation)
                return event
            },
        ].compactMap { $0 }
    }

    func stop() {
        monitors.forEach(NSEvent.removeMonitor)
        monitors = []
    }
}

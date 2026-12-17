import AppKit

/// Caret tracking that `TypingEffect` needs. Tests replace the system monitor through this protocol.
protocol CaretMonitoring {
    /// - Parameter onChange: Receives the new caret frame, or `nil` when no caret is visible.
    ///   The origin is the top-left corner of the primary screen.
    func start(onChange: @escaping (CGRect?) -> Void)
    /// Reports `nil` when a caret is visible.
    func stop()
}

/// Follows the caret of other apps. macOS has no notification that covers typing, scrolling, and window moves.
final class CaretMonitor: CaretMonitoring {
    /// Pause between two checks while a caret is visible.
    private static let trackingInterval = Duration.milliseconds(30)
    /// Pause between two checks while no caret is visible.
    private static let searchInterval = Duration.milliseconds(250)

    /// Separate from the locator of the typing crosshair, so the checks never delay that effect.
    private let locator = CaretLocator()
    private var checks: Task<Void, Never>?
    private var onChange: ((CGRect?) -> Void)?
    private var frame: CGRect?

    func start(onChange: @escaping (CGRect?) -> Void) {
        guard checks == nil else { return }
        self.onChange = onChange
        checks = Task { [weak self] in
            while !Task.isCancelled {
                await self?.check()
                try? await Task.sleep(for: self?.frame == nil ? Self.searchInterval : Self.trackingInterval)
            }
        }
    }

    func stop() {
        checks?.cancel()
        checks = nil
        report(nil)
        onChange = nil
    }

    private func check() async {
        let current: CGRect? = if let app = FrontmostApp.other {
            await locator.visibleCaretFrame(frontmostApp: app)
        } else {
            nil
        }
        // The monitor can stop while the other app prepares its reply.
        guard !Task.isCancelled else { return }
        report(current)
    }

    private func report(_ current: CGRect?) {
        guard current != frame else { return }
        frame = current
        onChange?(current)
    }
}

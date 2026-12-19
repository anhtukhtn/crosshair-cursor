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
    /// Keeps the line close to the caret while the user types.
    private static let movingInterval = Duration.milliseconds(8)
    private static let restingInterval = Duration.milliseconds(30)
    private static let searchInterval = Duration.milliseconds(250)
    /// Time after the last change during which the caret still counts as moving.
    private static let movingPeriod = Duration.seconds(1)

    /// Separate from the locator of the typing crosshair, so the checks never delay that effect.
    private let locator = CaretLocator()
    private var checks: Task<Void, Never>?
    private var onChange: ((CGRect?) -> Void)?
    private var frame: CGRect?
    private var lastChange: ContinuousClock.Instant?

    /// Pause before the next check.
    /// - No visible caret: long, because nothing is drawn.
    /// - Moving caret: short, so the line has almost no delay.
    /// - Resting caret: medium, so the processor load stays low.
    private var interval: Duration {
        guard frame != nil else { return Self.searchInterval }
        let isMoving = lastChange.map { $0.duration(to: .now) < Self.movingPeriod } ?? false
        return isMoving ? Self.movingInterval : Self.restingInterval
    }

    func start(onChange: @escaping (CGRect?) -> Void) {
        guard checks == nil else { return }
        self.onChange = onChange
        checks = Task { [weak self] in
            while !Task.isCancelled {
                await self?.check()
                // Without the tolerance, macOS can extend the pause.
                try? await Task.sleep(for: self?.interval ?? Self.searchInterval, tolerance: .zero)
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
        lastChange = .now
        onChange?(current)
    }
}

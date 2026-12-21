import CoreGraphics
import Foundation

/// Reports whether the pointer is moving.
/// - The pointer counts as moving for `stillPeriod` seconds after its location last changed.
/// - The first location is no movement.
final class PointerMotion {
    /// Seconds without a location change after which the pointer counts as still.
    static let stillPeriod: TimeInterval = 0.5

    private let now: () -> TimeInterval
    private var location: CGPoint?
    private var lastMoveTime = -TimeInterval.infinity

    /// - Parameter now: Returns the current time in seconds. Only differences between two times are used.
    init(now: @escaping () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }) {
        self.now = now
    }

    /// Records `current` and returns whether the pointer is moving.
    func isMoving(at current: CGPoint) -> Bool {
        let time = now()
        if let location, location != current { lastMoveTime = time }
        location = current
        return time - lastMoveTime < Self.stillPeriod
    }
}

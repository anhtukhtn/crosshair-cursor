import CoreGraphics
import Foundation
import Testing
@testable import CrosshairCursor

struct PointerMotionTests {
    private final class Clock {
        var time = 100.0
    }

    private let clock = Clock()
    private var motion: PointerMotion { PointerMotion(now: { [clock] in clock.time }) }

    @Test func firstLocationIsNotMovement() {
        #expect(!motion.isMoving(at: CGPoint(x: 10, y: 10)))
    }

    @Test func sameLocationIsNotMovement() {
        let motion = motion
        _ = motion.isMoving(at: CGPoint(x: 10, y: 10))
        clock.time += 0.1
        #expect(!motion.isMoving(at: CGPoint(x: 10, y: 10)))
    }

    @Test func changedLocationIsMovement() {
        let motion = motion
        _ = motion.isMoving(at: CGPoint(x: 10, y: 10))
        clock.time += 0.01
        #expect(motion.isMoving(at: CGPoint(x: 11, y: 10)))
    }

    @Test func movementLastsUntilTheStillPeriodEnds() {
        let motion = motion
        _ = motion.isMoving(at: CGPoint(x: 10, y: 10))
        _ = motion.isMoving(at: CGPoint(x: 20, y: 10))
        clock.time += PointerMotion.stillPeriod - 0.01
        #expect(motion.isMoving(at: CGPoint(x: 20, y: 10)))
        clock.time += 0.01
        #expect(!motion.isMoving(at: CGPoint(x: 20, y: 10)))
    }

    @Test func repeatedCallsInOneFrameKeepTheMovement() {
        let motion = motion
        _ = motion.isMoving(at: CGPoint(x: 10, y: 10))
        #expect(motion.isMoving(at: CGPoint(x: 20, y: 10)))
        #expect(motion.isMoving(at: CGPoint(x: 20, y: 10)))
    }
}

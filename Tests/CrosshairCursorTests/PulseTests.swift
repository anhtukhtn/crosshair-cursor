import AppKit
import Testing
@testable import CrosshairCursor

struct PulseTests {
    private let parent = CALayer()

    @Test(arguments: [PulseShape.crosshair(size: 120, thickness: 2), .circle(size: 100)])
    func pulseIsCenteredAndInvisibleAfterItsAnimation(shape: PulseShape) throws {
        Pulse.run(shape, at: CGPoint(x: 30, y: 40), color: .red, in: parent)
        let layer = try #require(parent.sublayers?.first)
        #expect(layer.position == CGPoint(x: 30, y: 40))
        #expect(layer.animation(forKey: "pulse") != nil)
        #expect(layer.opacity == 0)
    }

    @Test func pulseStartsLargeAndEndsSmall() throws {
        Pulse.run(.circle(size: 100), at: .zero, color: .red, in: parent)
        let pulse = try #require(parent.sublayers?.first?.animation(forKey: "pulse") as? CAAnimationGroup)
        let scale = try #require(
            pulse.animations?.compactMap { $0 as? CABasicAnimation }.first { $0.keyPath == "transform.scale" }
        )
        let start = try #require(scale.fromValue as? CGFloat)
        let end = try #require(scale.toValue as? CGFloat)
        #expect(start == 1)
        #expect(end < start)
    }

    @Test func crosshairLinesHaveTheRequestedWidth() throws {
        let lines = try #require(PulseShape.crosshair(size: 100, thickness: 6).makeLayer(color: .red).sublayers)
        #expect(lines.map(\.frame) == [
            CGRect(x: 0, y: 47, width: 100, height: 6),
            CGRect(x: 47, y: 0, width: 6, height: 100),
        ])
    }

    @Test func crosshairLineWiderThanTheCrosshairFillsIt() throws {
        let lines = try #require(PulseShape.crosshair(size: 10, thickness: 20).makeLayer(color: .red).sublayers)
        #expect(lines.allSatisfy { $0.frame == CGRect(x: 0, y: 0, width: 10, height: 10) })
    }

    @Test func circleIsRoundAndHasTheRequestedSize() {
        let layer = PulseShape.circle(size: 100).makeLayer(color: .red)
        #expect(layer.bounds.size == CGSize(width: 100, height: 100))
        #expect(layer.cornerRadius == 50)
    }
}

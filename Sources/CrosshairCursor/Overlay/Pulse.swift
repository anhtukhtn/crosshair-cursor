import AppKit

/// Shows a shape that shrinks, fades out, and then removes itself.
enum Pulse {
    private static let finalScale: CGFloat = 0.15
    /// Duration in seconds.
    private static let duration: CFTimeInterval = 0.45

    static func run(_ shape: PulseShape, at center: CGPoint, color: NSColor, in parent: CALayer) {
        let layer = shape.makeLayer(color: color)
        layer.position = center
        // The fade ends at 0. The layer keeps this value until its removal, so it does not flash.
        layer.opacity = 0

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        CATransaction.setCompletionBlock { layer.removeFromSuperlayer() }
        parent.addSublayer(layer)
        layer.add(makeAnimation(), forKey: "pulse")
        CATransaction.commit()
    }

    private static func makeAnimation() -> CAAnimation {
        let pulse = CAAnimationGroup()
        pulse.duration = duration
        pulse.animations = [
            // The constant speed keeps the large shape visible. An ease-out curve shrinks it too early.
            makeAnimation("transform.scale", to: finalScale, timing: .linear),
            // The fade starts slowly, so the shape stays visible while it shrinks.
            makeAnimation("opacity", to: 0, timing: .easeIn),
        ]
        return pulse
    }

    private static func makeAnimation(
        _ keyPath: String, to value: CGFloat, timing: CAMediaTimingFunctionName
    ) -> CAAnimation {
        let animation = CABasicAnimation(keyPath: keyPath)
        animation.fromValue = 1
        animation.toValue = value
        animation.timingFunction = CAMediaTimingFunction(name: timing)
        // A group animation does not pass its duration to its members.
        animation.duration = duration
        return animation
    }
}

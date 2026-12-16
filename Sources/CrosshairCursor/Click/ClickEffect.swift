import Foundation
import Observation

/// Connects the click monitor and the overlay. Saves the on/off setting.
@Observable
final class ClickEffect {
    private static let enabledKey = "clickEffectEnabled"
    private static let sizeKey = "clickEffectSize"

    /// Permitted circle sizes in points.
    static let sizes = 20.0...300.0
    private static let standardSize = 100.0

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let monitor: ClickMonitoring
    @ObservationIgnored private let show: (PulseShape, CGPoint) -> Void

    var isEnabled: Bool {
        didSet {
            defaults.set(isEnabled, forKey: Self.enabledKey)
            refresh()
        }
    }

    /// Width of the circle in points at the start of the effect.
    var size: Double {
        didSet { defaults.set(size, forKey: Self.sizeKey) }
    }

    /// - Parameter show: Receives the click position in AppKit screen coordinates.
    init(
        defaults: UserDefaults = .standard,
        monitor: ClickMonitoring = ClickMonitor(),
        show: @escaping (PulseShape, CGPoint) -> Void
    ) {
        self.defaults = defaults
        self.monitor = monitor
        self.show = show
        // The effect is on until the user turns it off.
        isEnabled = defaults.object(forKey: Self.enabledKey) as? Bool ?? true
        size = (defaults.object(forKey: Self.sizeKey) as? Double ?? Self.standardSize).clamped(to: Self.sizes)
    }

    /// Applies the setting.
    func refresh() {
        if isEnabled {
            monitor.start { [weak self] point in
                guard let self else { return }
                show(.circle(size: size), point)
            }
        } else {
            monitor.stop()
        }
    }
}

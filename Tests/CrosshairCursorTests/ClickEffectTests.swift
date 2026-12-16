import Foundation
import Testing
@testable import CrosshairCursor

/// Serialized, because all tests share one defaults domain.
@Suite(.serialized)
struct ClickEffectTests {
    /// Replaces the click monitor, so the tests never read real clicks.
    private final class FakeMonitor: ClickMonitoring {
        var onClick: ((CGPoint) -> Void)?
        func start(onClick: @escaping (CGPoint) -> Void) { self.onClick = onClick }
        func stop() { onClick = nil }
    }

    private let monitor = FakeMonitor()

    private func withDefaults(_ body: (UserDefaults) throws -> Void) throws {
        let suite = "CrosshairCursorTests.click"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }
        try body(defaults)
    }

    @Test func isOnAtFirstLaunchAndShowsEachClick() throws {
        try withDefaults { defaults in
            var shown: [(shape: PulseShape, point: CGPoint)] = []
            let effect = ClickEffect(defaults: defaults, monitor: monitor) { shown.append(($0, $1)) }
            effect.refresh()
            #expect(effect.isEnabled)
            monitor.onClick?(CGPoint(x: 3, y: 4))
            #expect(shown.map(\.point) == [CGPoint(x: 3, y: 4)])
        }
    }

    @Test func sizeAppliesToTheNextClickAndSurvivesARelaunch() throws {
        try withDefaults { defaults in
            var shapes: [PulseShape] = []
            let effect = ClickEffect(defaults: defaults, monitor: monitor) { shape, _ in shapes.append(shape) }
            effect.refresh()
            effect.size = 180
            monitor.onClick?(.zero)
            #expect(shapes == [.circle(size: 180)])
            #expect(ClickEffect(defaults: defaults, monitor: monitor) { _, _ in }.size == 180)
        }
    }

    @Test(arguments: [(-5.0, 20.0), (9999.0, 300.0)])
    func limitsAnInvalidSavedSize(saved: Double, expected: Double) throws {
        try withDefaults { defaults in
            defaults.set(saved, forKey: "clickEffectSize")
            #expect(ClickEffect(defaults: defaults, monitor: monitor) { _, _ in }.size == expected)
        }
    }

    @Test func turningOffStopsTheMonitorAndSurvivesARelaunch() throws {
        try withDefaults { defaults in
            let effect = ClickEffect(defaults: defaults, monitor: monitor) { _, _ in }
            effect.refresh()
            effect.isEnabled = false
            #expect(monitor.onClick == nil)

            let relaunched = ClickEffect(defaults: defaults, monitor: monitor) { _, _ in }
            relaunched.refresh()
            #expect(!relaunched.isEnabled)
            #expect(monitor.onClick == nil)

            relaunched.isEnabled = true
            #expect(monitor.onClick != nil)
        }
    }
}

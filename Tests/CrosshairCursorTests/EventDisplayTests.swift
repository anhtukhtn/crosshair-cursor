import Foundation
import Testing
@testable import CrosshairCursor

/// Serialized, because all tests share one defaults domain.
@Suite(.serialized)
struct EventDisplayTests {
    /// Replaces macOS, so the tests never show the permission dialog.
    private final class FakePermission: AccessibilityPermission {
        var isGranted = false
        var requests = 0
        func request() { requests += 1 }
    }

    /// Replaces the event monitor, so the tests never read events.
    private final class FakeMonitor: EventMonitoring {
        var isRunning = false
        var showsKeys = false
        func start(showsKeys: Bool, onLabel: @escaping (InputLabel) -> Void) {
            isRunning = true
            self.showsKeys = showsKeys
        }
        func stop() { isRunning = false }
    }

    private let permission = FakePermission()
    private let monitor = FakeMonitor()

    private func withDefaults(_ body: (UserDefaults) throws -> Void) throws {
        let suite = "CrosshairCursorTests.eventDisplay"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }
        try body(defaults)
    }

    private func makeDisplay(_ defaults: UserDefaults, show: @escaping () -> Void = {}) -> EventDisplay {
        EventDisplay(defaults: defaults, permission: permission, monitor: monitor, show: show)
    }

    @Test func isOnAtFirstLaunchAndShowsClicksWithoutThePermission() throws {
        try withDefaults { defaults in
            let display = makeDisplay(defaults)
            display.refresh()
            #expect(display.isEnabled)
            #expect(monitor.isRunning)
            #expect(!monitor.showsKeys)
            #expect(display.requiresPermission)
            #expect(permission.requests == 0)
        }
    }

    @Test func showsKeysAfterThePermissionIsGranted() throws {
        try withDefaults { defaults in
            let display = makeDisplay(defaults)
            permission.isGranted = true
            display.refresh()
            #expect(monitor.showsKeys)
            #expect(!display.requiresPermission)
        }
    }

    @Test func turningOffStopsTheMonitorAndSurvivesARelaunch() throws {
        try withDefaults { defaults in
            let display = makeDisplay(defaults)
            display.refresh()
            display.record(InputLabel(text: "⌘C", kind: .press))
            display.isEnabled = false
            #expect(!monitor.isRunning)
            #expect(display.history.entries.isEmpty)
            #expect(!makeDisplay(defaults).isEnabled)

            display.isEnabled = true
            #expect(permission.requests == 1)
            #expect(monitor.isRunning)
        }
    }

    @Test func textSizeAndWeightSurviveARelaunchAndAreLimited() throws {
        try withDefaults { defaults in
            #expect(makeDisplay(defaults).textSize == 16)
            #expect(makeDisplay(defaults).textWeight == .regular)

            let display = makeDisplay(defaults)
            display.textSize = 12
            display.textWeight = .light
            #expect(makeDisplay(defaults).textSize == 12)
            #expect(makeDisplay(defaults).textWeight == .light)

            defaults.set(500.0, forKey: "eventDisplayTextSize")
            defaults.set("heavy", forKey: "eventDisplayTextWeight")
            #expect(makeDisplay(defaults).textSize == 40)
            #expect(makeDisplay(defaults).textWeight == .regular)
        }
    }

    @Test func colorsAndBorderWidthSurviveARelaunchAndAreLimited() throws {
        try withDefaults { defaults in
            #expect(makeDisplay(defaults).textColor == .white)
            #expect(makeDisplay(defaults).borderColor == .white)
            #expect(makeDisplay(defaults).borderWidth == 0)

            let yellow = RGBAColor(red: 1, green: 0.8, blue: 0, alpha: 0.5)
            let blue = RGBAColor(red: 0, green: 0, blue: 1, alpha: 1)
            let display = makeDisplay(defaults)
            display.textColor = yellow
            display.borderColor = blue
            display.borderWidth = 1.5
            #expect(makeDisplay(defaults).textColor == yellow)
            #expect(makeDisplay(defaults).borderColor == blue)
            #expect(makeDisplay(defaults).borderWidth == 1.5)

            defaults.set(Data("broken".utf8), forKey: "eventDisplayTextColor")
            defaults.set(50.0, forKey: "eventDisplayBorderWidth")
            #expect(makeDisplay(defaults).textColor == .white)
            #expect(makeDisplay(defaults).borderWidth == 6)
        }
    }

    @Test func eachEventShowsThePanel() throws {
        try withDefaults { defaults in
            var shows = 0
            let display = makeDisplay(defaults) { shows += 1 }
            display.record(InputLabel(text: "Left Click", kind: .press))
            #expect(shows == 1)
            #expect(display.history.entries.map(\.title) == ["Left Click"])
        }
    }

    @Test func thePanelStaysAboveTheDockAtTheRightEdge() {
        let frame = EventPanel.frame(in: CGRect(x: 0, y: 70, width: 1500, height: 750))
        #expect(frame.maxX == 1480)
        #expect(frame.minY == 90)
    }
}

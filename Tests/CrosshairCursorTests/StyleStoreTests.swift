import AppKit
import Testing
@testable import CrosshairCursor

/// Serialized, because all tests share one defaults domain.
@Suite(.serialized)
struct StyleStoreTests {
    /// Runs `body` with an empty defaults domain that is separate from the app.
    private func withDefaults(_ body: (UserDefaults) throws -> Void) throws {
        let suite = "CrosshairCursorTests"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }
        try body(defaults)
    }

    @Test func firstLaunchUsesTheStandardStyle() throws {
        try withDefaults { #expect(StyleStore(defaults: $0).style == .standard) }
    }

    @Test func colorAndAlphaSurviveARelaunch() throws {
        try withDefaults { defaults in
            let style = CrosshairStyle(red: 0, green: 0.5, blue: 1, alpha: 0.25)
            StyleStore(defaults: defaults).style = style
            #expect(StyleStore(defaults: defaults).style == style)
        }
    }

    @Test func lineWidthSurvivesARelaunch() throws {
        try withDefaults { defaults in
            var style = CrosshairStyle.standard
            style.lineWidth = 4.5
            StyleStore(defaults: defaults).style = style
            #expect(StyleStore(defaults: defaults).style.lineWidth == 4.5)
        }
    }

    @Test func styleSavedWithoutALineWidthKeepsItsColorAndGetsTheStandardWidth() throws {
        try withDefaults { defaults in
            defaults.set(Data(#"{"red":0,"green":1,"blue":0,"alpha":0.3}"#.utf8), forKey: "crosshairStyle")
            #expect(StyleStore(defaults: defaults).style == CrosshairStyle(red: 0, green: 1, blue: 0, alpha: 0.3))
            #expect(StyleStore(defaults: defaults).style.lineWidth == 1)
        }
    }

    @Test func savedLineWidthIsLimited() throws {
        try withDefaults { defaults in
            defaults.set(Data(#"{"red":0,"green":1,"blue":0,"alpha":0.3,"lineWidth":99}"#.utf8), forKey: "crosshairStyle")
            #expect(StyleStore(defaults: defaults).style.lineWidth == 20)
        }
    }

    @Test func colorChangeKeepsTheLineWidth() {
        var style = CrosshairStyle.standard
        style.lineWidth = 3
        #expect(style.withColor(NSColor(srgbRed: 0, green: 1, blue: 0, alpha: 1)).lineWidth == 3)
    }

    @Test func corruptSavedDataFallsBackToTheStandardStyle() throws {
        try withDefaults { defaults in
            defaults.set(Data("invalid".utf8), forKey: "crosshairStyle")
            #expect(StyleStore(defaults: defaults).style == .standard)
        }
    }

    @Test func colorChangeKeepsTheAlpha() {
        let style = CrosshairStyle(red: 1, green: 0, blue: 0, alpha: 0.3)
            .withColor(NSColor(srgbRed: 0, green: 1, blue: 0, alpha: 1))
        #expect(style == CrosshairStyle(red: 0, green: 1, blue: 0, alpha: 0.3))
    }

    @Test(arguments: [(0.8, 0.2, 0.25), (0.2, 0.5, 1), (0, 0, 1), (0.5, 0, 0)] as [(Double, Double, Double)])
    func opacityReducesTheAlphaToTheLimit(alpha: Double, limit: Double, expected: Double) {
        let style = CrosshairStyle(red: 1, green: 0, blue: 0, alpha: alpha)
        #expect(style.opacity(limitedTo: limit) == expected)
    }
}

import Foundation
import Testing
@testable import CrosshairCursor

/// Serialized, because all tests share one defaults domain.
@Suite(.serialized)
struct TypingEffectTests {
    /// Replaces macOS, so the tests never show the permission dialog.
    private final class FakePermission: AccessibilityPermission {
        var isGranted = false
        var requests = 0
        func request() { requests += 1 }
    }

    /// Replaces the key monitor, so the tests never read keys or cause a macOS permission dialog.
    private final class FakeMonitor: TypingMonitoring {
        var isRunning = false
        func start(onCharacter: @escaping () -> Void) { isRunning = true }
        func stop() { isRunning = false }
    }

    /// Replaces the focus checks, so the tests never read other apps.
    private final class FakeTextInput: TextInputMonitoring {
        var isRunning = false
        var isTextInputFocused = false
        func start() { isRunning = true }
        func stop() { isRunning = false }
    }

    /// Replaces the Electron switch, so the tests never change other apps.
    private final class FakeElectron: ElectronAccessibilityEnabling {
        var isRunning = false
        func start() { isRunning = true }
        func stop() { isRunning = false }
    }

    /// Replaces the caret tracking, so the tests never read other apps.
    private final class FakeCaret: CaretMonitoring {
        var isRunning = false
        func start(onChange: @escaping (CGRect?) -> Void) { isRunning = true }
        func stop() { isRunning = false }
    }

    private let permission = FakePermission()
    private let monitor = FakeMonitor()
    private let textInput = FakeTextInput()
    private let caret = FakeCaret()
    private let electron = FakeElectron()

    private func withDefaults(_ body: (UserDefaults) throws -> Void) throws {
        let suite = "CrosshairCursorTests.typing"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }
        try body(defaults)
    }

    private func makeEffect(_ defaults: UserDefaults) -> TypingEffect {
        TypingEffect(
            defaults: defaults, permission: permission, monitor: monitor, textInput: textInput,
            electron: electron, caret: caret,
            moveCaretLine: { _ in }, show: { _, _ in }
        )
    }

    @Test func isOffAtFirstLaunchAndRequestsNothing() throws {
        try withDefaults { defaults in
            let effect = makeEffect(defaults)
            effect.refresh()
            #expect(!effect.isEnabled)
            #expect(!effect.requiresPermission)
            #expect(permission.requests == 0)
        }
    }

    @Test func turningOnRequestsThePermissionOnceAndSurvivesARelaunch() throws {
        try withDefaults { defaults in
            let effect = makeEffect(defaults)
            effect.isEnabled = true
            #expect(permission.requests == 1)
            #expect(effect.requiresPermission)

            let relaunched = makeEffect(defaults)
            relaunched.refresh()
            #expect(relaunched.isEnabled)
            #expect(permission.requests == 1)

            effect.isEnabled = false
            relaunched.isEnabled = false
        }
    }

    @Test func sizeSurvivesARelaunchAndIsLimited() throws {
        try withDefaults { defaults in
            makeEffect(defaults).size = 250
            #expect(makeEffect(defaults).size == 250)
            makeEffect(defaults).size = 10
            #expect(makeEffect(defaults).size == 10)
            defaults.set(0.0, forKey: "typingEffectSize")
            #expect(makeEffect(defaults).size == TypingEffect.sizes.lowerBound)
        }
    }

    @Test func offsetsMoveTheCrosshairAndSurviveARelaunch() throws {
        try withDefaults { defaults in
            let character = CGPoint(x: 100, y: 200)
            let effect = makeEffect(defaults)
            #expect(effect.position(for: character) == character)

            effect.horizontalOffset = 30
            effect.verticalOffset = -20
            #expect(effect.position(for: character) == CGPoint(x: 130, y: 180))
            #expect(makeEffect(defaults).position(for: character) == CGPoint(x: 130, y: 180))

            defaults.set(5000.0, forKey: "typingEffectHorizontalOffset")
            #expect(makeEffect(defaults).horizontalOffset == TypingEffect.offsets.upperBound)
        }
    }

    @Test func lineAlphaIsLimitedOnlyWhileTyping() throws {
        try withDefaults { defaults in
            var time = 100.0
            let effect = TypingEffect(
                defaults: defaults, permission: permission, monitor: monitor, textInput: textInput,
                electron: electron, caret: caret,
                now: { time }, moveCaretLine: { _ in }, show: { _, _ in }
            )
            effect.lineAlpha = 0.3
            #expect(effect.currentLineAlphaLimit == 1)

            effect.recordCharacter()
            #expect(effect.currentLineAlphaLimit == 0.3)
            time += 0.9
            effect.recordCharacter()
            time += 0.9
            #expect(effect.currentLineAlphaLimit == 0.3)
            time += 0.1
            #expect(effect.currentLineAlphaLimit == 1)
        }
    }

    @Test func lineAlphaIsLimitedWhileATextInputIsFocused() throws {
        try withDefaults { defaults in
            let effect = makeEffect(defaults)
            effect.lineAlpha = 0.3
            textInput.isTextInputFocused = true
            #expect(effect.currentLineAlphaLimit == 0.3)
            textInput.isTextInputFocused = false
            #expect(effect.currentLineAlphaLimit == 1)
        }
    }

    @Test func lineAlphaSurvivesARelaunchAndIsLimited() throws {
        try withDefaults { defaults in
            makeEffect(defaults).lineAlpha = 0
            #expect(makeEffect(defaults).lineAlpha == 0)
            defaults.set(5.0, forKey: "typingEffectLineAlpha")
            #expect(makeEffect(defaults).lineAlpha == 1)
        }
    }

    @Test func monitorsKeysOnlyWhileEnabledAndPermitted() throws {
        try withDefaults { defaults in
            let effect = makeEffect(defaults)
            effect.isEnabled = true
            #expect(!monitor.isRunning)
            #expect(!textInput.isRunning)
            #expect(!electron.isRunning)

            permission.isGranted = true
            effect.refresh()
            #expect(!effect.requiresPermission)
            #expect(monitor.isRunning)
            #expect(textInput.isRunning)
            #expect(electron.isRunning)

            effect.isEnabled = false
            #expect(!monitor.isRunning)
            #expect(!textInput.isRunning)
            #expect(!electron.isRunning)
        }
    }

    @Test func crosshairLineWidthSurvivesARelaunchAndIsLimited() throws {
        try withDefaults { defaults in
            #expect(makeEffect(defaults).crosshairLineWidth == 2)
            makeEffect(defaults).crosshairLineWidth = 6.5
            #expect(makeEffect(defaults).crosshairLineWidth == 6.5)
            defaults.set(0.0, forKey: "typingEffectCrosshairLineWidth")
            #expect(makeEffect(defaults).crosshairLineWidth == 1)
            defaults.set(500.0, forKey: "typingEffectCrosshairLineWidth")
            #expect(makeEffect(defaults).crosshairLineWidth == 20)
        }
    }

    @Test func caretLinePositionAndWidthSurviveARelaunchAndAreLimited() throws {
        try withDefaults { defaults in
            #expect(makeEffect(defaults).caretLinePosition == 0)
            #expect(makeEffect(defaults).caretLineWidth == 3)

            let effect = makeEffect(defaults)
            effect.caretLinePosition = -1.5
            effect.caretLineWidth = 4.5
            #expect(makeEffect(defaults).caretLinePosition == -1.5)
            #expect(makeEffect(defaults).caretLineWidth == 4.5)

            defaults.set(500.0, forKey: "typingEffectCaretLinePosition")
            defaults.set(0.0, forKey: "typingEffectCaretLineWidth")
            #expect(makeEffect(defaults).caretLinePosition == 10)
            #expect(makeEffect(defaults).caretLineWidth == 1)
        }
    }

    @Test func caretLineHeightSurvivesARelaunchAndIsLimited() throws {
        try withDefaults { defaults in
            #expect(makeEffect(defaults).caretLineHeight == 1)
            makeEffect(defaults).caretLineHeight = 0.7
            #expect(makeEffect(defaults).caretLineHeight == 0.7)
            defaults.set(0.0, forKey: "typingEffectCaretLineHeight")
            #expect(makeEffect(defaults).caretLineHeight == 0.1)
            defaults.set(9.0, forKey: "typingEffectCaretLineHeight")
            #expect(makeEffect(defaults).caretLineHeight == 2)
        }
    }

    @Test func tracksTheCaretOnlyWhileTheCaretLineIsOnAndPermitted() throws {
        try withDefaults { defaults in
            let effect = makeEffect(defaults)
            #expect(effect.showsCaretLine)
            effect.isEnabled = true
            #expect(!caret.isRunning)

            permission.isGranted = true
            effect.refresh()
            #expect(caret.isRunning)

            effect.showsCaretLine = false
            #expect(!caret.isRunning)
            #expect(monitor.isRunning)
            #expect(!makeEffect(defaults).showsCaretLine)

            effect.showsCaretLine = true
            #expect(caret.isRunning)
            effect.isEnabled = false
            #expect(!caret.isRunning)
        }
    }

    @Test(arguments: [(CGFloat(300), CGFloat(488.5)), (-400, 1188.5)])
    func convertsTopLeftFramesToAppKitPoints(top: CGFloat, expectedY: CGFloat) {
        let frame = CGRect(x: 270, y: top, width: 11, height: 23)
        #expect(TypingEffect.center(of: frame, primaryScreenHeight: 800) == CGPoint(x: 275.5, y: expectedY))
    }
}

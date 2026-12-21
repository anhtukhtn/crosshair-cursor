import AppKit
import Observation

/// Connects the typing monitor, the text input monitor, the caret tracking, and the overlay. Saves the settings.
@Observable
final class TypingEffect {
    private static let enabledKey = "typingEffectEnabled"
    private static let sizeKey = "typingEffectSize"
    private static let horizontalOffsetKey = "typingEffectHorizontalOffset"
    private static let verticalOffsetKey = "typingEffectVerticalOffset"
    private static let lineAlphaKey = "typingEffectLineAlpha"
    private static let crosshairLineWidthKey = "typingEffectCrosshairLineWidth"
    private static let caretLineKey = "typingEffectCaretLine"
    private static let caretLinePositionKey = "typingEffectCaretLinePosition"
    private static let caretLineWidthKey = "typingEffectCaretLineWidth"
    private static let caretLineHeightKey = "typingEffectCaretLineHeight"

    /// Permitted crosshair sizes in points.
    static let sizes = 10.0...400.0
    private static let standardSize = 120.0

    /// Permitted distances in points between the crosshair and the typed character.
    static let offsets = -100.0...100.0

    /// Permitted line widths of the crosshair in points.
    static let crosshairLineWidths = 1.0...20.0
    private static let standardCrosshairLineWidth = 2.0

    /// Permitted alpha values of the cursor lines during text input.
    static let lineAlphas = 0.0...1.0
    private static let standardLineAlpha = 0.2

    /// Permitted distances in points between the left edges of the insertion point and the caret line.
    static let caretLinePositions = -10.0...10.0

    /// Permitted widths of the caret line in points.
    static let caretLineWidths = 1.0...20.0
    private static let standardCaretLineWidth = 3.0

    /// Permitted heights of the caret line as multiples of the insertion point height.
    static let caretLineHeights = 0.1...2.0
    private static let standardCaretLineHeight = 1.0

    /// Seconds after the last character during which the user still counts as typing.
    private static let typingPause: TimeInterval = 1

    /// Time that the other app gets to insert the character before the caret lookup.
    private static let insertionDelay = Duration.milliseconds(40)

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let permission: AccessibilityPermission
    @ObservationIgnored private let now: () -> TimeInterval
    @ObservationIgnored private let show: (PulseShape, CGPoint) -> Void
    @ObservationIgnored private let locator = CaretLocator()
    @ObservationIgnored private let monitor: TypingMonitoring
    @ObservationIgnored private let textInput: TextInputMonitoring
    @ObservationIgnored private let electron: ElectronAccessibilityEnabling
    @ObservationIgnored private let caret: CaretMonitoring
    @ObservationIgnored private let moveCaretLine: (CGRect?) -> Void
    @ObservationIgnored private var permissionCheck: Timer?
    @ObservationIgnored private var isLocating = false
    @ObservationIgnored private var lastCharacterTime = -TimeInterval.infinity

    private(set) var isPermitted: Bool

    var isEnabled: Bool {
        didSet {
            defaults.set(isEnabled, forKey: Self.enabledKey)
            if isEnabled, !permission.isGranted { permission.request() }
            refresh()
        }
    }

    /// Length of the crosshair lines in points at the start of the effect.
    var size: Double {
        didSet { defaults.set(size, forKey: Self.sizeKey) }
    }

    /// Line width of the crosshair in points.
    var crosshairLineWidth: Double {
        didSet { defaults.set(crosshairLineWidth, forKey: Self.crosshairLineWidthKey) }
    }

    /// Distance from the character center in points. A positive value moves the crosshair to the right.
    var horizontalOffset: Double {
        didSet { defaults.set(horizontalOffset, forKey: Self.horizontalOffsetKey) }
    }

    /// Distance from the character center in points. A positive value moves the crosshair up.
    var verticalOffset: Double {
        didSet { defaults.set(verticalOffset, forKey: Self.verticalOffsetKey) }
    }

    /// Highest alpha of the cursor lines during text input.
    var lineAlpha: Double {
        didSet { defaults.set(lineAlpha, forKey: Self.lineAlphaKey) }
    }

    /// Covers the insertion point of other apps with a line in the configured color.
    var showsCaretLine: Bool {
        didSet {
            defaults.set(showsCaretLine, forKey: Self.caretLineKey)
            refresh()
        }
    }

    /// Distance from the insertion point in points. A positive value moves the caret line to the right.
    var caretLinePosition: Double {
        didSet { defaults.set(caretLinePosition, forKey: Self.caretLinePositionKey) }
    }

    /// Width of the caret line in points.
    var caretLineWidth: Double {
        didSet { defaults.set(caretLineWidth, forKey: Self.caretLineWidthKey) }
    }

    /// Height of the caret line as a multiple of the insertion point height, so it fits every text size.
    var caretLineHeight: Double {
        didSet { defaults.set(caretLineHeight, forKey: Self.caretLineHeightKey) }
    }

    /// Highest alpha that the cursor lines can have now. The value is 1 when no text input is active.
    var currentLineAlphaLimit: Double {
        textInput.isTextInputFocused || isTyping ? lineAlpha : 1
    }

    /// Covers apps that do not report their focused text input to macOS.
    private var isTyping: Bool {
        now() - lastCharacterTime < Self.typingPause
    }

    var requiresPermission: Bool { isEnabled && !isPermitted }

    /// - Parameters:
    ///   - now: Returns the current time in seconds. Only differences between two times are used.
    ///   - moveCaretLine: Receives the caret frame with a top-left origin, or `nil` when no caret is visible.
    ///   - show: Receives the character center in AppKit screen coordinates.
    init(
        defaults: UserDefaults = .standard,
        permission: AccessibilityPermission = SystemAccessibilityPermission(),
        monitor: TypingMonitoring = TypingMonitor(),
        textInput: TextInputMonitoring = TextInputMonitor(),
        electron: ElectronAccessibilityEnabling = ElectronAccessibility(),
        caret: CaretMonitoring = CaretMonitor(),
        now: @escaping () -> TimeInterval = { ProcessInfo.processInfo.systemUptime },
        moveCaretLine: @escaping (CGRect?) -> Void,
        show: @escaping (PulseShape, CGPoint) -> Void
    ) {
        self.defaults = defaults
        self.permission = permission
        self.monitor = monitor
        self.textInput = textInput
        self.electron = electron
        self.caret = caret
        self.moveCaretLine = moveCaretLine
        self.now = now
        self.show = show
        isEnabled = defaults.bool(forKey: Self.enabledKey)
        size = (defaults.object(forKey: Self.sizeKey) as? Double ?? Self.standardSize).clamped(to: Self.sizes)
        crosshairLineWidth = (
            defaults.object(forKey: Self.crosshairLineWidthKey) as? Double ?? Self.standardCrosshairLineWidth
        ).clamped(to: Self.crosshairLineWidths)
        // A missing value reads as 0, which is the character center.
        horizontalOffset = defaults.double(forKey: Self.horizontalOffsetKey).clamped(to: Self.offsets)
        verticalOffset = defaults.double(forKey: Self.verticalOffsetKey).clamped(to: Self.offsets)
        lineAlpha = (defaults.object(forKey: Self.lineAlphaKey) as? Double ?? Self.standardLineAlpha)
            .clamped(to: Self.lineAlphas)
        showsCaretLine = defaults.object(forKey: Self.caretLineKey) as? Bool ?? true
        // A missing value reads as 0, which is the left edge of the insertion point.
        caretLinePosition = defaults.double(forKey: Self.caretLinePositionKey).clamped(to: Self.caretLinePositions)
        caretLineWidth = (defaults.object(forKey: Self.caretLineWidthKey) as? Double ?? Self.standardCaretLineWidth)
            .clamped(to: Self.caretLineWidths)
        caretLineHeight = (defaults.object(forKey: Self.caretLineHeightKey) as? Double ?? Self.standardCaretLineHeight)
            .clamped(to: Self.caretLineHeights)
        isPermitted = permission.isGranted
    }

    /// Applies the setting and the current permission.
    func refresh() {
        isPermitted = permission.isGranted
        // macOS delivers keys only to a monitor that starts after the permission is granted.
        if isEnabled, isPermitted {
            monitor.start { [weak self] in
                self?.recordCharacter()
                self?.locateCharacter()
            }
            textInput.start()
            electron.start()
        } else {
            monitor.stop()
            textInput.stop()
            electron.stop()
        }
        if isEnabled, isPermitted, showsCaretLine {
            caret.start(onChange: moveCaretLine)
        } else {
            caret.stop()
        }
        updatePermissionCheck()
    }

    /// Checks the permission every second while it is missing, because macOS sends no notification for it.
    private func updatePermissionCheck() {
        guard requiresPermission else {
            permissionCheck?.invalidate()
            permissionCheck = nil
            return
        }
        guard permissionCheck == nil else { return }
        permissionCheck = .scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
    }

    /// Starts the typing state again for one more pause.
    func recordCharacter() {
        lastCharacterTime = now()
    }

    /// Runs one lookup at a time. A slow app then causes skipped effects instead of a queue of late effects.
    private func locateCharacter() {
        Task {
            try? await Task.sleep(for: Self.insertionDelay)
            guard !isLocating else { return }
            isLocating = true
            defer { isLocating = false }
            let frontmostApp = NSWorkspace.shared.frontmostApplication?.processIdentifier
            guard let frame = await locator.lastCharacterFrame(frontmostApp: frontmostApp),
                  let primaryScreen = NSScreen.screens.first
            else { return }
            let character = Self.center(of: frame, primaryScreenHeight: primaryScreen.frame.height)
            show(.crosshair(size: size, thickness: crosshairLineWidth), position(for: character))
        }
    }

    /// Moves the character center by the offsets.
    func position(for character: CGPoint) -> CGPoint {
        CGPoint(x: character.x + horizontalOffset, y: character.y + verticalOffset)
    }

    /// Converts a frame with a top-left origin to a center point with a bottom-left origin.
    static func center(of frame: CGRect, primaryScreenHeight: CGFloat) -> CGPoint {
        CGPoint(x: frame.midX, y: primaryScreenHeight - frame.midY)
    }
}

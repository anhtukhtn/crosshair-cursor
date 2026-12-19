import AppKit
import Observation

/// Connects the event monitor, the history, and the panel. Saves the on/off setting.
@Observable
final class EventDisplay {
    private static let enabledKey = "eventDisplayEnabled"
    private static let textSizeKey = "eventDisplayTextSize"
    private static let textWeightKey = "eventDisplayTextWeight"
    private static let textColorKey = "eventDisplayTextColor"
    private static let borderColorKey = "eventDisplayBorderColor"
    private static let borderWidthKey = "eventDisplayBorderWidth"

    /// Permitted text sizes in points.
    static let textSizes = 10.0...40.0
    private static let standardTextSize = 16.0

    /// Permitted border widths in points. The value 0 hides the border.
    static let borderWidths = 0.0...6.0

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let permission: AccessibilityPermission
    @ObservationIgnored private let monitor: EventMonitoring
    @ObservationIgnored private let show: () -> Void
    @ObservationIgnored private var permissionCheck: Timer?
    let history: EventHistory

    var isEnabled: Bool {
        didSet {
            defaults.set(isEnabled, forKey: Self.enabledKey)
            if isEnabled, !permission.isGranted { permission.request() }
            refresh()
        }
    }

    /// Font size of the entries in points.
    var textSize: Double {
        didSet { defaults.set(textSize, forKey: Self.textSizeKey) }
    }

    var textWeight: EventTextWeight {
        didSet { defaults.set(textWeight.rawValue, forKey: Self.textWeightKey) }
    }

    var textColor: RGBAColor {
        didSet { save(textColor, forKey: Self.textColorKey) }
    }

    var borderColor: RGBAColor {
        didSet { save(borderColor, forKey: Self.borderColorKey) }
    }

    /// Border width of the entries in points.
    var borderWidth: Double {
        didSet { defaults.set(borderWidth, forKey: Self.borderWidthKey) }
    }

    private(set) var isPermitted: Bool

    /// Clicks and gestures appear without the permission. Keys need it.
    var requiresPermission: Bool { isEnabled && !isPermitted }

    /// - Parameter show: Brings the panel to the screen with the pointer. Each new event calls it.
    init(
        defaults: UserDefaults = .standard,
        permission: AccessibilityPermission = SystemAccessibilityPermission(),
        monitor: EventMonitoring = EventMonitor(),
        history: EventHistory = EventHistory(),
        show: @escaping () -> Void
    ) {
        self.defaults = defaults
        self.permission = permission
        self.monitor = monitor
        self.history = history
        self.show = show
        // The display is on until the user turns it off.
        isEnabled = defaults.object(forKey: Self.enabledKey) as? Bool ?? true
        textSize = (defaults.object(forKey: Self.textSizeKey) as? Double ?? Self.standardTextSize)
            .clamped(to: Self.textSizes)
        // An unknown stored value reads as the standard weight.
        textWeight = defaults.string(forKey: Self.textWeightKey).flatMap(EventTextWeight.init) ?? .standard
        textColor = Self.color(in: defaults, forKey: Self.textColorKey) ?? .white
        borderColor = Self.color(in: defaults, forKey: Self.borderColorKey) ?? .white
        // A missing value reads as 0, which hides the border.
        borderWidth = defaults.double(forKey: Self.borderWidthKey).clamped(to: Self.borderWidths)
        isPermitted = permission.isGranted
    }

    /// Returns `nil` for a missing or unreadable value.
    private static func color(in defaults: UserDefaults, forKey key: String) -> RGBAColor? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(RGBAColor.self, from: $0) }
    }

    private func save(_ color: RGBAColor, forKey key: String) {
        defaults.set(try? JSONEncoder().encode(color), forKey: key)
    }

    /// Applies the setting and the current permission.
    func refresh() {
        isPermitted = permission.isGranted
        if isEnabled {
            // macOS delivers keys only to a monitor that starts after the permission is granted.
            monitor.start(showsKeys: isPermitted) { [weak self] in self?.record($0) }
        } else {
            monitor.stop()
            history.removeAll()
        }
        updatePermissionCheck()
    }

    func record(_ label: InputLabel) {
        history.add(label)
        show()
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(EventHistory.visibleDuration))
            self?.history.removeExpired()
        }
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
}

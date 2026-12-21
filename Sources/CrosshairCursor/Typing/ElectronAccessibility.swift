import AppKit

/// Switch that `TypingEffect` starts and stops. Tests replace the system switch through this protocol.
protocol ElectronAccessibilityEnabling {
    func start()
    func stop()
}

/// Turns on the accessibility data of each Electron app that comes to the front.
/// - Electron apps, such as VS Code, report no focused element until an assistive app sets `AXManualAccessibility`.
/// - Source: https://www.electronjs.org/docs/latest/tutorial/accessibility
/// - The data stays on until the Electron app quits.
final class ElectronAccessibility: ElectronAccessibilityEnabling {
    private nonisolated static let attribute = "AXManualAccessibility"
    /// Path inside the app bundle that only Electron apps contain.
    private nonisolated static let frameworkPath = "Contents/Frameworks/Electron Framework.framework"

    private var observer: NSObjectProtocol?

    func start() {
        guard observer == nil else { return }
        observer = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { notification in
            let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            MainActor.assumeIsolated { app.map(Self.enable) }
        }
        NSWorkspace.shared.frontmostApplication.map(Self.enable)
    }

    func stop() {
        observer.map(NSWorkspace.shared.notificationCenter.removeObserver)
        observer = nil
    }

    nonisolated static func isElectron(
        bundleURL: URL?,
        fileExists: (String) -> Bool = { FileManager.default.fileExists(atPath: $0) }
    ) -> Bool {
        bundleURL.map { fileExists($0.appending(path: frameworkPath).path) } ?? false
    }

    private static func enable(_ app: NSRunningApplication) {
        guard isElectron(bundleURL: app.bundleURL) else { return }
        let pid = app.processIdentifier
        // The request waits for the other app, so it runs away from the main thread.
        Task.detached { setAttribute(pid: pid) }
    }

    private nonisolated static func setAttribute(pid: pid_t) {
        AXUIElementSetAttributeValue(AXUIElementCreateApplication(pid), attribute as CFString, kCFBooleanTrue)
    }
}

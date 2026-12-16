import AppKit
import ApplicationServices

/// Permission operations that `TypingEffect` needs. Tests replace the system permission through this protocol.
protocol AccessibilityPermission {
    var isGranted: Bool { get }
    func request()
}

/// The Accessibility permission of this app in macOS.
struct SystemAccessibilityPermission: AccessibilityPermission {
    var isGranted: Bool { AXIsProcessTrusted() }

    /// Shows the macOS permission dialog.
    func request() {
        // The value of kAXTrustedCheckOptionPrompt. Swift 6 rejects the C global itself as unsafe shared state.
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
    }

    static func openSystemSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
        else { return }
        NSWorkspace.shared.open(url)
    }
}

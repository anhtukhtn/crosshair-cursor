import AppKit

/// Finds the app that receives the keyboard input.
enum FrontmostApp {
    /// Process of the frontmost app. The value is `nil` while this app is in front.
    static var other: pid_t? {
        NSWorkspace.shared.frontmostApplication
            .map(\.processIdentifier)
            .flatMap { $0 == ProcessInfo.processInfo.processIdentifier ? nil : $0 }
    }
}

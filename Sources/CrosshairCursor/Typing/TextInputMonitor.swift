import AppKit

/// Focus state that `TypingEffect` needs. Tests replace the system monitor through this protocol.
protocol TextInputMonitoring {
    /// The value is false while the monitor is stopped.
    var isTextInputFocused: Bool { get }
    func start()
    func stop()
}

/// Checks at a fixed interval whether a text input of another app has the focus.
/// macOS has no notification that covers the focus of all apps.
final class TextInputMonitor: TextInputMonitoring {
    private static let interval = Duration.milliseconds(250)

    private let detector = TextInputDetector()
    private var checks: Task<Void, Never>?
    private(set) var isTextInputFocused = false

    func start() {
        guard checks == nil else { return }
        checks = Task { [weak self] in
            while !Task.isCancelled {
                await self?.check()
                try? await Task.sleep(for: Self.interval)
            }
        }
    }

    func stop() {
        checks?.cancel()
        checks = nil
        isTextInputFocused = false
    }

    private func check() async {
        let isFocused = if let app = Self.otherFrontmostApp {
            await detector.isTextInputFocused(frontmostApp: app)
        } else {
            false
        }
        // The monitor can stop while the other app prepares its reply.
        guard !Task.isCancelled else { return }
        isTextInputFocused = isFocused
    }

    /// Excludes this app, so the lines show **Line Alpha** while the user adjusts it in the settings.
    private static var otherFrontmostApp: pid_t? {
        NSWorkspace.shared.frontmostApplication
            .map(\.processIdentifier)
            .flatMap { $0 == ProcessInfo.processInfo.processIdentifier ? nil : $0 }
    }
}

import ApplicationServices

/// Finds the focused element of other apps and reads its attributes through the Accessibility API.
/// The calls wait for replies from other apps, so the main thread must not use them.
nonisolated enum FocusedElement {
    /// Longest wait for one reply from another app, in seconds.
    private static let timeout: Float = 0.2

    /// Applies the timeout to every request of this process.
    static func limitWaitingTime() {
        AXUIElementSetMessagingTimeout(AXUIElementCreateSystemWide(), timeout)
    }

    /// Focused elements from two sources, because neither covers all cases:
    /// - System: finds panels that are not the frontmost app, such as Spotlight. It fails for many normal apps.
    /// - Frontmost app: finds the focused element of a normal app.
    static func candidates(frontmostApp: pid_t?) -> some Sequence<AXUIElement> {
        let sources = [AXUIElementCreateSystemWide()] + [frontmostApp].compactMap { $0 }.map(AXUIElementCreateApplication)
        return sources.lazy.compactMap { element($0, kAXFocusedUIElementAttribute) }
    }

    static func attribute(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
        var result: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, name as CFString, &result) == .success else { return nil }
        return result
    }

    /// Only web pages, including Electron apps, offer attributes of the document object model (DOM).
    static func isWeb(_ element: AXUIElement) -> Bool {
        var names: CFArray?
        guard AXUIElementCopyAttributeNames(element, &names) == .success else { return false }
        return (names as? [String])?.contains("AXDOMIdentifier") ?? false
    }

    static func element(_ element: AXUIElement, _ name: String) -> AXUIElement? {
        guard let result = attribute(element, name), CFGetTypeID(result) == AXUIElementGetTypeID() else { return nil }
        return (result as! AXUIElement)
    }
}

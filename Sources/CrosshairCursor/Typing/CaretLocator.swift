import ApplicationServices

/// Finds the last typed character through the Accessibility API.
/// The actor keeps slow replies from other apps away from the main thread.
actor CaretLocator {
    /// Longest wait for one reply from another app, in seconds.
    private static let timeout: Float = 0.2

    init() {
        // A timeout on the system-wide element applies to every request of this process.
        AXUIElementSetMessagingTimeout(AXUIElementCreateSystemWide(), Self.timeout)
    }

    /// Frame of the character before the caret in the focused text field.
    /// The origin is the top-left corner of the primary screen.
    ///
    /// Two sources exist, because neither covers all cases:
    /// - System: finds panels that are not the frontmost app, such as Spotlight. It fails for many normal apps.
    /// - Frontmost app: finds the text field of a normal app.
    func lastCharacterFrame(frontmostApp: pid_t?) -> CGRect? {
        let sources = [AXUIElementCreateSystemWide()] + [frontmostApp].compactMap { $0 }.map(AXUIElementCreateApplication)
        return sources.lazy
            .compactMap { Self.element($0, kAXFocusedUIElementAttribute) }
            .compactMap(Self.lastCharacterFrame)
            .first
    }

    /// Returns `nil` when the element has no text, no character before the caret, or no usable frame.
    static func lastCharacterFrame(in element: AXUIElement) -> CGRect? {
        var selection = CFRange()
        guard let value = value(element, kAXSelectedTextRangeAttribute),
              AXValueGetValue(value, .cfRange, &selection),
              selection.location > 0
        else { return nil }

        var character = CFRange(location: selection.location - 1, length: 1)
        return AXValueCreate(.cfRange, &character)
            .flatMap { frame(element, kAXBoundsForRangeParameterizedAttribute, $0) }
            ?? caretFrame(in: element)
    }

    /// Frame of the caret. Rich text editors in web pages report only this frame.
    private static func caretFrame(in element: AXUIElement) -> CGRect? {
        attribute(element, "AXSelectedTextMarkerRange")
            .flatMap { frame(element, "AXBoundsForTextMarkerRange", $0) }
            .map { CGRect(x: $0.minX, y: $0.minY, width: 0, height: $0.height) }
    }

    /// Some apps reply with an empty frame instead of an error. This function returns `nil` for both.
    private static func frame(_ element: AXUIElement, _ name: String, _ parameter: CFTypeRef) -> CGRect? {
        var result: CFTypeRef?
        var frame = CGRect.zero
        guard AXUIElementCopyParameterizedAttributeValue(element, name as CFString, parameter, &result) == .success,
              let result, CFGetTypeID(result) == AXValueGetTypeID(),
              AXValueGetValue(result as! AXValue, .cgRect, &frame),
              frame.height > 0
        else { return nil }
        return frame
    }

    private static func attribute(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
        var result: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, name as CFString, &result) == .success else { return nil }
        return result
    }

    private static func element(_ element: AXUIElement, _ name: String) -> AXUIElement? {
        guard let result = attribute(element, name), CFGetTypeID(result) == AXUIElementGetTypeID() else { return nil }
        return (result as! AXUIElement)
    }

    private static func value(_ element: AXUIElement, _ name: String) -> AXValue? {
        guard let result = attribute(element, name), CFGetTypeID(result) == AXValueGetTypeID() else { return nil }
        return (result as! AXValue)
    }
}

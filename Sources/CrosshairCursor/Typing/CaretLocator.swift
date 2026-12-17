import ApplicationServices

/// Finds the last typed character through the Accessibility API.
/// The actor keeps slow replies from other apps away from the main thread.
actor CaretLocator {
    init() {
        FocusedElement.limitWaitingTime()
    }

    /// Frame of the character before the caret in the focused text field.
    /// The origin is the top-left corner of the primary screen.
    func lastCharacterFrame(frontmostApp: pid_t?) -> CGRect? {
        FocusedElement.candidates(frontmostApp: frontmostApp).lazy
            .compactMap(Self.lastCharacterFrame)
            .first { _ in true }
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
        FocusedElement.attribute(element, "AXSelectedTextMarkerRange")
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

    private static func value(_ element: AXUIElement, _ name: String) -> AXValue? {
        guard let result = FocusedElement.attribute(element, name), CFGetTypeID(result) == AXValueGetTypeID() else { return nil }
        return (result as! AXValue)
    }
}

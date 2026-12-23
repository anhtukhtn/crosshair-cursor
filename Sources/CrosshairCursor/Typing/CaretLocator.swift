import ApplicationServices

/// Finds the last typed character and the caret through the Accessibility API.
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

    /// Drawn area of the caret in the focused text field.
    /// Returns `nil` when text is selected, or when the caret is scrolled out of view.
    /// The origin is the top-left corner of the primary screen.
    func visibleCaretFrame(frontmostApp: pid_t) -> CGRect? {
        FocusedElement.candidates(frontmostApp: frontmostApp).lazy
            .compactMap(Self.visibleCaretFrame)
            .first { _ in true }
    }

    private static func visibleCaretFrame(in element: AXUIElement) -> CGRect? {
        // Web pages report a caret at the last click position, also on text lines and buttons.
        guard TextInputElement.isTextInput(element),
              let selection = selection(element), selection.length == 0,
              let caret = insertionPointFrame(in: element, at: selection.location),
              visibleAreas(of: element).allSatisfy({ CaretFrame.isVisible(caret, in: $0) })
        else { return nil }
        return CaretFrame.drawnArea(of: caret, isWeb: FocusedElement.isWeb(element))
    }

    /// Apps support different requests, so this function uses the first usable reply.
    private static func insertionPointFrame(in element: AXUIElement, at location: CFIndex) -> CGRect? {
        // Some apps reply with an empty frame when no character follows the caret.
        if let next = boundsForRange(element, CFRange(location: location, length: 1)), next.width > 0 {
            return CaretFrame.before(next)
        }
        let emptyRange = boundsForRange(element, CFRange(location: location, length: 0))
        if location > 0, let previous = boundsForRange(element, CFRange(location: location - 1, length: 1)) {
            return CaretFrame.after(previous, emptyRange: emptyRange)
        }
        if location == 0, let emptyRange, let input = elementFrame(element) {
            return CaretFrame.inEmptyInput(input, emptyRange: emptyRange)
        }
        return caretFrame(in: element)
    }

    /// Frames that limit the visible part of the text: the element, its scroll area, and its window.
    private static func visibleAreas(of element: AXUIElement) -> [CGRect] {
        let scrollArea = FocusedElement.element(element, kAXParentAttribute)
            .flatMap { FocusedElement.attribute($0, kAXRoleAttribute) as? String == kAXScrollAreaRole ? $0 : nil }
        return [element, scrollArea, FocusedElement.element(element, kAXWindowAttribute)]
            .compactMap { $0 }
            .compactMap(elementFrame)
    }

    private static func elementFrame(_ element: AXUIElement) -> CGRect? {
        var frame = CGRect.zero
        guard let value = value(element, "AXFrame"), AXValueGetValue(value, .cgRect, &frame) else { return nil }
        return frame
    }

    /// Returns `nil` when the element has no text, no character before the caret, or no usable frame.
    static func lastCharacterFrame(in element: AXUIElement) -> CGRect? {
        guard let selection = selection(element), selection.location > 0 else { return nil }
        return boundsForRange(element, CFRange(location: selection.location - 1, length: 1))
            ?? caretFrame(in: element)
    }

    private static func selection(_ element: AXUIElement) -> CFRange? {
        var selection = CFRange()
        guard let value = value(element, kAXSelectedTextRangeAttribute),
              AXValueGetValue(value, .cfRange, &selection)
        else { return nil }
        return selection
    }

    private static func boundsForRange(_ element: AXUIElement, _ range: CFRange) -> CGRect? {
        var range = range
        return AXValueCreate(.cfRange, &range)
            .flatMap { frame(element, kAXBoundsForRangeParameterizedAttribute, $0) }
    }

    /// Frame of the caret. Rich text editors in web pages report only this frame.
    private static func caretFrame(in element: AXUIElement) -> CGRect? {
        FocusedElement.attribute(element, "AXSelectedTextMarkerRange")
            .flatMap { frame(element, "AXBoundsForTextMarkerRange", $0) }
            .flatMap(CaretFrame.inSelection)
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

import ApplicationServices

/// Decides whether a focused element accepts text.
/// - Text input role: the element accepts text.
/// - `AXEditableAncestor` present: the element is inside editable web content, so it accepts text.
/// - Other elements: no text input. Web pages report a caret at the last click position in any element.
nonisolated enum TextInputElement {
    private static let roles: Set<String> = [kAXTextFieldRole, kAXTextAreaRole, kAXComboBoxRole]
    private static let editableAncestorAttribute = "AXEditableAncestor"

    static func isTextInput(role: String?, hasEditableAncestor: Bool) -> Bool {
        hasEditableAncestor || (role.map(roles.contains) ?? false)
    }

    static func isTextInput(_ element: AXUIElement) -> Bool {
        isTextInput(
            role: FocusedElement.attribute(element, kAXRoleAttribute) as? String,
            hasEditableAncestor: FocusedElement.attribute(element, editableAncestorAttribute) != nil
        )
    }
}

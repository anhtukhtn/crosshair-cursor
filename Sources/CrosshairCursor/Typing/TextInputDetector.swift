import ApplicationServices

/// Detects through the Accessibility API whether the focused element is a text input.
/// This actor is separate from `CaretLocator`, so its requests never delay the typing crosshair.
actor TextInputDetector {
    private static let textInputRoles: Set<String> = [kAXTextFieldRole, kAXTextAreaRole, kAXComboBoxRole]

    init() {
        FocusedElement.limitWaitingTime()
    }

    func isTextInputFocused(frontmostApp: pid_t) -> Bool {
        FocusedElement.candidates(frontmostApp: frontmostApp)
            .first { _ in true }
            .map { Self.isTextInput(role: FocusedElement.attribute($0, kAXRoleAttribute) as? String) } ?? false
    }

    static func isTextInput(role: String?) -> Bool {
        role.map(textInputRoles.contains) ?? false
    }
}

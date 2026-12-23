import ApplicationServices

/// Detects through the Accessibility API whether the focused element is a text input.
/// This actor is separate from `CaretLocator`, so its requests never delay the typing crosshair.
actor TextInputDetector {
    init() {
        FocusedElement.limitWaitingTime()
    }

    func isTextInputFocused(frontmostApp: pid_t) -> Bool {
        FocusedElement.candidates(frontmostApp: frontmostApp)
            .first { _ in true }
            .map(TextInputElement.isTextInput) ?? false
    }
}

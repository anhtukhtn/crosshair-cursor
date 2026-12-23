import Testing
@testable import CrosshairCursor

struct TextInputElementTests {
    @Test(arguments: ["AXTextField", "AXTextArea", "AXComboBox"])
    func textInputRolesAreDetected(role: String) {
        #expect(TextInputElement.isTextInput(role: role, hasEditableAncestor: false))
    }

    @Test(arguments: ["AXWebArea", "AXTable", "AXButton", "AXGroup", "AXCell", nil])
    func otherRolesAreNotTextInputs(role: String?) {
        #expect(!TextInputElement.isTextInput(role: role, hasEditableAncestor: false))
    }

    /// Rich text editors in web pages use other roles inside the editable content.
    @Test(arguments: ["AXGroup", "AXStaticText", nil])
    func elementsInsideEditableContentAreTextInputs(role: String?) {
        #expect(TextInputElement.isTextInput(role: role, hasEditableAncestor: true))
    }
}

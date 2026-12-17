import Testing
@testable import CrosshairCursor

struct TextInputDetectorTests {
    @Test(arguments: ["AXTextField", "AXTextArea", "AXComboBox"])
    func textInputRolesAreDetected(role: String) {
        #expect(TextInputDetector.isTextInput(role: role))
    }

    @Test(arguments: ["AXWebArea", "AXTable", "AXButton", nil])
    func otherRolesAreNotTextInputs(role: String?) {
        #expect(!TextInputDetector.isTextInput(role: role))
    }
}

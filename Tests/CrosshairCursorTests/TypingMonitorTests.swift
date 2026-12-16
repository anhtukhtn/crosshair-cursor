import AppKit
import Testing
@testable import CrosshairCursor

struct TypingMonitorTests {
    @Test(arguments: ["a", "Ắ", "đ", "7", " ", "?", "漢", "😀"])
    func acceptsTypedCharacters(character: String) {
        #expect(TypingMonitor.isTypedCharacter(character, modifiers: []))
        #expect(TypingMonitor.isTypedCharacter(character, modifiers: [.shift, .option, .capsLock]))
    }

    /// Return, Tab, Escape, Delete, Forward Delete, Up Arrow, F1, dead key, no characters.
    @Test(arguments: ["\r", "\t", "\u{1B}", "\u{7F}", "\u{F728}", "\u{F700}", "\u{F704}", "", nil])
    func rejectsKeysWithoutACharacter(character: String?) {
        #expect(!TypingMonitor.isTypedCharacter(character, modifiers: []))
    }

    @Test(arguments: [NSEvent.ModifierFlags.command, .control, [.command, .shift]])
    func rejectsShortcuts(modifiers: NSEvent.ModifierFlags) {
        #expect(!TypingMonitor.isTypedCharacter("c", modifiers: modifiers))
    }
}

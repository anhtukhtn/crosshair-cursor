import AppKit
import Carbon.HIToolbox
import Testing
@testable import CrosshairCursor

struct EventLabelTests {
    @Test func plainCharactersAreText() {
        let label = EventLabel.key(code: kVK_ANSI_A, characters: "A", charactersIgnoringModifiers: "A", modifiers: .shift)
        #expect(label == InputLabel(text: "A", kind: .text))
    }

    @Test(arguments: [
        (kVK_ANSI_C, "c", .command, "⌘C"),
        (kVK_ANSI_K, "K", [.command, .shift, .control, .option], "⌃⌥⇧⌘K"),
        (kVK_Return, "\r", [], "↩"),
        (kVK_Tab, "\t", .shift, "⇧⇥"),
        (kVK_Space, " ", .command, "⌘␣"),
        (kVK_LeftArrow, "\u{F702}", [], "←"),
        (kVK_F5, "\u{F708}", [], "F5"),
        (kVK_Escape, "\u{1B}", [], "⎋"),
    ] as [(Int, String, NSEvent.ModifierFlags, String)])
    func shortcutsAndSpecialKeysShowModifiersAndName(code: Int, characters: String, modifiers: NSEvent.ModifierFlags, expected: String) {
        let label = EventLabel.key(code: code, characters: characters, charactersIgnoringModifiers: characters, modifiers: modifiers)
        #expect(label == InputLabel(text: expected, kind: .press))
    }

    @Test func keysWithoutANameAreIgnored() {
        #expect(EventLabel.key(code: 999, characters: "", charactersIgnoringModifiers: "", modifiers: []) == nil)
        #expect(EventLabel.key(code: 999, characters: nil, charactersIgnoringModifiers: nil, modifiers: []) == nil)
    }

    @Test(arguments: [
        (0, 1, [], "Left Click"),
        (1, 1, [], "Right Click"),
        (2, 1, [], "Middle Click"),
        (4, 1, [], "Button 5 Click"),
        (0, 2, [], "Left Double Click"),
        (0, 1, [.command, .shift], "⇧⌘ Left Click"),
    ] as [(Int, Int, NSEvent.ModifierFlags, String)])
    func clicksShowButtonAndCount(button: Int, count: Int, modifiers: NSEvent.ModifierFlags, expected: String) {
        #expect(EventLabel.click(button: button, count: count, modifiers: modifiers) == InputLabel(text: expected, kind: .press))
    }

    @Test(arguments: [
        (CGFloat(0), CGFloat(5), "Scroll ↑"), (0, -5, "Scroll ↓"), (-5, 1, "Scroll →"), (5, -1, "Scroll ←"),
    ])
    func scrollsShowTheLargerDirection(dx: CGFloat, dy: CGFloat, expected: String) {
        #expect(EventLabel.scroll(dx: dx, dy: dy) == InputLabel(text: expected, kind: .continuous))
    }

    @Test func gesturesShowTheirDirection() {
        #expect(EventLabel.magnify(0.1)?.text == "Zoom In")
        #expect(EventLabel.magnify(-0.1)?.text == "Zoom Out")
        #expect(EventLabel.rotate(2)?.text == "Rotate ↺")
        #expect(EventLabel.rotate(-2)?.text == "Rotate ↻")
        #expect(EventLabel.swipe(dx: 1, dy: 0) == InputLabel(text: "Swipe ←", kind: .press))
        #expect(EventLabel.swipe(dx: 0, dy: -1)?.text == "Swipe ↓")
    }

    @Test func pointerMovesAreContinuous() throws {
        let event = try #require(NSEvent.mouseEvent(
            with: .mouseMoved, location: .zero, modifierFlags: [], timestamp: 0,
            windowNumber: 0, context: nil, eventNumber: 0, clickCount: 0, pressure: 0
        ))
        #expect(EventLabel.label(for: event) == InputLabel(text: "Mouse Move", kind: .continuous))
    }

    @Test func eventsWithoutMovementAreIgnored() {
        #expect(EventLabel.scroll(dx: 0, dy: 0) == nil)
        #expect(EventLabel.magnify(0) == nil)
        #expect(EventLabel.rotate(0) == nil)
        #expect(EventLabel.swipe(dx: 0, dy: 0) == nil)
    }
}

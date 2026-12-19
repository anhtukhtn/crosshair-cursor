import AppKit
import Carbon.HIToolbox

/// Converts input events to the text that the event display shows.
enum EventLabel {
    /// Symbols of keys without a printable character.
    private static let keyNames: [Int: String] = [
        kVK_Return: "↩", kVK_ANSI_KeypadEnter: "⌤", kVK_Tab: "⇥", kVK_Space: "␣",
        kVK_Delete: "⌫", kVK_ForwardDelete: "⌦", kVK_Escape: "⎋",
        kVK_LeftArrow: "←", kVK_RightArrow: "→", kVK_UpArrow: "↑", kVK_DownArrow: "↓",
        kVK_Home: "↖", kVK_End: "↘", kVK_PageUp: "⇞", kVK_PageDown: "⇟",
        kVK_F1: "F1", kVK_F2: "F2", kVK_F3: "F3", kVK_F4: "F4", kVK_F5: "F5", kVK_F6: "F6",
        kVK_F7: "F7", kVK_F8: "F8", kVK_F9: "F9", kVK_F10: "F10", kVK_F11: "F11", kVK_F12: "F12",
    ]

    /// Modifier symbols in the order of the macOS menus.
    private static let modifierSymbols: [(NSEvent.ModifierFlags, String)] = [
        (.control, "⌃"), (.option, "⌥"), (.shift, "⇧"), (.command, "⌘"),
    ]

    /// Returns `nil` for events that the display does not show.
    static func label(for event: NSEvent) -> InputLabel? {
        switch event.type {
        case .keyDown:
            key(
                code: Int(event.keyCode),
                characters: event.characters,
                charactersIgnoringModifiers: event.charactersIgnoringModifiers,
                modifiers: event.modifierFlags
            )
        case .leftMouseDown, .rightMouseDown, .otherMouseDown:
            click(button: event.buttonNumber, count: event.clickCount, modifiers: event.modifierFlags)
        case .mouseMoved:
            InputLabel(text: "Mouse Move", kind: .continuous)
        case .leftMouseDragged:
            InputLabel(text: "Drag", kind: .continuous)
        // The scroll after the fingers leave the trackpad is not an input.
        case .scrollWheel where event.momentumPhase.isEmpty:
            scroll(dx: event.scrollingDeltaX, dy: event.scrollingDeltaY)
        case .magnify:
            magnify(event.magnification)
        case .rotate:
            rotate(CGFloat(event.rotation))
        case .swipe:
            swipe(dx: event.deltaX, dy: event.deltaY)
        case .smartMagnify:
            InputLabel(text: "Smart Zoom", kind: .press)
        default:
            nil
        }
    }

    static func symbols(of modifiers: NSEvent.ModifierFlags) -> String {
        modifierSymbols.filter { modifiers.contains($0.0) }.map(\.1).joined()
    }

    /// - Plain characters: shown as typed.
    /// - Shortcuts and keys without a character: modifier symbols and the key name.
    static func key(
        code: Int, characters: String?, charactersIgnoringModifiers: String?, modifiers: NSEvent.ModifierFlags
    ) -> InputLabel? {
        if TypingMonitor.isTypedCharacter(characters, modifiers: modifiers), let characters {
            return InputLabel(text: characters, kind: .text)
        }
        guard let name = keyNames[code] ?? charactersIgnoringModifiers.map({ $0.uppercased() }), !name.isEmpty
        else { return nil }
        return InputLabel(text: symbols(of: modifiers) + name, kind: .press)
    }

    /// - Parameter button: 0 is the left button, 1 the right button, 2 the middle button.
    static func click(button: Int, count: Int, modifiers: NSEvent.ModifierFlags) -> InputLabel {
        let name = switch button {
        case 0: "Left"
        case 1: "Right"
        case 2: "Middle"
        default: "Button \(button + 1)"
        }
        let action = count == 2 ? "Double Click" : "Click"
        let modifierText = symbols(of: modifiers)
        let prefix = modifierText.isEmpty ? "" : modifierText + " "
        return InputLabel(text: prefix + "\(name) \(action)", kind: .press)
    }

    /// The larger delta sets the direction. A positive vertical delta scrolls toward the top of the content.
    static func scroll(dx: CGFloat, dy: CGFloat) -> InputLabel? {
        direction(dx: -dx, dy: dy).map { InputLabel(text: "Scroll \($0)", kind: .continuous) }
    }

    /// A positive magnification enlarges the content.
    static func magnify(_ magnification: CGFloat) -> InputLabel? {
        guard magnification != 0 else { return nil }
        return InputLabel(text: magnification > 0 ? "Zoom In" : "Zoom Out", kind: .continuous)
    }

    /// A positive rotation turns counterclockwise.
    static func rotate(_ rotation: CGFloat) -> InputLabel? {
        guard rotation != 0 else { return nil }
        return InputLabel(text: rotation > 0 ? "Rotate ↺" : "Rotate ↻", kind: .continuous)
    }

    /// AppKit reports a positive horizontal delta for a swipe to the left.
    static func swipe(dx: CGFloat, dy: CGFloat) -> InputLabel? {
        direction(dx: -dx, dy: dy).map { InputLabel(text: "Swipe \($0)", kind: .press) }
    }

    /// - Parameters:
    ///   - dx: A positive value points right.
    ///   - dy: A positive value points up.
    private static func direction(dx: CGFloat, dy: CGFloat) -> String? {
        if dx == 0, dy == 0 { return nil }
        if abs(dy) >= abs(dx) { return dy > 0 ? "↑" : "↓" }
        return dx > 0 ? "→" : "←"
    }
}

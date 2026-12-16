import AppKit

/// Key operations that `TypingEffect` needs. Tests replace the system monitor through this protocol.
protocol TypingMonitoring {
    func start(onCharacter: @escaping () -> Void)
    func stop()
}

/// Reports each typed character in other apps. It does not store or forward the character.
/// macOS does not deliver keys from password fields.
final class TypingMonitor: TypingMonitoring {
    private var monitor: Any?

    func start(onCharacter: @escaping () -> Void) {
        guard monitor == nil else { return }
        monitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { event in
            guard Self.isTypedCharacter(event.characters, modifiers: event.modifierFlags) else { return }
            onCharacter()
        }
    }

    func stop() {
        monitor.map(NSEvent.removeMonitor)
        monitor = nil
    }

    /// Excludes shortcuts, control keys such as Return and Delete, and function keys such as the arrows.
    static func isTypedCharacter(_ characters: String?, modifiers: NSEvent.ModifierFlags) -> Bool {
        guard modifiers.isDisjoint(with: [.command, .control]),
              let scalar = characters?.unicodeScalars.first
        else { return false }
        // AppKit reports function keys as scalars in this private range.
        let functionKeys: ClosedRange<UInt32> = 0xF700...0xF8FF
        return !CharacterSet.controlCharacters.contains(scalar) && !functionKeys.contains(scalar.value)
    }
}

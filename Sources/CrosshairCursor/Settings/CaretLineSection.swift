import SwiftUI

/// Form section that controls the line over the insertion point of other apps.
/// The caret line is a part of the typing effect, so the section is disabled while the typing effect is off.
struct CaretLineSection: View {
    @Bindable var typingEffect: TypingEffect

    var body: some View {
        Section("Caret Line") {
            Toggle("Caret Line", isOn: $typingEffect.showsCaretLine)
            Group {
                SliderRow(
                    title: "Caret Line Position",
                    value: $typingEffect.caretLinePosition,
                    range: TypingEffect.caretLinePositions,
                    unit: .precisePoints
                )
                SliderRow(
                    title: "Caret Line Width",
                    value: $typingEffect.caretLineWidth,
                    range: TypingEffect.caretLineWidths,
                    unit: .precisePoints
                )
                SliderRow(
                    title: "Caret Line Height",
                    value: $typingEffect.caretLineHeight,
                    range: TypingEffect.caretLineHeights,
                    unit: .percent
                )
            }
            .disabled(!typingEffect.showsCaretLine)
        }
        .disabled(!typingEffect.isEnabled)
    }
}

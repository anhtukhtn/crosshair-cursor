import SwiftUI

/// Form section that controls the crosshair effect on typed characters.
struct TypingEffectSection: View {
    @Bindable var typingEffect: TypingEffect

    var body: some View {
        Section("Typing Effect") {
            Toggle("Typing Effect", isOn: $typingEffect.isEnabled)
            Group {
                SliderRow(
                    title: "Crosshair Size",
                    value: $typingEffect.size,
                    range: TypingEffect.sizes,
                    unit: .points
                )
                SliderRow(
                    title: "Crosshair Line Width",
                    value: $typingEffect.crosshairLineWidth,
                    range: TypingEffect.crosshairLineWidths,
                    unit: .precisePoints
                )
                SliderRow(
                    title: "Horizontal Offset",
                    value: $typingEffect.horizontalOffset,
                    range: TypingEffect.offsets,
                    unit: .points
                )
                SliderRow(
                    title: "Vertical Offset",
                    value: $typingEffect.verticalOffset,
                    range: TypingEffect.offsets,
                    unit: .points
                )
                SliderRow(
                    title: "Typing Line Alpha",
                    value: $typingEffect.lineAlpha,
                    range: TypingEffect.lineAlphas,
                    unit: .percent
                )
            }
            .disabled(!typingEffect.isEnabled)
            if typingEffect.requiresPermission {
                LabeledContent("Accessibility permission is required.") {
                    Button("Open Accessibility", action: SystemAccessibilityPermission.openSystemSettings)
                }
            }
        }
    }
}

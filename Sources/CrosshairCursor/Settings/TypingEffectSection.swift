import SwiftUI

/// Form section that controls the crosshair effect on typed characters.
struct TypingEffectSection: View {
    @Bindable var typingEffect: TypingEffect

    var body: some View {
        Section {
            Toggle("Typing Effect", isOn: $typingEffect.isEnabled)
            Group {
                SliderRow(
                    title: "Crosshair Size",
                    value: $typingEffect.size,
                    range: TypingEffect.sizes,
                    unit: .points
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

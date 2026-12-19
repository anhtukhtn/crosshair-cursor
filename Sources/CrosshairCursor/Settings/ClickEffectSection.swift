import SwiftUI

/// Form section that controls the circle effect on clicks.
struct ClickEffectSection: View {
    @Bindable var clickEffect: ClickEffect

    var body: some View {
        Section("Click Effect") {
            Toggle("Click Effect", isOn: $clickEffect.isEnabled)
            SliderRow(
                title: "Circle Size",
                value: $clickEffect.size,
                range: ClickEffect.sizes,
                unit: .points
            )
            .disabled(!clickEffect.isEnabled)
        }
    }
}

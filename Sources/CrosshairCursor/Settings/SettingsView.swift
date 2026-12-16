import SwiftUI

/// Form that edits the line style, the effects, and the login item.
struct SettingsView: View {
    @Bindable var store: StyleStore
    let clickEffect: ClickEffect
    let typingEffect: TypingEffect
    let loginItem: LoginItem

    private var color: Binding<Color> {
        Binding(
            get: { Color(nsColor: store.style.color) },
            set: { store.style = store.style.withColor(NSColor($0)) }
        )
    }

    var body: some View {
        Form {
            Section {
                ColorPicker("Line Color", selection: color, supportsOpacity: false)
                SliderRow(
                    title: "Line Alpha",
                    value: $store.style.alpha,
                    range: 0...1,
                    unit: .percent
                )
            }
            ClickEffectSection(clickEffect: clickEffect)
            TypingEffectSection(typingEffect: typingEffect)
            LoginItemSection(loginItem: loginItem)
        }
        .formStyle(.grouped)
        .frame(width: 360)
        .fixedSize()
    }
}

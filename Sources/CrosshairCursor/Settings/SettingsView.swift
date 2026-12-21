import SwiftUI

/// Scrollable form that edits the line style, the effects, the event display, and the login item.
struct SettingsView: View {
    @Bindable var store: StyleStore
    let clickEffect: ClickEffect
    let typingEffect: TypingEffect
    let eventDisplay: EventDisplay
    let loginItem: LoginItem

    private var color: Binding<Color> {
        Binding(
            get: { Color(nsColor: store.style.color) },
            set: { store.style = store.style.withColor(NSColor($0)) }
        )
    }

    var body: some View {
        Form {
            Section("Cursor Lines") {
                ColorPicker("Line Color", selection: color, supportsOpacity: false)
                SliderRow(
                    title: "Line Alpha",
                    value: $store.style.alpha,
                    range: 0...1,
                    unit: .percent
                )
                SliderRow(
                    title: "Line Width",
                    value: $store.style.lineWidth,
                    range: CrosshairStyle.lineWidths,
                    unit: .precisePoints
                )
            }
            ClickEffectSection(clickEffect: clickEffect)
            TypingEffectSection(typingEffect: typingEffect)
            CaretLineSection(typingEffect: typingEffect)
            EventDisplaySection(eventDisplay: eventDisplay)
            EventAppearanceSection(eventDisplay: eventDisplay)
            LoginItemSection(loginItem: loginItem)
        }
        .formStyle(.grouped)
        // The fixed height keeps the window on small screens. The form scrolls inside it.
        .frame(width: 380, height: 640)
    }
}

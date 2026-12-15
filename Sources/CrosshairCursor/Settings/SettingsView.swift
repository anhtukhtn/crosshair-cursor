import SwiftUI

/// Form that edits the line style and the login item.
struct SettingsView: View {
    @Bindable var store: StyleStore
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
                LabeledContent("Line Alpha") {
                    HStack {
                        Slider(value: $store.style.alpha, in: 0...1)
                            .accessibilityLabel("Line Alpha")
                        Text(store.style.alpha, format: .percent.precision(.fractionLength(0)))
                            .monospacedDigit()
                            .frame(width: 44, alignment: .trailing)
                    }
                }
            }
            LoginItemSection(loginItem: loginItem)
        }
        .formStyle(.grouped)
        .frame(width: 360)
        .fixedSize()
    }
}

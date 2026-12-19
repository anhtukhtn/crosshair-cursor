import SwiftUI

/// Form section that controls the text and the border of the event display.
struct EventAppearanceSection: View {
    @Bindable var eventDisplay: EventDisplay

    /// Keeps the stored color when the picker returns a color without an sRGB form.
    private func binding(_ color: ReferenceWritableKeyPath<EventDisplay, RGBAColor>) -> Binding<Color> {
        Binding(
            get: { eventDisplay[keyPath: color].color },
            set: { eventDisplay[keyPath: color] = RGBAColor($0) ?? eventDisplay[keyPath: color] }
        )
    }

    var body: some View {
        Section("Event Appearance") {
            SliderRow(
                title: "Text Size",
                value: $eventDisplay.textSize,
                range: EventDisplay.textSizes,
                unit: .points
            )
            Picker("Text Weight", selection: $eventDisplay.textWeight) {
                ForEach(EventTextWeight.allCases) { Text($0.title).tag($0) }
            }
            ColorPicker("Text Color", selection: binding(\.textColor))
            ColorPicker("Fill Color", selection: binding(\.fillColor))
            SliderRow(
                title: "Fill Width",
                value: $eventDisplay.fillWidth,
                range: EventDisplay.fillWidths,
                unit: .points
            )
            SliderRow(
                title: "Fill Height",
                value: $eventDisplay.fillHeight,
                range: EventDisplay.fillHeights,
                unit: .points
            )
            SliderRow(
                title: "Border Width",
                value: $eventDisplay.borderWidth,
                range: EventDisplay.borderWidths,
                unit: .precisePoints
            )
            ColorPicker("Border Color", selection: binding(\.borderColor))
                .disabled(eventDisplay.borderWidth == 0)
        }
        .disabled(!eventDisplay.isEnabled)
    }
}

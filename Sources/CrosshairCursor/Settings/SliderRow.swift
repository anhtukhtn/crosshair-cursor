import SwiftUI

/// Form row that edits one value with a slider or with a number field.
struct SliderRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let unit: ValueUnit

    private var number: Binding<Double> {
        Binding(
            get: { unit.number(for: value) },
            set: { value = unit.value(for: $0, in: range) ?? value }
        )
    }

    var body: some View {
        LabeledContent(title) {
            HStack {
                Slider(value: $value, in: range)
                    .accessibilityLabel(title)
                TextField(title, value: number, format: .number.precision(.fractionLength(0)).grouping(.never))
                    .labelsHidden()
                    .textFieldStyle(.roundedBorder)
                    .multilineTextAlignment(.trailing)
                    .monospacedDigit()
                    .frame(width: 48)
                Text(unit.symbol)
                    .frame(width: 16, alignment: .leading)
            }
        }
    }
}

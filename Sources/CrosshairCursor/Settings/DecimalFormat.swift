import Foundation

/// Shows a number in the format of the user's region. Accepts a decimal point and a decimal comma.
nonisolated struct DecimalFormat: ParseableFormatStyle {
    let decimals: Int

    var parseStrategy: Strategy { Strategy() }

    func format(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(decimals)).grouping(.never))
    }

    struct Strategy: ParseStrategy {
        func parse(_ text: String) throws -> Double {
            let number = text.trimmingCharacters(in: .whitespaces)
                .replacingOccurrences(of: ",", with: ".")
                // Some regions show this character as the minus sign.
                .replacingOccurrences(of: "\u{2212}", with: "-")
            guard let value = Double(number) else { throw CocoaError(.formatting) }
            return value
        }
    }
}

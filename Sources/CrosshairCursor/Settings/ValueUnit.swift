/// Converts between a stored value and the number that the settings show.
struct ValueUnit {
    let symbol: String
    /// Shown number for a stored value of 1.
    let scale: Double
    /// Decimal places of the shown number.
    let decimals: Int

    static let points = ValueUnit(symbol: "pt", scale: 1, decimals: 0)
    /// For small distances, where one pixel of a Retina display (0.5 points) is visible.
    static let precisePoints = ValueUnit(symbol: "pt", scale: 1, decimals: 1)
    static let percent = ValueUnit(symbol: "%", scale: 100, decimals: 0)

    func number(for value: Double) -> Double {
        value * scale
    }

    /// Returns the stored value for a typed number, limited to `range`.
    /// Returns nil for the text "nan", which the number field accepts as a number.
    func value(for number: Double, in range: ClosedRange<Double>) -> Double? {
        number.isNaN ? nil : (number / scale).clamped(to: range)
    }
}

import AppKit

/// Appearance of the lines. All components are sRGB values in 0...1.
struct CrosshairStyle: Codable, Equatable {
    var red: Double
    var green: Double
    var blue: Double
    var alpha: Double
    /// Line width in points.
    var lineWidth: Double = Self.standardLineWidth

    /// Permitted line widths in points.
    static let lineWidths = 1.0...20.0
    static let standardLineWidth = 1.0

    static let standard = CrosshairStyle(red: 1, green: 0, blue: 0, alpha: 0.6)

    /// Line color without alpha.
    var color: NSColor {
        NSColor(srgbRed: red, green: green, blue: blue, alpha: 1)
    }

    /// Returns the factor that reduces `alpha` to `limit`.
    /// Returns 1 when `alpha` is not above `limit`.
    func opacity(limitedTo limit: Double) -> Double {
        alpha > limit ? limit / alpha : 1
    }

    /// Returns a copy with a new color and the same alpha.
    /// Returns an unchanged copy when the color has no sRGB form.
    func withColor(_ color: NSColor) -> CrosshairStyle {
        guard let rgb = color.usingColorSpace(.sRGB) else { return self }
        return CrosshairStyle(
            red: rgb.redComponent,
            green: rgb.greenComponent,
            blue: rgb.blueComponent,
            alpha: alpha,
            lineWidth: lineWidth
        )
    }
}

extension CrosshairStyle {
    /// Styles saved before the line width setting have no `lineWidth` key.
    /// - Missing key: the standard line width.
    /// - Saved value: clamped to `lineWidths`.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        red = try container.decode(Double.self, forKey: .red)
        green = try container.decode(Double.self, forKey: .green)
        blue = try container.decode(Double.self, forKey: .blue)
        alpha = try container.decode(Double.self, forKey: .alpha)
        lineWidth = (try container.decodeIfPresent(Double.self, forKey: .lineWidth) ?? Self.standardLineWidth)
            .clamped(to: Self.lineWidths)
    }
}

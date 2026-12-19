import SwiftUI

/// Font weights that the event display offers. The raw value is stored in the settings.
enum EventTextWeight: String, CaseIterable, Identifiable {
    case light, regular, medium, semibold, bold

    static let standard = EventTextWeight.regular

    var id: Self { self }

    /// Name in the settings.
    var title: String { rawValue.capitalized }

    var fontWeight: Font.Weight {
        switch self {
        case .light: .light
        case .regular: .regular
        case .medium: .medium
        case .semibold: .semibold
        case .bold: .bold
        }
    }
}

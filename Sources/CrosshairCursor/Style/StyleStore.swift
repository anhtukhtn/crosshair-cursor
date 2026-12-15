import Foundation
import Observation

/// Single source of truth for the line style. Every change is saved to `UserDefaults`.
@Observable
final class StyleStore {
    private static let key = "crosshairStyle"

    @ObservationIgnored private let defaults: UserDefaults

    var style: CrosshairStyle {
        didSet { save() }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        style = defaults.data(forKey: Self.key)
            .flatMap { try? JSONDecoder().decode(CrosshairStyle.self, from: $0) }
            ?? .standard
    }

    private func save() {
        defaults.set(try? JSONEncoder().encode(style), forKey: Self.key)
    }
}

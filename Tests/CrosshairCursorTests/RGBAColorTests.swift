import SwiftUI
import Testing
@testable import CrosshairCursor

struct RGBAColorTests {
    @Test func convertsToAndFromSwiftUIColors() throws {
        let original = RGBAColor(red: 1, green: 0.5, blue: 0.25, alpha: 0.75)
        let converted = try #require(RGBAColor(original.color))
        #expect(abs(converted.red - 1) < 0.001)
        #expect(abs(converted.green - 0.5) < 0.001)
        #expect(abs(converted.blue - 0.25) < 0.001)
        #expect(abs(converted.alpha - 0.75) < 0.001)
    }
}

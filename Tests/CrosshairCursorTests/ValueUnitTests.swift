import Testing
@testable import CrosshairCursor

struct ValueUnitTests {
    @Test func percentConvertsBetweenTheStoredValueAndTheShownNumber() {
        #expect(ValueUnit.percent.number(for: 0.25) == 25)
        #expect(ValueUnit.percent.value(for: 25, in: 0...1) == 0.25)
    }

    @Test(arguments: [(5, 10), (20, 20), (9999, 400), (-Double.infinity, 10)] as [(Double, Double)])
    func typedNumbersAreLimitedToTheRange(number: Double, expected: Double) {
        #expect(ValueUnit.points.value(for: number, in: 10...400) == expected)
    }

    @Test func textThatIsNotANumberIsRejected() {
        #expect(ValueUnit.points.value(for: .nan, in: 10...400) == nil)
    }
}

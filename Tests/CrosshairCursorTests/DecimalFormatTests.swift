import Testing
@testable import CrosshairCursor

struct DecimalFormatTests {
    @Test(arguments: [("-1.5", -1.5), ("-1,5", -1.5), ("\u{2212}1,5", -1.5), (" 20 ", 20)])
    func bothDecimalCharactersAreAccepted(text: String, expected: Double) throws {
        #expect(try DecimalFormat.Strategy().parse(text) == expected)
    }

    @Test(arguments: ["", "abc", "1,2,3"])
    func textThatIsNotANumberIsRejected(text: String) {
        #expect(throws: (any Error).self) { try DecimalFormat.Strategy().parse(text) }
    }

    @Test(arguments: [(-1.5, 1), (20, 0)])
    func shownNumbersCanBeReadAgain(value: Double, decimals: Int) throws {
        #expect(try DecimalFormat.Strategy().parse(DecimalFormat(decimals: decimals).format(value)) == value)
    }
}

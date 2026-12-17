import Foundation
import Testing
@testable import CrosshairCursor

struct CaretFrameTests {
    private let area = CGRect(x: 10, y: 20, width: 100, height: 50)

    private func caret(x: CGFloat, y: CGFloat) -> CGRect {
        CGRect(x: x, y: y, width: 0, height: 20)
    }

    @Test func caretBeforeACharacterIsAtItsLeftEdge() {
        #expect(CaretFrame.before(CGRect(x: 50, y: 100, width: 8, height: 20)) == caret(x: 50, y: 100))
    }

    @Test(arguments: [nil, CGRect(x: 58, y: 80, width: 0, height: 20), CGRect(x: 58, y: 100, width: 0, height: 20)])
    func caretAfterTheLastCharacterIsAtItsRightEdge(emptyRange: CGRect?) {
        let character = CGRect(x: 50, y: 100, width: 8, height: 20)
        #expect(CaretFrame.after(character, emptyRange: emptyRange) == caret(x: 58, y: 100))
    }

    /// AppKit reports y 100 for this caret. Other apps can report y 120.
    @Test(arguments: [CGFloat(100), 120])
    func caretAfterALineBreakIsOnTheNextLine(reportedY: CGFloat) {
        let lineBreak = CGRect(x: 50, y: 100, width: 300, height: 20)
        let emptyRange = CGRect(x: 5, y: reportedY, width: 0, height: 20)
        #expect(CaretFrame.after(lineBreak, emptyRange: emptyRange) == caret(x: 5, y: 120))
    }

    @Test func caretAfterAWebLineBreakKeepsTheReportedLine() {
        let lineBreak = CGRect(x: 5, y: 120, width: 0, height: 20)
        #expect(CaretFrame.after(lineBreak, emptyRange: lineBreak) == caret(x: 5, y: 120))
    }

    @Test func emptyWebParagraphsShowTheCaretOnlyWhenTheyHaveOneLine() {
        #expect(CaretFrame.inSelection(CGRect(x: 5, y: 120, width: 400, height: 20)) == caret(x: 5, y: 120))
        #expect(CaretFrame.inSelection(CGRect(x: 5, y: 120, width: 400, height: 62)) == nil)
        #expect(CaretFrame.inSelection(CGRect(x: 5, y: 120, width: 0, height: 62)) != nil)
    }

    @Test func drawnAreaDependsOnTheKindOfApp() {
        let position = caret(x: 50, y: 100)
        #expect(CaretFrame.drawnArea(of: position, isWeb: true) == CGRect(x: 49.5, y: 100, width: 1, height: 20))
        #expect(CaretFrame.drawnArea(of: position, isWeb: false) == CGRect(x: 49, y: 100, width: 2, height: 20))
    }

    /// AppKit reports y 5 for this caret. Other apps can report y 25.
    @Test(arguments: [CGFloat(5), 25])
    func caretInAnEmptyInputIsInsideTheInput(reportedY: CGFloat) {
        let emptyRange = CGRect(x: 12, y: reportedY, width: 0, height: 20)
        #expect(CaretFrame.inEmptyInput(area, emptyRange: emptyRange) == caret(x: 12, y: 25))
    }

    @Test(arguments: [CGPoint(x: 10, y: 30), CGPoint(x: 110, y: 30), CGPoint(x: 60, y: 45)])
    func caretsInsideTheAreaAreVisible(origin: CGPoint) {
        #expect(CaretFrame.isVisible(caret(x: origin.x, y: origin.y), in: area))
    }

    @Test(arguments: [CGPoint(x: 60, y: -5), CGPoint(x: 60, y: 70), CGPoint(x: 0, y: 30), CGPoint(x: 120, y: 30)])
    func caretsScrolledOutOfTheAreaAreHidden(origin: CGPoint) {
        #expect(!CaretFrame.isVisible(caret(x: origin.x, y: origin.y), in: area))
    }
}

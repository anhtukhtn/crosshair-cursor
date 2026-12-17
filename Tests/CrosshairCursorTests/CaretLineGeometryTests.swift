import Foundation
import Testing
@testable import CrosshairCursor

struct CaretLineGeometryTests {
    @Test(arguments: [
        // Primary screen.
        (CGRect(x: 100, y: 300, width: 0, height: 16), CGRect(x: 100, y: 484, width: 3, height: 16)),
        // Screen above the primary screen.
        (CGRect(x: 100, y: -400, width: 0, height: 16), CGRect(x: 100, y: 1184, width: 3, height: 16)),
        // Screen to the left of the primary screen.
        (CGRect(x: -500, y: 300, width: 0, height: 16), CGRect(x: -500, y: 484, width: 3, height: 16)),
    ])
    func convertsTheCaretToAppKitCoordinates(caret: CGRect, expected: CGRect) {
        let line = CaretLineGeometry.frame(covering: caret, position: 0, width: 3, primaryScreenHeight: 800)
        #expect(line == expected)
    }

    @Test(arguments: [(-2.5, 1.0, 97.5), (4.0, 12.0, 104.0)] as [(CGFloat, CGFloat, CGFloat)])
    func positionAndWidthChangeTheLine(position: CGFloat, width: CGFloat, expectedX: CGFloat) {
        let caret = CGRect(x: 100, y: 300, width: 2, height: 16)
        let line = CaretLineGeometry.frame(
            covering: caret, position: position, width: width, primaryScreenHeight: 800
        )
        #expect(line == CGRect(x: expectedX, y: 484, width: width, height: 16))
    }

    @Test func fractionalCaretsAreFullyCovered() {
        let caret = CGRect(x: 45.97, y: 200.4, width: 2, height: 20.6)
        let line = CaretLineGeometry.frame(covering: caret, position: 0, width: 3, primaryScreenHeight: 800)
        #expect(line.contains(CGRect(x: 45.97, y: 800 - 221, width: 2, height: 20.6)))
    }
}

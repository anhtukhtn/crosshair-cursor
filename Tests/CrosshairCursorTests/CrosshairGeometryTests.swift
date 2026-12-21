import Foundation
import Testing
@testable import CrosshairCursor

struct CrosshairGeometryTests {
    /// Screen placed left of and above the main screen, so its origin is not zero.
    private let screen = CGRect(x: -78, y: 800, width: 1504, height: 846)

    private func geometry(_ x: CGFloat, _ y: CGFloat, scale: CGFloat = 2) -> CrosshairGeometry? {
        CrosshairGeometry(cursor: CGPoint(x: x, y: y), screenFrame: screen, scale: scale)
    }

    @Test func linesSpanTheScreenAndCrossAtTheCursor() throws {
        let lines = try #require(geometry(422, 1000))
        #expect(lines.horizontal == CGRect(x: 0, y: 199.5, width: 1504, height: 1))
        #expect(lines.vertical == CGRect(x: 499.5, y: 0, width: 1, height: 846))
    }

    @Test func linesHaveTheRequestedWidthAndStayCentered() throws {
        let lines = try #require(
            CrosshairGeometry(cursor: CGPoint(x: 422, y: 1000), screenFrame: screen, scale: 2, thickness: 5)
        )
        #expect(lines.horizontal == CGRect(x: 0, y: 197.5, width: 1504, height: 5))
        #expect(lines.vertical == CGRect(x: 497.5, y: 0, width: 5, height: 846))
    }

    @Test func wideLinesStayFullyVisibleAtTheScreenEdge() throws {
        let lines = try #require(
            CrosshairGeometry(cursor: CGPoint(x: -78, y: 800.01), screenFrame: screen, scale: 2, thickness: 20)
        )
        #expect(lines.horizontal.minY == 0)
        #expect(lines.vertical.minX == 0)
    }

    @Test func linesAreHiddenWhenTheCursorIsOnAnotherScreen() {
        #expect(geometry(500, 400) == nil)
    }

    @Test(arguments: [(-78.0, 1646.0), (1425.99, 1646.0), (-78.0, 800.01), (1425.99, 800.01)])
    func linesStayFullyVisibleInEveryCorner(x: Double, y: Double) throws {
        let lines = try #require(geometry(x, y))
        let bounds = CGRect(origin: .zero, size: screen.size)
        #expect(bounds.contains(lines.horizontal))
        #expect(bounds.contains(lines.vertical))
    }

    @Test(arguments: [1.0, 2.0])
    func linesAlignToDevicePixels(scale: Double) throws {
        let lines = try #require(geometry(100.37, 1000.81, scale: scale))
        #expect((lines.horizontal.minY * scale).truncatingRemainder(dividingBy: 1) == 0)
        #expect((lines.vertical.minX * scale).truncatingRemainder(dividingBy: 1) == 0)
    }
}

import Foundation

/// Calculates the caret frame from the frames that other apps report.
/// AppKit reports the frame of an empty range one line too high, so its vertical position is not reliable.
/// All frames have a top-left origin.
nonisolated enum CaretFrame {
    /// Highest paragraph in points that counts as a single line.
    private static let highestParagraphLine: CGFloat = 40

    /// Caret before a character.
    static func before(_ character: CGRect) -> CGRect {
        CGRect(x: character.minX, y: character.minY, width: 0, height: character.height)
    }

    /// Caret after the last character.
    /// - Line break in AppKit: its frame is on the line that it ends, so the caret is one line lower.
    /// - Line break in web pages: its frame has the width 0 and is already on the new line.
    /// - Parameter emptyRange: Frame of the empty range at the caret. It shows whether the caret is on a new line.
    static func after(_ character: CGRect, emptyRange: CGRect?) -> CGRect {
        guard character.width > 0 else { return before(character) }
        let newLineStart = emptyRange.map(\.minX).flatMap { $0 <= character.minX ? $0 : nil }
        return CGRect(
            x: newLineStart ?? character.maxX,
            y: newLineStart == nil ? character.minY : character.maxY,
            width: 0,
            height: character.height
        )
    }

    /// Caret in a text input without text. A frame above the input is moved down by one line.
    static func inEmptyInput(_ input: CGRect, emptyRange: CGRect) -> CGRect {
        let caret = before(emptyRange)
        return caret.midY < input.minY ? caret.offsetBy(dx: 0, dy: caret.height) : caret
    }

    /// Caret from the frame of a collapsed text selection in a web page.
    /// In an empty paragraph, web pages report the frame of the paragraph instead of the caret.
    /// Returns `nil` for a frame that is higher than one line, because the caret height is then unknown.
    static func inSelection(_ selection: CGRect) -> CGRect? {
        selection.width == 0 || selection.height <= highestParagraphLine ? before(selection) : nil
    }

    /// Area that the app draws for a caret position.
    /// - Web page: the caret is 1 point wide. Chrome reports whole points only.
    ///   The caret usually starts 0.5 points before the reported position. The measured range is 0 to 1 point.
    /// - AppKit: the caret is centered on the position and is 2 points wide.
    static func drawnArea(of caret: CGRect, isWeb: Bool) -> CGRect {
        CGRect(x: caret.minX - (isWeb ? 0.5 : 1), y: caret.minY, width: isWeb ? 1 : 2, height: caret.height)
    }

    static func isVisible(_ caret: CGRect, in area: CGRect) -> Bool {
        (area.minX...area.maxX).contains(caret.midX) && (area.minY...area.maxY).contains(caret.midY)
    }
}

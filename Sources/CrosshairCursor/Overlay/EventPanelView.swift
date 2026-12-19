import SwiftUI

/// Recent input events as a column at the bottom-right corner. The newest event is at the bottom.
/// The corners grow with the text size.
struct EventPanelView: View {
    let display: EventDisplay

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: display.textSize * 0.45)
    }

    var body: some View {
        VStack(alignment: .trailing, spacing: 6) {
            ForEach(display.history.entries) { entry in
                Text(entry.title)
                    .font(.system(size: display.textSize, weight: display.textWeight.fontWeight, design: .rounded))
                    .lineLimit(1)
                    .foregroundStyle(display.textColor.color)
                    .padding(.horizontal, display.fillWidth)
                    .padding(.vertical, display.fillHeight)
                    .background(display.fillColor.color, in: shape)
                    .overlay(shape.strokeBorder(display.borderColor.color, lineWidth: display.borderWidth))
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        .animation(.easeOut(duration: 0.2), value: display.history.entries.map(\.id))
    }
}

import Foundation
import Observation

/// Recent input events that the event display shows. The newest entry is last.
@Observable
final class EventHistory {
    struct Entry: Identifiable, Equatable {
        let id: Int
        var label: InputLabel
        var count: Int
        var time: TimeInterval

        /// Shown text. Counted repeats appear as a suffix.
        var title: String {
            count > 1 ? "\(label.text) ×\(count)" : label.text
        }
    }

    /// Seconds that an entry stays after its last event.
    static let visibleDuration: TimeInterval = 2
    /// Highest number of entries on the screen.
    static let maximumCount = 5
    /// Highest number of typed characters in one entry. Older characters are removed first.
    static let maximumTextLength = 24

    @ObservationIgnored private let now: () -> TimeInterval
    @ObservationIgnored private var nextID = 0
    private(set) var entries: [Entry] = []

    /// - Parameter now: Returns the current time in seconds. Only differences between two times are used.
    init(now: @escaping () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }) {
        self.now = now
    }

    /// Joins the label to the newest entry when both belong together, otherwise adds an entry.
    /// - Typed text after typed text: the characters are appended.
    /// - The same press again: the count increases.
    /// - The same continuous action again: the entry stays longer.
    func add(_ label: InputLabel) {
        removeExpired()
        let time = now()
        if var last = entries.last {
            switch label.kind {
            case .text where last.label.kind == .text:
                last.label = InputLabel(text: String((last.label.text + label.text).suffix(Self.maximumTextLength)), kind: .text)
            case .press where last.label == label:
                last.count += 1
            case .continuous where last.label == label:
                break
            default:
                append(label, at: time)
                return
            }
            last.time = time
            entries[entries.count - 1] = last
            return
        }
        append(label, at: time)
    }

    func removeExpired() {
        let time = now()
        entries.removeAll { time - $0.time >= Self.visibleDuration }
    }

    func removeAll() {
        entries.removeAll()
    }

    private func append(_ label: InputLabel, at time: TimeInterval) {
        entries.append(Entry(id: nextID, label: label, count: 1, time: time))
        nextID += 1
        entries.removeFirst(max(0, entries.count - Self.maximumCount))
    }
}

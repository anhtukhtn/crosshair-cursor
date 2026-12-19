import Foundation
import Testing
@testable import CrosshairCursor

struct EventHistoryTests {
    private final class Clock {
        var time = 100.0
    }

    private let clock = Clock()
    private var history: EventHistory { EventHistory(now: { [clock] in clock.time }) }

    @Test func typedCharactersJoinIntoOneEntry() {
        let history = history
        "Hello".forEach { history.add(InputLabel(text: String($0), kind: .text)) }
        #expect(history.entries.map(\.title) == ["Hello"])
    }

    @Test func longTextKeepsTheNewestCharacters() {
        let history = history
        (0..<30).forEach { history.add(InputLabel(text: String($0 % 10), kind: .text)) }
        #expect(history.entries.first?.title == "678901234567890123456789")
    }

    @Test func repeatedPressesAreCounted() {
        let history = history
        let copy = InputLabel(text: "⌘C", kind: .press)
        history.add(copy)
        history.add(copy)
        history.add(copy)
        #expect(history.entries.map(\.title) == ["⌘C ×3"])
    }

    @Test func continuousActionsExtendOneEntry() {
        let history = history
        let scroll = InputLabel(text: "Scroll ↓", kind: .continuous)
        history.add(scroll)
        clock.time += 1.5
        history.add(scroll)
        clock.time += 1.5
        history.removeExpired()
        #expect(history.entries.map(\.title) == ["Scroll ↓"])
    }

    @Test func differentEventsGetNewEntries() {
        let history = history
        history.add(InputLabel(text: "ab", kind: .text))
        history.add(InputLabel(text: "↩", kind: .press))
        history.add(InputLabel(text: "c", kind: .text))
        #expect(history.entries.map(\.title) == ["ab", "↩", "c"])
    }

    @Test func entriesExpireAfterTheVisibleDuration() {
        let history = history
        history.add(InputLabel(text: "⌘C", kind: .press))
        clock.time += 1
        history.add(InputLabel(text: "⌘V", kind: .press))
        clock.time += 1
        history.removeExpired()
        #expect(history.entries.map(\.title) == ["⌘V"])
    }

    @Test func expiredEntriesDoNotJoinNewEvents() {
        let history = history
        history.add(InputLabel(text: "⌘C", kind: .press))
        clock.time += 3
        history.add(InputLabel(text: "⌘C", kind: .press))
        #expect(history.entries.map(\.title) == ["⌘C"])
    }

    @Test func onlyTheNewestEntriesStay() {
        let history = history
        (1...7).forEach { history.add(InputLabel(text: "F\($0)", kind: .press)) }
        #expect(history.entries.map(\.title) == ["F3", "F4", "F5", "F6", "F7"])
    }
}

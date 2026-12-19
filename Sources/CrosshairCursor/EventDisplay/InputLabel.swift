/// Text that the event display shows for one input event.
struct InputLabel: Equatable {
    enum Kind {
        /// Typed characters. Consecutive characters join into one entry.
        case text
        /// Single action, such as a shortcut or a click. Repeats are counted.
        case press
        /// Action that sends many events, such as a scroll or a gesture. Repeats extend the entry.
        case continuous
    }

    let text: String
    let kind: Kind
}

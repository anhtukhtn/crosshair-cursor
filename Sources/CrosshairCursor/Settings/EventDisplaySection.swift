import SwiftUI

/// Form section that controls the display of input events.
struct EventDisplaySection: View {
    @Bindable var eventDisplay: EventDisplay

    var body: some View {
        Section("Event Display") {
            Toggle("Event Display", isOn: $eventDisplay.isEnabled)
            if eventDisplay.requiresPermission {
                LabeledContent("Key display requires the Accessibility permission.") {
                    Button("Open Accessibility", action: SystemAccessibilityPermission.openSystemSettings)
                }
            }
        }
    }
}

import ServiceManagement
import SwiftUI

/// Form section that controls whether the app launches at login.
struct LoginItemSection: View {
    let loginItem: LoginItem

    private var isRegistered: Binding<Bool> {
        Binding(get: { loginItem.isRegistered }, set: { loginItem.setRegistered($0) })
    }

    var body: some View {
        Section("Startup") {
            Toggle("Launch at Login", isOn: isRegistered)
            if loginItem.requiresApproval {
                LabeledContent("Approval is required in System Settings.") {
                    Button("Open Login Items", action: SMAppService.openSystemSettingsLoginItems)
                }
            } else if let message = loginItem.errorMessage {
                Text(message).foregroundStyle(.red)
            }
        }
        // The user can change the login item in System Settings while this app is inactive.
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            loginItem.refresh()
        }
    }
}

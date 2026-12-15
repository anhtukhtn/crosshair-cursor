import Observation
import ServiceManagement

/// Login item state of this app.
/// macOS is the single source of truth, because the user can also change the state in System Settings.
@Observable
final class LoginItem {
    @ObservationIgnored private let service: LoginItemService

    private(set) var status: SMAppService.Status
    private(set) var errorMessage: String?

    init(service: LoginItemService = SMAppService.mainApp) {
        self.service = service
        status = service.status
    }

    /// True when macOS blocks the registered login item until the user allows it in System Settings.
    var requiresApproval: Bool { status == .requiresApproval }

    var isRegistered: Bool { status == .enabled || requiresApproval }

    func setRegistered(_ registered: Bool) {
        do {
            try registered ? service.register() : service.unregister()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
        refresh()
    }

    /// Reads the current state from macOS.
    func refresh() {
        status = service.status
    }
}

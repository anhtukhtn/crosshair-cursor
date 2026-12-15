import ServiceManagement
import Testing
@testable import CrosshairCursor

struct LoginItemTests {
    private struct Failure: Error {}

    /// Replaces macOS, so the tests never change the login items of this Mac.
    private final class FakeService: LoginItemService {
        var status: SMAppService.Status = .notRegistered
        var statusAfterRegister: SMAppService.Status = .enabled
        var fails = false

        func register() throws {
            status = statusAfterRegister
            if fails { throw Failure() }
        }

        func unregister() throws {
            if fails { throw Failure() }
            status = .notRegistered
        }
    }

    private let service = FakeService()

    @Test func registersAndUnregisters() {
        let item = LoginItem(service: service)
        #expect(!item.isRegistered)
        item.setRegistered(true)
        #expect(item.isRegistered)
        item.setRegistered(false)
        #expect(!item.isRegistered)
    }

    @Test func reportsWhenApprovalIsRequired() {
        service.statusAfterRegister = .requiresApproval
        let item = LoginItem(service: service)
        item.setRegistered(true)
        #expect(item.requiresApproval)
        #expect(item.isRegistered)
    }

    @Test func failureKeepsTheRealStateAndNextSuccessClearsTheError() {
        service.fails = true
        service.statusAfterRegister = .notRegistered
        let item = LoginItem(service: service)
        item.setRegistered(true)
        #expect(!item.isRegistered)
        #expect(item.errorMessage != nil)

        service.fails = false
        service.statusAfterRegister = .enabled
        item.setRegistered(true)
        #expect(item.isRegistered)
        #expect(item.errorMessage == nil)
    }

    @Test func refreshReadsAChangeMadeInSystemSettings() {
        let item = LoginItem(service: service)
        service.status = .enabled
        item.refresh()
        #expect(item.isRegistered)
    }
}

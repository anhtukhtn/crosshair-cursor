import ServiceManagement

/// System operations that `LoginItem` needs. Tests replace the system service through this protocol.
protocol LoginItemService {
    var status: SMAppService.Status { get }
    func register() throws
    func unregister() throws
}

extension SMAppService: LoginItemService {}

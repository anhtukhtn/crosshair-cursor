import Foundation
import Testing
@testable import CrosshairCursor

struct ElectronAccessibilityTests {
    private let vsCode = URL(filePath: "/Applications/Visual Studio Code.app")

    @Test func appWithTheElectronFrameworkIsElectron() {
        let isElectron = ElectronAccessibility.isElectron(bundleURL: vsCode) {
            $0 == "/Applications/Visual Studio Code.app/Contents/Frameworks/Electron Framework.framework"
        }
        #expect(isElectron)
    }

    @Test func appWithoutTheElectronFrameworkIsNotElectron() {
        #expect(!ElectronAccessibility.isElectron(bundleURL: vsCode) { _ in false })
    }

    @Test func processWithoutABundleIsNotElectron() {
        #expect(!ElectronAccessibility.isElectron(bundleURL: nil) { _ in true })
    }

    @Test func installedVSCodeIsDetectedWhenPresent() {
        let installed = FileManager.default.fileExists(atPath: vsCode.path)
        #expect(ElectronAccessibility.isElectron(bundleURL: vsCode) == installed)
    }
}

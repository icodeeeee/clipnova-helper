import Foundation
import AppKit

@Observable
class PermissionManager {
    static let shared = PermissionManager()

    private(set) var isAccessibilityGranted: Bool = false

    private init() {
        checkPermissions()
    }

    @discardableResult
    func checkPermissions() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: false]
        let granted = AXIsProcessTrustedWithOptions(options as CFDictionary)
        isAccessibilityGranted = granted
        let bundleId = Bundle.main.bundleIdentifier ?? "nil"
        print("[PermissionManager] Accessibility granted: \(granted), pid: \(ProcessInfo.processInfo.processIdentifier), bundle: \(bundleId)")
        return granted
    }

    func requestPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        _ = AXIsProcessTrustedWithOptions(options as CFDictionary)
        _ = checkPermissions()
    }

    func openAccessibilitySettings() {
        let urlString = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        if let url = URL(string: urlString) {
            NSWorkspace.shared.open(url)
        }
    }
}

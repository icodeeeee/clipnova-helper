import Foundation
import AppKit

class PasteService {
    static let shared = PasteService()
    
    init() {
        // 监听来自 ClipNova 主应用的粘贴请求
        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(handlePasteRequest),
            name: NSNotification.Name("com.clipnova.pasteRequest"),
            object: nil
        )
        
        print("[PasteService] Started listening for paste requests")
    }
    
    @objc private func handlePasteRequest(_ notification: Notification) {
        print("[PasteService] Received paste request")
        
        guard PermissionManager.shared.isAccessibilityGranted else {
            print("[PasteService] Accessibility not granted, cannot paste")
            return
        }
        
        simulatePaste()
    }
    
    private func simulatePaste() {
        let source = CGEventSource(stateID: .combinedSessionState)
        let vKey: UInt16 = 9 // 'v' key
        
        guard let vDown = CGEvent(keyboardEventSource: source, virtualKey: vKey, keyDown: true),
              let vUp = CGEvent(keyboardEventSource: source, virtualKey: vKey, keyDown: false) else {
            print("[PasteService] Failed to create keyboard events")
            return
        }
        
        vDown.flags = .maskCommand
        vUp.flags = .maskCommand
        
        vDown.post(tap: .cgAnnotatedSessionEventTap)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
            vUp.post(tap: .cgAnnotatedSessionEventTap)
            print("[PasteService] Paste simulated successfully")
        }
    }
    
    deinit {
        DistributedNotificationCenter.default().removeObserver(self)
    }
}

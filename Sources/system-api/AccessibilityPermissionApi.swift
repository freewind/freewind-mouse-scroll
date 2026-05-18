@preconcurrency import ApplicationServices
import Foundation

struct AccessibilityPermissionApi {
    @MainActor
    func refreshPermission(prompt: Bool) -> Bool {
        let options = [
            kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: prompt,
        ] as CFDictionary

        return AXIsProcessTrustedWithOptions(options)
    }
}

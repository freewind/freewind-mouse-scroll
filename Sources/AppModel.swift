@preconcurrency import ApplicationServices
import Foundation
import Observation

@MainActor
@Observable
final class AppModel {
    var isReversed = true
    var hasAccessibilityPermission = false
    var isRunning = false

    private let scrollSystem = ScrollReverseSystem()

    var statusText: String {
        if isReversed, hasAccessibilityPermission, isRunning {
            return "当前状态：已反转"
        }
        if isReversed, !hasAccessibilityPermission {
            return "当前状态：等待辅助功能权限"
        }
        if isReversed {
            return "当前状态：监听创建失败"
        }
        return "当前状态：未反转"
    }

    var hintText: String {
        if isReversed, !hasAccessibilityPermission {
            return "请到 系统设置 > 隐私与安全性 > 辅助功能 允许本应用。"
        }
        if isReversed, !isRunning {
            return "已获权限，但系统滚轮监听没挂上。"
        }
        return "关闭窗口后，反转立即失效。"
    }

    func launch() {
        sync(prompt: true)
    }

    func setReversed(_ isReversed: Bool) {
        self.isReversed = isReversed
        sync(prompt: isReversed)
    }

    func refreshPermission() {
        sync(prompt: false)
    }

    func tearDown() {
        scrollSystem.tearDown()
        isRunning = false
    }

    private func sync(prompt: Bool) {
        hasAccessibilityPermission = refreshAccessibilityPermission(prompt: prompt)
        isRunning = scrollSystem.setEnabled(isReversed && hasAccessibilityPermission)
    }

    private func refreshAccessibilityPermission(prompt: Bool) -> Bool {
        let options = [
            kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: prompt,
        ] as CFDictionary

        return AXIsProcessTrustedWithOptions(options)
    }
}

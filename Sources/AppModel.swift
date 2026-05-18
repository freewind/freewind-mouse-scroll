@preconcurrency import ApplicationServices
import Foundation
import Observation
import ServiceManagement

@MainActor
@Observable
final class AppModel {
    var isReversed = true
    var hasAccessibilityPermission = false
    var isRunning = false
    var launchAtLoginEnabled = false
    var launchAtLoginHint = ""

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
        return "退出 app 后，反转立即失效。关闭窗口不影响。"
    }

    func launch() {
        setLaunchAtLogin(true)
        sync(prompt: true)
    }

    func setReversed(_ isReversed: Bool) {
        self.isReversed = isReversed
        sync(prompt: isReversed)
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            launchAtLoginHint = "开机自启设置失败：\(error.localizedDescription)"
        }

        refreshLaunchAtLoginStatus()
    }

    func refreshPermission() {
        refreshLaunchAtLoginStatus()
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

    private func refreshLaunchAtLoginStatus() {
        switch SMAppService.mainApp.status {
        case .enabled:
            launchAtLoginEnabled = true
            launchAtLoginHint = "已设为开机自动启动。"
        case .requiresApproval:
            launchAtLoginEnabled = false
            launchAtLoginHint = "已提交自启申请，需到 系统设置 > 通用 > 登录项 里批准。"
        case .notFound:
            launchAtLoginEnabled = false
            launchAtLoginHint = "当前 app 位置不支持注册登录项。建议移到 Applications 后重开。"
        case .notRegistered:
            launchAtLoginEnabled = false
            launchAtLoginHint = "当前未设为开机自动启动。"
        @unknown default:
            launchAtLoginEnabled = false
            launchAtLoginHint = "开机自启状态未知。"
        }
    }

    private func refreshAccessibilityPermission(prompt: Bool) -> Bool {
        let options = [
            kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: prompt,
        ] as CFDictionary

        return AXIsProcessTrustedWithOptions(options)
    }
}

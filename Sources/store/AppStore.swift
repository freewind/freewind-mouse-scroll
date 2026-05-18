import Observation

@MainActor
@Observable
final class AppStore {
    var state = AppState()

    var isReversed: Bool {
        get { state.isReversed }
        set { state.isReversed = newValue }
    }

    var hasAccessibilityPermission: Bool {
        get { state.hasAccessibilityPermission }
        set { state.hasAccessibilityPermission = newValue }
    }

    var statusText: String {
        if isReversed, hasAccessibilityPermission {
            return "当前状态：已反转"
        }
        if isReversed {
            return "当前状态：等待辅助功能权限"
        }
        return "当前状态：未反转"
    }

    var hintText: String {
        guard isReversed, !hasAccessibilityPermission else {
            return "关闭窗口后，反转立即失效。"
        }
        return "请到 系统设置 > 隐私与安全性 > 辅助功能 允许本应用。"
    }
}

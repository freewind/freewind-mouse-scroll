import Foundation

@MainActor
final class AppHandler {
    private let store: AppStore
    private let permissionApi: AccessibilityPermissionApi
    private let scrollApi: ScrollReverseSystemApi

    init(
        store: AppStore,
        permissionApi: AccessibilityPermissionApi = .init(),
        scrollApi: ScrollReverseSystemApi = .init()
    ) {
        self.store = store
        self.permissionApi = permissionApi
        self.scrollApi = scrollApi
    }

    func launch() {
        syncReverseState(prompt: true)
    }

    func setReversed(_ isReversed: Bool) {
        store.isReversed = isReversed
        syncReverseState(prompt: isReversed)
    }

    func refreshPermission() {
        syncReverseState(prompt: false)
    }

    func tearDown() {
        scrollApi.tearDown()
    }

    private func syncReverseState(prompt: Bool) {
        let hasPermission = permissionApi.refreshPermission(prompt: prompt)
        store.hasAccessibilityPermission = hasPermission

        let shouldEnableReverse = store.isReversed && hasPermission
        scrollApi.setEnabled(shouldEnableReverse)
    }
}

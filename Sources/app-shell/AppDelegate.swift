import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let store = AppStore()
    private lazy var handler = AppHandler(store: store)
    private var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        handler.launch()
        createWindow()
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        handler.refreshPermission()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func applicationWillTerminate(_ notification: Notification) {
        handler.tearDown()
    }

    private func createWindow() {
        let rootView = ContentView(
            store: store,
            onToggleReverse: { [weak self] isReversed in
                self?.handler.setReversed(isReversed)
            }
        )

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 180),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )

        window.center()
        window.title = "freewind-mouse-scroll"
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: rootView)
        window.makeKeyAndOrderFront(nil)

        NSApp.activate(ignoringOtherApps: true)
        self.window = window
    }
}

import AppKit
import SwiftUI

/// A dedicated window makes Settings reliable for an accessory/menu-bar app.
@MainActor
final class SettingsWindowManager: ObservableObject {
    private var window: NSWindow?

    func show(viewModel: UsageViewModel) {
        if window == nil {
            let controller = NSHostingController(rootView: SettingsView(viewModel: viewModel))
            let newWindow = NSWindow(contentViewController: controller)
            newWindow.title = "Claude Bar Settings"
            newWindow.styleMask = [.titled, .closable, .miniaturizable]
            newWindow.setContentSize(NSSize(width: 470, height: 390))
            newWindow.isReleasedWhenClosed = false
            newWindow.center()
            window = newWindow
        }
        NSApplication.shared.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}

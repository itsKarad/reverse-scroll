import AppKit
import SwiftUI

@main
@MainActor
final class ReverseScroll: NSObject, NSApplicationDelegate {
    private let monitor = ScrollMonitor()
    private let login = LoginItem()
    private let popover = NSPopover()
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

    static func main() {
        let application = NSApplication.shared
        let delegate = ReverseScroll()
        application.delegate = delegate
        withExtendedLifetime(delegate) { application.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        if let button = item.button {
            button.image = NSImage(systemSymbolName: "arrow.up.arrow.down.circle",
                                   accessibilityDescription: "Reverse Scroll")
            button.toolTip = "Reverse Scroll"
            button.target = self
            button.action = #selector(togglePopover)
        }
        popover.behavior = .transient
        let settings = SettingsView(monitor: monitor, login: login)
        popover.contentViewController = NSHostingController(rootView: settings)
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(wokeUp), name: NSWorkspace.didWakeNotification, object: nil
        )
        monitor.refresh()

        let defaults = UserDefaults.standard
        if !defaults.bool(forKey: "didLaunch") {
            if login.status == .notRegistered { login.setEnabled(true) }
            defaults.set(true, forKey: "didLaunch")
            if monitor.status == .needsPermission {
                let prompt = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
                AXIsProcessTrustedWithOptions([prompt: true] as CFDictionary)
            } else {
                showPopover()
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        monitor.stop()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showPopover()
        return true
    }

    @objc private func wokeUp() {
        monitor.refresh()
    }

    @objc private func togglePopover() {
        if popover.isShown { popover.performClose(nil) } else { showPopover() }
    }

    private func showPopover() {
        guard let button = item.button else { return }
        monitor.refresh()
        login.refresh()
        if #available(macOS 14, *) {
            NSApp.activate()
        } else {
            NSApp.activate(ignoringOtherApps: true)
        }
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    }
}

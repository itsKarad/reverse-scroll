import AppKit

// Check the running app's event subscriptions without capturing or generating input.
func fail(_ message: String) -> Never {
    print(message)
    exit(1)
}

@main
struct LiveCheck {
    static func main() {
        let apps = NSRunningApplication.runningApplications(withBundleIdentifier: "local.karad.ReverseScroll")
        guard apps.count == 1, let app = apps.first else {
            fail("Expected one running copy of Reverse Scroll. Found \(apps.count).")
        }
        var count: UInt32 = 0
        guard CGGetEventTapList(0, nil, &count) == .success else {
            fail("Could not query the WindowServer. Run from a logged-in Mac desktop.")
        }
        var taps = Array(repeating: CGEventTapInformation(), count: Int(count))
        guard CGGetEventTapList(count, &taps, &count) == .success else {
            fail("Could not read the current event tap list.")
        }
        let filters = taps.prefix(Int(count)).filter { $0.tappingProcess == app.processIdentifier }
        guard !filters.isEmpty else {
            fail("No active Reverse Scroll filter. Check Accessibility in System Settings.")
        }
        guard hasOnlyScrollFilter(filters) else {
            fail("Unexpected filter type, count, state or event subscription.")
        }
        print("Verified one active session filter, subscribed only to scroll events.")
    }
}

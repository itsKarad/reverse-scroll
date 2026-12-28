import AppKit
import ApplicationServices

@MainActor
final class ScrollMonitor: ObservableObject {
    enum Status {
        case needsPermission, unavailable, running
    }

    @Published private(set) var status: Status = .needsPermission
    @Published var directions = ScrollDirections(defaults: .standard) {
        didSet { directions.save(to: .standard) }
    }

    private var tap: CFMachPort?
    private var retry: Timer?

    func refresh() {
        if !AXIsProcessTrusted() {
            stopTap()
            status = .needsPermission
        } else {
            status = enableTap() ? .running : .unavailable
        }
        if status == .running {
            retry?.invalidate()
            retry = nil
        } else if retry == nil {
            // Pick up a new Accessibility grant without restarting the app.
            retry = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated { self?.refresh() }
            }
            retry?.tolerance = 0.5
        }
    }

    func stop() {
        retry?.invalidate()
        retry = nil
        stopTap()
    }

    private func stopTap() {
        if let tap { CFMachPortInvalidate(tap) }
        tap = nil
    }

    private func enableTap() -> Bool {
        if let tap, CFMachPortIsValid(tap) {
            CGEvent.tapEnable(tap: tap, enable: true)
            return CGEvent.tapIsEnabled(tap: tap)
        }

        let mask = CGEventMask(1) << CGEventType.scrollWheel.rawValue
        guard let port = CGEvent.tapCreate(
            tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
            eventsOfInterest: mask, callback: { _, type, event, context in
                if let context {
                    // The run loop source below delivers exclusively on the main thread.
                    MainActor.assumeIsolated {
                        let monitor = Unmanaged<ScrollMonitor>.fromOpaque(context).takeUnretainedValue()
                        monitor.handle(type, event)
                    }
                }
                return Unmanaged.passUnretained(event)
            }, userInfo: Unmanaged.passUnretained(self).toOpaque()
        ), let source = CFMachPortCreateRunLoopSource(nil, port, 0) else { return false }

        tap = port
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        return CGEvent.tapIsEnabled(tap: port)
    }

    private func handle(_ type: CGEventType, _ event: CGEvent) {
        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            refresh()
        case .scrollWheel:
            guard let scroll = NSEvent(cgEvent: event) else { return }
            directions.apply(to: event, invertedBySystem: scroll.isDirectionInvertedFromDevice)
        default:
            break
        }
    }
}

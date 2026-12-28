import CoreGraphics
import Foundation

/// The physical motion that moves the viewport down a page.
enum Motion: String, CaseIterable {
    case down, up
}

struct ScrollDirections: Equatable {
    var mouse: Motion = .down
    var trackpad: Motion = .up

    init() {}

    init(defaults: UserDefaults) {
        mouse = defaults.string(forKey: "mouseMotion").flatMap(Motion.init) ?? .down
        trackpad = defaults.string(forKey: "trackpadMotion").flatMap(Motion.init) ?? .up
    }

    func save(to defaults: UserDefaults) {
        defaults.set(mouse.rawValue, forKey: "mouseMotion")
        defaults.set(trackpad.rawValue, forKey: "trackpadMotion")
    }

    func apply(to event: CGEvent, invertedBySystem: Bool) {
        guard event.type == .scrollWheel else { return }

        // Smooth wheels can report pixels too. Gesture phases distinguish a
        // two-finger swipe, including the momentum after the fingers lift.
        let isGesture = event.getIntegerValueField(.scrollWheelEventScrollPhase) != 0
            || event.getIntegerValueField(.scrollWheelEventMomentumPhase) != 0
        let motion = isGesture ? trackpad : mouse
        guard (motion == .up) != invertedBySystem else { return }

        // Writing the line delta recalculates both finer deltas. Read all
        // three first, then restore their original precision and speed.
        let lines = event.getIntegerValueField(.scrollWheelEventDeltaAxis1)
        let fixed = event.getIntegerValueField(.scrollWheelEventFixedPtDeltaAxis1)
        let pixels = event.getIntegerValueField(.scrollWheelEventPointDeltaAxis1)
        event.setIntegerValueField(.scrollWheelEventDeltaAxis1, value: -lines)
        event.setIntegerValueField(.scrollWheelEventFixedPtDeltaAxis1, value: -fixed)
        event.setIntegerValueField(.scrollWheelEventPointDeltaAxis1, value: -pixels)
        for field: CGEventField in [.scrollWheelEventAcceleratedDeltaAxis1, .scrollWheelEventRawDeltaAxis1] {
            let delta = event.getDoubleValueField(field)
            if delta != 0 { event.setDoubleValueField(field, value: -delta) }
        }
    }
}

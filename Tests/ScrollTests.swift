import AppKit

@main
struct ScrollTests {
    static func main() {
        checkFilterScope()
        let suite = "ScrollTests." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        var directions = ScrollDirections(defaults: defaults)
        precondition(directions.mouse == .down && directions.trackpad == .up)

        for mouse in Motion.allCases {
            for trackpad in Motion.allCases {
                directions.mouse = mouse
                directions.trackpad = trackpad
                directions.save(to: defaults)
                precondition(ScrollDirections(defaults: defaults) == directions)
                for natural in [true, false] {
                    for amount: Int32 in [-42, -1, 0, 1, 42] {
                        check(directions, natural, amount, .line, motion: mouse)
                        check(directions, natural, amount, .pixel, motion: mouse)
                        check(directions, natural, amount, .pixel, phase: 2, motion: trackpad)
                        check(directions, natural, amount, .pixel, momentum: 2, motion: trackpad)
                    }
                }
            }
        }
        print("Passed 160 scroll cases and preference round trips.")
    }

    static func checkFilterScope() {
        var tap = CGEventTapInformation()
        tap.tapPoint = .cgSessionEventTap
        tap.options = .defaultTap
        tap.enabled = true
        tap.eventsOfInterest = 1 << CGEventType.scrollWheel.rawValue
        precondition(hasOnlyScrollFilter([tap]))
        precondition(!hasOnlyScrollFilter([]))
        precondition(!hasOnlyScrollFilter([tap, tap]))
        tap.enabled = false
        precondition(!hasOnlyScrollFilter([tap]))
        tap.enabled = true
        tap.eventsOfInterest |= 1 << CGEventType.keyDown.rawValue
        precondition(!hasOnlyScrollFilter([tap]))
        print("Passed filter scope checks.")
    }

    static func check(_ directions: ScrollDirections, _ natural: Bool, _ amount: Int32,
                      _ unit: CGScrollEventUnit, phase: Int64 = 0, momentum: Int64 = 0, motion: Motion) {
        // Simulate the same physical downward movement under both system settings.
        let event = CGEvent(scrollWheelEvent2Source: nil, units: unit, wheelCount: 2,
                            wheel1: natural ? -amount : amount, wheel2: 12, wheel3: 0)!
        event.setIntegerValueField(.scrollWheelEventScrollPhase, value: phase)
        event.setIntegerValueField(.scrollWheelEventMomentumPhase, value: momentum)
        event.setDoubleValueField(.scrollWheelEventRawDeltaAxis1, value: 1.25)
        event.setDoubleValueField(.scrollWheelEventAcceleratedDeltaAxis1, value: 3.75)
        let original = NSEvent(cgEvent: event)!
        let horizontal = original.scrollingDeltaX
        let fine = original.deltaY
        let multiplier: Double = motion == (natural ? .up : .down) ? 1 : -1
        directions.apply(to: event, invertedBySystem: natural)
        let result = NSEvent(cgEvent: event)!
        precondition(result.scrollingDeltaY == CGFloat(motion == .down ? amount : -amount))
        precondition(result.deltaY == fine * multiplier)
        precondition(result.scrollingDeltaX == horizontal)
        precondition(event.getIntegerValueField(.scrollWheelEventScrollPhase) == phase)
        precondition(event.getIntegerValueField(.scrollWheelEventMomentumPhase) == momentum)
        precondition(event.getDoubleValueField(.scrollWheelEventRawDeltaAxis1) == 1.25 * multiplier)
        precondition(event.getDoubleValueField(.scrollWheelEventAcceleratedDeltaAxis1) == 3.75 * multiplier)
    }
}

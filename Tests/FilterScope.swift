import CoreGraphics

func hasOnlyScrollFilter(_ filters: [CGEventTapInformation]) -> Bool {
    guard filters.count == 1, let tap = filters.first else { return false }
    return tap.enabled && tap.options == .defaultTap && tap.tapPoint == .cgSessionEventTap
        && tap.eventsOfInterest == CGEventMask(1) << CGEventType.scrollWheel.rawValue
}

import ApplicationServices
import CoreFoundation
import Foundation

final class ScrollReverseSystemApi {
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var isEnabled = false

    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled

        guard enabled else {
            disableTap()
            return
        }

        if let eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: true)
            return
        }

        createTapIfNeeded()
    }

    func tearDown() {
        disableTap()

        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
            self.runLoopSource = nil
        }

        if let eventTap {
            CFMachPortInvalidate(eventTap)
            self.eventTap = nil
        }
    }

    private func createTapIfNeeded() {
        guard eventTap == nil else {
            return
        }

        let mask = CGEventMask(1 << CGEventType.scrollWheel.rawValue)
        let callback: CGEventTapCallBack = { _, type, event, userInfo in
            guard let userInfo else {
                return Unmanaged.passUnretained(event)
            }

            let api = Unmanaged<ScrollReverseSystemApi>
                .fromOpaque(userInfo)
                .takeUnretainedValue()

            return api.handleEvent(type: type, event: event)
        }

        guard let tap = CGEvent.tapCreate(
            tap: .cghidEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: callback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            return
        }

        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        eventTap = tap
        runLoopSource = source
    }

    private func disableTap() {
        guard let eventTap else {
            return
        }

        CGEvent.tapEnable(tap: eventTap, enable: false)
    }

    private func handleEvent(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            if isEnabled, let eventTap {
                CGEvent.tapEnable(tap: eventTap, enable: true)
            }
            return Unmanaged.passUnretained(event)
        case .scrollWheel:
            guard isEnabled else {
                return Unmanaged.passUnretained(event)
            }

            reverse(field: .scrollWheelEventDeltaAxis1, in: event)
            reverse(field: .scrollWheelEventFixedPtDeltaAxis1, in: event)
            reverse(field: .scrollWheelEventPointDeltaAxis1, in: event)
            return Unmanaged.passUnretained(event)
        default:
            return Unmanaged.passUnretained(event)
        }
    }

    private func reverse(field: CGEventField, in event: CGEvent) {
        let value = event.getIntegerValueField(field)

        guard value != 0 else {
            return
        }

        event.setIntegerValueField(field, value: -value)
    }
}

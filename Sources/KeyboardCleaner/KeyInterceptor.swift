import CoreGraphics
import Foundation

class KeyInterceptor {
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var escPressedAt: Date?
    private var escTimer: Timer?

    private let escHoldDuration: TimeInterval = 5.0
    private let onEscHoldUpdate: (Double) -> Void
    private let onEscHoldComplete: () -> Void

    // Static reference for C callback
    private static var current: KeyInterceptor?

    init(onEscHoldUpdate: @escaping (Double) -> Void, onEscHoldComplete: @escaping () -> Void) {
        self.onEscHoldUpdate = onEscHoldUpdate
        self.onEscHoldComplete = onEscHoldComplete
    }

    func start() {
        KeyInterceptor.current = self

        // 14 = NSEvent.EventType.systemDefined.rawValue (not in CGEventType)
        let eventMask: CGEventMask = (1 << CGEventType.keyDown.rawValue)
            | (1 << CGEventType.keyUp.rawValue)
            | (1 << CGEventType.flagsChanged.rawValue)
            | (1 << 14)

        guard let tap = CGEvent.tapCreate(
            tap: .cgAnnotatedSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: eventMask,
            callback: KeyInterceptor.eventCallback,
            userInfo: nil
        ) else {
            return
        }

        eventTap = tap
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
    }

    func stop() {
        escTimer?.invalidate()
        escTimer = nil
        escPressedAt = nil

        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), source, .commonModes)
        }
        eventTap = nil
        runLoopSource = nil
        KeyInterceptor.current = nil
    }

    private func handleEscDown() {
        guard escPressedAt == nil else { return }
        escPressedAt = Date()

        escTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self, let pressedAt = self.escPressedAt else { return }
            let elapsed = Date().timeIntervalSince(pressedAt)
            let progress = min(elapsed / self.escHoldDuration, 1.0)
            self.onEscHoldUpdate(progress)

            if elapsed >= self.escHoldDuration {
                self.escTimer?.invalidate()
                self.escTimer = nil
                self.escPressedAt = nil
                self.onEscHoldComplete()
            }
        }
    }

    private func handleEscUp() {
        escTimer?.invalidate()
        escTimer = nil
        escPressedAt = nil
        onEscHoldUpdate(0)
    }

    // ESC keycode = 53
    private static let escKeyCode: Int64 = 53

    static let eventCallback: CGEventTapCallBack = { proxy, type, event, userInfo in
        // Re-enable if system disabled the tap
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let current = KeyInterceptor.current, let tap = current.eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return Unmanaged.passUnretained(event)
        }

        // Block systemDefined events (media keys, fn keys, brightness, etc.)
        // rawValue 14 = NSEvent.EventType.systemDefined
        if type.rawValue == 14 {
            return nil
        }

        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)

        if keyCode == escKeyCode {
            if type == .keyDown {
                KeyInterceptor.current?.handleEscDown()
            } else if type == .keyUp {
                KeyInterceptor.current?.handleEscUp()
            }
        }

        // Block all keyboard events (keyDown, keyUp, flagsChanged)
        return nil
    }
}

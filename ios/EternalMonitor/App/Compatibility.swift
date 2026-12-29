import SwiftUI
import UIKit

extension View {
    /// Keep initial delivery separate from changes. The 16.x API runs the
    /// previous closure, so its captured value is the pre-change value.
    @ViewBuilder
    func monitorChange<Value: Equatable>(of value: Value, initial: Bool = false,
                                         _ action: @escaping (Value, Value) -> Void) -> some View {
        if #available(iOS 17, *) {
            onChange(of: value, initial: initial, action)
        } else {
            onChange(of: value) { [value] newValue in action(value, newValue) }
                .onAppear { if initial { action(value, value) } }
        }
    }

    func monitorChange<Value: Equatable>(of value: Value, initial: Bool = false,
                                         _ action: @escaping () -> Void) -> some View {
        monitorChange(of: value, initial: initial) { _, _ in action() }
    }

    @ViewBuilder func flashScrollHint() -> some View {
        if #available(iOS 17, *) { scrollIndicatorsFlash(onAppear: true) } else { self }
    }
}

@MainActor
enum MonitorAccessibility {
    static func announce(_ text: String, quiet: Bool = false) {
        if #available(iOS 17, *) {
            var message = AttributedString(text)
            if quiet { message.accessibilitySpeechAnnouncementPriority = .low }
            AccessibilityNotification.Announcement(message).post()
        } else {
            UIAccessibility.post(notification: .announcement, argument: text)
        }
    }
}

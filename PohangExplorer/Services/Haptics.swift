import UIKit

/// 대화의 촉감. 설정에서 끌 수 있다.
@MainActor
enum Haptics {
    static var isEnabled: Bool {
        UserDefaults.standard.object(forKey: "haptics.enabled") as? Bool ?? true
    }

    private static let soft = UIImpactFeedbackGenerator(style: .soft)
    private static let light = UIImpactFeedbackGenerator(style: .light)
    private static let rigid = UIImpactFeedbackGenerator(style: .rigid)
    private static let heavy = UIImpactFeedbackGenerator(style: .heavy)
    private static let selection = UISelectionFeedbackGenerator()
    private static let notification = UINotificationFeedbackGenerator()
    private static var lastKeystroke = Date.distantPast

    /// 글자가 써질 때의 가벼운 톡톡. 너무 잦지 않게 45ms 간격을 둔다.
    static func keystroke() {
        guard isEnabled, Date().timeIntervalSince(lastKeystroke) > 0.045 else { return }
        lastKeystroke = Date()
        soft.impactOccurred(intensity: 0.45)
        soft.prepare()
    }

    static func send() {
        guard isEnabled else { return }
        rigid.impactOccurred(intensity: 0.6)
    }

    static func tap() {
        guard isEnabled else { return }
        selection.selectionChanged()
    }

    static func blink() {
        guard isEnabled else { return }
        heavy.impactOccurred(intensity: 0.9)
    }

    /// 메시지가 도착할 때. 카드와 시스템 알림은 조금 더 또렷하게.
    static func arrive(_ message: ChatMessage) {
        guard isEnabled else { return }
        switch message.content {
        case .card(.flicker), .card(.silk):
            notification.notificationOccurred(.success)
        case .card:
            light.impactOccurred(intensity: 0.7)
        case .text where message.speaker == .system:
            heavy.impactOccurred(intensity: 0.8)
        default:
            light.impactOccurred(intensity: 0.4)
        }
        soft.prepare()
    }
}

import UserNotifications

/// 호미곶 일출 한 시간 전 알림.
enum SunriseReminder {
    private static let identifier = "sunrise-reminder"

    @discardableResult
    static func schedule(for sunrise: Date) async -> Bool {
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return false }

        let fireDate = sunrise.addingTimeInterval(-60 * 60)
        guard fireDate > Date() else { return false }

        let content = UNMutableNotificationContent()
        content.title = "일관"
        content.body = "호미곶 일출까지 한 시간 남았어요. 흔적을 챙겨 오세요."
        content.sound = .default

        let components = SunClock.korea.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        do {
            try await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
            return true
        } catch {
            return false
        }
    }

    static func cancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}

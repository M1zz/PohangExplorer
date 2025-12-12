import Foundation
import UserNotifications

class QuestNotificationManager {
    static let shared = QuestNotificationManager()

    private init() {}

    // 알림 권한 요청
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("📢 [NOTIFICATION] 알림 권한 허용됨")
            } else if let error = error {
                print("❌ [NOTIFICATION] 알림 권한 오류: \(error.localizedDescription)")
            } else {
                print("⚠️ [NOTIFICATION] 알림 권한 거부됨")
            }
        }
    }

    // 미션 종료 알림 스케줄링
    func scheduleMissionEndNotification(missionName: String, endTime: Date) -> String {
        let content = UNMutableNotificationContent()
        content.title = "⏰ 미션 시간 종료!"
        content.body = "'\(missionName)' 미션의 제한 시간이 종료되었습니다!"
        content.sound = .default
        content.badge = 1

        // 시간 기반 트리거
        let timeInterval = endTime.timeIntervalSince(Date())
        guard timeInterval > 0 else {
            print("⚠️ [NOTIFICATION] 종료 시간이 이미 지났습니다")
            return ""
        }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: false)

        // 고유 식별자 생성
        let identifier = "mission_end_\(UUID().uuidString)"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ [NOTIFICATION] 알림 스케줄링 실패: \(error.localizedDescription)")
            } else {
                print("✅ [NOTIFICATION] 알림 스케줄링 성공: \(missionName)")
                print("📅 [NOTIFICATION] 종료 시간: \(endTime)")
            }
        }

        return identifier
    }

    // 미션 경고 알림 스케줄링 (종료 2분 전)
    func scheduleMissionWarningNotification(missionName: String, warningTime: Date) {
        let content = UNMutableNotificationContent()
        content.title = "⚠️ 미션 시간 경고"
        content.body = "'\(missionName)' 미션이 곧 종료됩니다! 서둘러주세요!"
        content.sound = .default

        let timeInterval = warningTime.timeIntervalSince(Date())
        guard timeInterval > 0 else { return }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: false)
        let identifier = "mission_warning_\(UUID().uuidString)"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ [NOTIFICATION] 경고 알림 스케줄링 실패: \(error.localizedDescription)")
            } else {
                print("✅ [NOTIFICATION] 경고 알림 스케줄링 성공")
            }
        }
    }

    // 알림 취소
    func cancelNotification(identifier: String) {
        guard !identifier.isEmpty else { return }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
        print("🗑️ [NOTIFICATION] 알림 취소: \(identifier)")
    }

    // 모든 알림 취소
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("🗑️ [NOTIFICATION] 모든 알림 취소")
    }

    // 예정된 알림 확인 (디버깅용)
    func checkPendingNotifications() {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            print("📋 [NOTIFICATION] 예정된 알림 개수: \(requests.count)")
            for request in requests {
                print("  - \(request.identifier): \(request.content.title)")
            }
        }
    }
}

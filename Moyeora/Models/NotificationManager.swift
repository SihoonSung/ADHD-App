import Foundation
import UserNotifications

// 로컬 알림: 확정된 모임의 D-3 / D-DAY 아침에 리마인드.
enum NotificationManager {

    static func requestAuthorization() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    /// 모임 확정 시 호출. 기존 알림을 지우고 D-3, D-DAY 오전 9시에 재등록.
    static func scheduleReminders(for meeting: Meeting) {
        guard let date = meeting.confirmedDate else { return }
        let center = UNUserNotificationCenter.current()
        cancel(meetingId: meeting.id)   // 중복 방지

        let cal = DateHelper.calendar
        let day = cal.startOfDay(for: date)

        // (식별자 접미사, 며칠 전, 문구)
        let plans: [(String, Int, String)] = [
            ("d3", 3, "\(meeting.emoji) \(meeting.title) 3일 전이에요!"),
            ("dday", 0, "\(meeting.emoji) 오늘 \(meeting.title) 날이에요 🎉"),
        ]

        for (suffix, before, body) in plans {
            guard let fireDay = cal.date(byAdding: .day, value: -before, to: day) else { continue }
            var comp = cal.dateComponents([.year, .month, .day], from: fireDay)
            comp.hour = 9
            // 과거 시점이면 등록 생략
            if let fire = cal.date(from: comp), fire < Date() { continue }

            let content = UNMutableNotificationContent()
            content.title = "모여라"
            content.body = body
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(dateMatching: comp, repeats: false)
            let req = UNNotificationRequest(
                identifier: identifier(meeting.id, suffix),
                content: content, trigger: trigger)
            center.add(req)
        }
    }

    static func cancel(meetingId: UUID) {
        let ids = ["d3", "dday"].map { identifier(meetingId, $0) }
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: ids)
    }

    private static func identifier(_ id: UUID, _ suffix: String) -> String {
        "meeting-\(id.uuidString)-\(suffix)"
    }
}

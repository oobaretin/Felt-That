import UserNotifications
import FeltThatCore

enum NotificationService {
    static func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    static func scheduleNewEventAlerts(matches: [ZoneEventMatch]) async {
        let center = UNUserNotificationCenter.current()
        for match in matches.prefix(5) {
            let content = UNMutableNotificationContent()
            content.title = "Earthquake near \(match.zone.name)"
            content.body = String(
                format: "M%.1f — %@",
                match.event.magnitude,
                match.event.place
            )
            content.sound = .default
            let request = UNNotificationRequest(
                identifier: "eq-\(match.event.id)-\(match.zone.id.uuidString)",
                content: content,
                trigger: nil
            )
            try? await center.add(request)
        }
    }
}
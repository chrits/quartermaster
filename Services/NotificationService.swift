import UserNotifications

actor NotificationService {
    static let shared = NotificationService()

    private init() {}

    func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            return false
        }
    }

    func scheduleExpiryNotification(
        for item: String,
        expiryDate: Date,
        reminderDays: [Int] = [30, 7]
    ) {
        let center = UNUserNotificationCenter.current()

        for days in reminderDays {
            guard let triggerDate = Calendar.current.date(
                byAdding: .day,
                value: -days,
                to: expiryDate
            ) else { continue }

            guard triggerDate > Date() else { continue }

            let content = UNMutableNotificationContent()
            content.title = "Quartermaster"
            content.body = "\(item) expires in \(days) days"
            content.sound = .default

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour],
                from: triggerDate
            )
            let trigger = UNCalendarNotificationTrigger(
                dateMatching: components,
                repeats: false
            )

            let identifier = "\(item)-\(days)days"
            let request = UNNotificationRequest(
                identifier: identifier,
                content: content,
                trigger: trigger
            )

            center.add(request)
        }
    }

    func scheduleServiceDueNotification(
        for item: String,
        serviceDate: Date,
        reminderDays: [Int] = [30, 7]
    ) {
        let center = UNUserNotificationCenter.current()

        for days in reminderDays {
            guard let triggerDate = Calendar.current.date(
                byAdding: .day,
                value: -days,
                to: serviceDate
            ) else { continue }

            guard triggerDate > Date() else { continue }

            let content = UNMutableNotificationContent()
            content.title = "Quartermaster"
            content.body = "\(item) service due in \(days) days"
            content.sound = .default

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour],
                from: triggerDate
            )
            let trigger = UNCalendarNotificationTrigger(
                dateMatching: components,
                repeats: false
            )

            let identifier = "service-\(item)-\(days)days"
            let request = UNNotificationRequest(
                identifier: identifier,
                content: content,
                trigger: trigger
            )

            center.add(request)
        }
    }

    func cancelNotifications(for item: String) {
        let identifiers = [30, 7].flatMap { days in
            ["\(item)-\(days)days", "service-\(item)-\(days)days"]
        }
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}

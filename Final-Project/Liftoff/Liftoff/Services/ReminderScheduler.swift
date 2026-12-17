import Foundation
import UserNotifications

/// Локальные уведомления «старт через 1 час».
final class ReminderScheduler {
    static let shared = ReminderScheduler()

    enum ScheduleResult {
        case scheduled
        case permissionDenied
        case tooLate
        case failed
    }

    private let center = UNUserNotificationCenter.current()

    // MARK: - Public

    /// Планирует уведомление. `completion` вызывается на главном потоке.
    func schedule(_ reminder: Reminder, for launch: Launch, completion: @escaping (ScheduleResult) -> Void) {
        let interval = reminder.fireDate(for: launch.net).timeIntervalSinceNow
        guard interval > 0 else {
            completion(.tooLate)
            return
        }

        center.requestAuthorization(options: [.alert, .sound]) { [weak self] granted, _ in
            guard let self = self else { return }
            guard granted else {
                DispatchQueue.main.async { completion(.permissionDenied) }
                return
            }
            let request = UNNotificationRequest(
                identifier: self.identifier(for: launch.id),
                content: self.makeContent(reminder: reminder, launch: launch),
                trigger: UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
            )
            self.center.add(request) { error in
                DispatchQueue.main.async { completion(error == nil ? .scheduled : .failed) }
            }
        }
    }

    func cancel(launchID: String) {
        center.removePendingNotificationRequests(withIdentifiers: [identifier(for: launchID)])
    }

    // MARK: - Private

    private func identifier(for launchID: String) -> String {
        "launch-reminder-\(launchID)"
    }

    private func makeContent(reminder: Reminder, launch: Launch) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = "🚀 \(launch.title)"
        let base = L10n.format("reminder.notification",
                               DateFormatter.launchDateTime.string(from: launch.net), launch.locationName)
        content.body = reminder.note.isEmpty ? base : "\(reminder.note)\n\(base)"
        content.sound = .default
        return content
    }
}

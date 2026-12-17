import Foundation

/// За сколько до старта прислать уведомление.
enum ReminderOffset: Int, Codable, CaseIterable {
    case fifteenMinutes = 15
    case oneHour = 60
    case oneDay = 1_440

    /// «За 1 час». Ключ в Localizable.strings строится из raw value: `reminder.offset.60`.
    var title: String {
        L10n.text("reminder.offset.\(rawValue)")
    }

    /// Короткая подпись для бейджа в списке избранного: «1 ч».
    var shortTitle: String {
        L10n.text("reminder.short.\(rawValue)")
    }

    var timeInterval: TimeInterval {
        TimeInterval(rawValue * 60)
    }
}

/// Напоминание о запуске. Создаётся на экране `ReminderViewController`
/// и возвращается на экран деталей через делегат.
struct Reminder: Codable, Hashable {
    let offset: ReminderOffset
    let note: String

    func fireDate(for launchDate: Date) -> Date {
        launchDate.addingTimeInterval(-offset.timeInterval)
    }
}

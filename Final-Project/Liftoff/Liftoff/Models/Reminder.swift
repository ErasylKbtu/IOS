import Foundation

/// За сколько до старта прислать уведомление.
enum ReminderOffset: Int, Codable, CaseIterable {
    case fifteenMinutes = 15
    case oneHour = 60
    case oneDay = 1_440

    var title: String {
        switch self {
        case .fifteenMinutes: return "За 15 мин"
        case .oneHour: return "За 1 час"
        case .oneDay: return "За 1 день"
        }
    }

    /// Короткая подпись для бейджа в списке избранного.
    var shortTitle: String {
        switch self {
        case .fifteenMinutes: return "15 мин"
        case .oneHour: return "1 ч"
        case .oneDay: return "1 д"
        }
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

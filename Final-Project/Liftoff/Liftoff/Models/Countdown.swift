import Foundation

/// Обратный отсчёт до старта, разложенный на дни, часы, минуты и секунды.
struct Countdown: Equatable {
    let days: Int
    let hours: Int
    let minutes: Int
    let seconds: Int

    /// Возвращает `nil`, если момент уже наступил.
    init?(from now: Date, to target: Date) {
        let total = Int(target.timeIntervalSince(now))
        guard total > 0 else { return nil }
        days = total / 86_400
        hours = total % 86_400 / 3_600
        minutes = total % 3_600 / 60
        seconds = total % 60
    }

    // MARK: - Formatting

    var daysText: String { String(format: "%02d", days) }
    var hoursText: String { String(format: "%02d", hours) }
    var minutesText: String { String(format: "%02d", minutes) }
    var secondsText: String { String(format: "%02d", seconds) }
}

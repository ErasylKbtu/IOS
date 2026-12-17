import Foundation

/// Насколько точно известно время старта. Raw value — это `net_precision.id` из API.
enum TimePrecision: Int, Codable {
    case second = 0
    case minute = 1
    case hour = 2
    case morning = 3
    case afternoon = 4
    case day = 5
    case week = 6
    case month = 7
    case quarter1 = 8
    case quarter2 = 9
    case quarter3 = 10
    case quarter4 = 11
    case firstHalf = 12
    case secondHalf = 13
    case year = 14
    case fiscalYear = 15
    case decade = 16

    // MARK: - Computed properties

    /// Секундный таймер имеет смысл только для точного времени.
    var allowsCountdown: Bool {
        switch self {
        case .second, .minute: return true
        default: return false
        }
    }

    /// Человекочитаемая дата с учётом точности: «5 дек, 19:48», «≈ 9 дек», «Декабрь 2026», «2027 · Q1».
    func describe(_ date: Date) -> String {
        let year = Calendar.current.component(.year, from: date)
        switch self {
        case .second, .minute:
            return DateFormatter.launchDateTime.string(from: date)
        case .hour, .morning, .afternoon:
            return "≈ " + DateFormatter.launchDateTime.string(from: date)
        case .day:
            return DateFormatter.launchDay.string(from: date)
        case .week:
            return "Неделя " + DateFormatter.launchDay.string(from: date)
        case .month:
            return DateFormatter.launchMonth.string(from: date).capitalized
        case .quarter1: return "\(year) · Q1"
        case .quarter2: return "\(year) · Q2"
        case .quarter3: return "\(year) · Q3"
        case .quarter4: return "\(year) · Q4"
        case .firstHalf: return "\(year) · 1-е полугодие"
        case .secondHalf: return "\(year) · 2-е полугодие"
        case .year, .fiscalYear: return "\(year) год"
        case .decade: return "\(year / 10 * 10)-е"
        }
    }
}

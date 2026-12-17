import Foundation

// Форматтеры дорогие в создании, поэтому создаются один раз.

extension DateFormatter {
    /// «5 дек, 19:48»
    static let launchDateTime: DateFormatter = makeFormatter("d MMM, HH:mm")
    /// «9 декабря»
    static let launchDay: DateFormatter = makeFormatter("d MMMM")
    /// «декабрь 2026»
    static let launchMonth: DateFormatter = makeFormatter("LLLL yyyy")
    /// «5 декабря 2026, 19:48»
    static let launchFull: DateFormatter = makeFormatter("d MMMM yyyy, HH:mm")
    /// «11 мая 2018». В UTC — как и `apiDay`, иначе в Америке дата съедет на день назад.
    static let rocketDay: DateFormatter = {
        let formatter = makeFormatter("d MMMM yyyy")
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter
    }()

    /// Разбирает даты без времени из API: «2018-05-11».
    static let apiDay: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private static func makeFormatter(_ format: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.timeZone = .current
        formatter.dateFormat = format
        return formatter
    }
}

extension NumberFormatter {
    /// «22 800», «3,65», «99,8» — русские разделители, до двух знаков после запятой.
    static let rocket: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        return formatter
    }()
}

extension RelativeDateTimeFormatter {
    /// «через 2 часа», «5 минут назад»
    static let launch: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.unitsStyle = .full
        return formatter
    }()
}

extension Date {
    private static let isoFormatter = ISO8601DateFormatter()
    private static let isoFractionalFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    /// Разбирает даты Launch Library 2: «2026-12-05T19:48:00Z» и с долями секунды.
    init?(launchLibraryString string: String) {
        guard let date = Date.isoFormatter.date(from: string)
                ?? Date.isoFractionalFormatter.date(from: string) else {
            return nil
        }
        self = date
    }
}

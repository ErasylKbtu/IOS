import Foundation

// Форматтеры дорогие в создании, поэтому создаются один раз — отдельно для каждого языка
// интерфейса. Формат берётся из шаблона, и каждый язык расставляет день, месяц и время по-своему:
// «11 дек., 14:00», «Dec 11, 14:00», «11 жел. 14:00».

extension DateFormatter {
    /// «5 дек., 19:48»
    static var launchDateTime: DateFormatter { localized("dMMMHHmm") }
    /// «9 декабря»
    static var launchDay: DateFormatter { localized("dMMMM") }
    /// «декабрь 2026»
    static var launchMonth: DateFormatter { localized("LLLLyyyy") }
    /// «5 декабря 2026 г., 19:48»
    static var launchFull: DateFormatter { localized("dMMMMyyyyHHmm") }
    /// «11 мая 2018 г.». В UTC — как и `apiDay`, иначе в Америке дата съедет на день назад.
    static var rocketDay: DateFormatter { localized("dMMMMyyyy", timeZone: TimeZone(identifier: "UTC")) }

    /// Разбирает даты без времени из API: «2018-05-11».
    static let apiDay: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private static var cache: [String: DateFormatter] = [:]

    private static func localized(_ template: String, timeZone: TimeZone? = nil) -> DateFormatter {
        let language = AppLanguage.current
        let key = "\(language.rawValue)|\(template)|\(timeZone?.identifier ?? "local")"
        if let formatter = cache[key] {
            return formatter
        }
        let formatter = DateFormatter()
        formatter.locale = language.locale
        formatter.timeZone = timeZone ?? .current
        formatter.setLocalizedDateFormatFromTemplate(template)
        cache[key] = formatter
        return formatter
    }
}

extension NumberFormatter {
    private static var rocketCache: [AppLanguage: NumberFormatter] = [:]

    /// «22 800», «3,65», «99,8» — разделители по языку, до двух знаков после запятой.
    static var rocket: NumberFormatter {
        let language = AppLanguage.current
        if let formatter = rocketCache[language] {
            return formatter
        }
        let formatter = NumberFormatter()
        formatter.locale = language.locale
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        rocketCache[language] = formatter
        return formatter
    }
}

extension RelativeDateTimeFormatter {
    private static var launchCache: [AppLanguage: RelativeDateTimeFormatter] = [:]

    /// «через 2 часа», «in 2 hours», «2 сағаттан кейін»
    static var launch: RelativeDateTimeFormatter {
        let language = AppLanguage.current
        if let formatter = launchCache[language] {
            return formatter
        }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = language.locale
        formatter.unitsStyle = .full
        launchCache[language] = formatter
        return formatter
    }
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

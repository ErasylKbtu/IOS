import Foundation

/// Какую ленту показывать. Индекс в `UISegmentedControl` совпадает с raw value.
enum LaunchFeed: Int, CaseIterable {
    case upcoming = 0
    /// В полёте и стартовавшие за последние сутки.
    case now = 1
    case past = 2

    /// Сколько времени после старта запуск остаётся во вкладке «Сейчас».
    static let recentInterval: TimeInterval = 24 * 60 * 60
    /// Шаг округления времени в запросе: 10 минут, как и кеш `NetworkClient`.
    private static let roundingStep: TimeInterval = 10 * 60
    private static let apiDateFormatter = ISO8601DateFormatter()

    /// Путь эндпоинта Launch Library 2.
    var path: String {
        switch self {
        case .upcoming: return "launches/upcoming/"
        case .now: return "launches/"
        case .past: return "launches/previous/"
        }
    }

    /// Границы лент считаем от текущего времени, округлённого вниз до 10 минут:
    /// так адрес запроса 10 минут не меняется и повторный запрос берётся из кеша.
    func queryItems(at date: Date = Date()) -> [URLQueryItem] {
        let step = Self.roundingStep
        let rounded = Date(timeIntervalSince1970: (date.timeIntervalSince1970 / step).rounded(.down) * step)
        let dayAgo = Self.apiDateFormatter.string(from: rounded.addingTimeInterval(-Self.recentInterval))
        switch self {
        case .upcoming:
            // Без этого параметра API ещё сутки держит здесь запуски, которые уже стартовали.
            return [URLQueryItem(name: "hide_recent_previous", value: "true")]
        case .now:
            let until = Self.apiDateFormatter.string(from: rounded.addingTimeInterval(step))
            return [URLQueryItem(name: "net__gte", value: dayAgo),
                    URLQueryItem(name: "net__lte", value: until),
                    URLQueryItem(name: "ordering", value: "-net")]
        case .past:
            // Последние сутки уже показаны во вкладке «Сейчас».
            return [URLQueryItem(name: "net__lt", value: dayAgo)]
        }
    }

    var emptyTitle: String {
        switch self {
        case .upcoming: return L10n.text("feed.empty.upcoming")
        case .now: return L10n.text("feed.empty.now")
        case .past: return L10n.text("feed.empty.past")
        }
    }
}

/// Фильтр по статусу. Индекс в `UISegmentedControl` совпадает с raw value.
enum StatusFilter: Int, CaseIterable {
    case all = 0
    case go
    case notConfirmed
    case success
    case failure

    var title: String {
        switch self {
        case .all: return L10n.text("filter.status.all")
        case .go: return LaunchStatus.go.title
        case .notConfirmed: return LaunchStatus.toBeDetermined.title
        case .success: return LaunchStatus.success.title
        case .failure: return LaunchStatus.failure.title
        }
    }

    /// Значение параметра `status__ids` (через запятую).
    var statusIDs: String? {
        switch self {
        case .all: return nil
        case .go: return "\(LaunchStatus.go.rawValue)"
        case .notConfirmed: return "\(LaunchStatus.toBeDetermined.rawValue),\(LaunchStatus.toBeConfirmed.rawValue)"
        case .success: return "\(LaunchStatus.success.rawValue),\(LaunchStatus.payloadDeployed.rawValue)"
        case .failure: return "\(LaunchStatus.failure.rawValue),\(LaunchStatus.partialFailure.rawValue)"
        }
    }
}

/// Параметры фильтра, которые экран фильтров возвращает списку через замыкание.
struct LaunchFilter: Equatable {
    var searchText = ""
    var agency: Agency?
    var status: StatusFilter = .all

    static let empty = LaunchFilter()

    // MARK: - Computed properties

    var trimmedSearchText: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Сколько условий включено — показываем в бейдже кнопки фильтра.
    var activeCount: Int {
        var count = 0
        if !trimmedSearchText.isEmpty { count += 1 }
        if agency != nil { count += 1 }
        if status != .all { count += 1 }
        return count
    }

    var isActive: Bool {
        activeCount > 0
    }

    /// Параметры запроса к API.
    var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if !trimmedSearchText.isEmpty {
            items.append(URLQueryItem(name: "search", value: trimmedSearchText))
        }
        if let agency = agency {
            items.append(URLQueryItem(name: "lsp__id", value: "\(agency.rawValue)"))
        }
        if let ids = status.statusIDs {
            items.append(URLQueryItem(name: "status__ids", value: ids))
        }
        return items
    }
}

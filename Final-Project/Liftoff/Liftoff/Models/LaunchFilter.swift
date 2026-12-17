import Foundation

/// Какую ленту показывать.
enum LaunchFeed: Int, CaseIterable {
    case upcoming = 0
    case past = 1

    /// Путь эндпоинта Launch Library 2.
    var path: String {
        switch self {
        case .upcoming: return "launches/upcoming/"
        case .past: return "launches/previous/"
        }
    }

    var emptyTitle: String {
        switch self {
        case .upcoming: return "Нет ближайших запусков"
        case .past: return "Нет прошедших запусков"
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
        case .all: return "Все"
        case .go: return "Go"
        case .notConfirmed: return "TBD"
        case .success: return "Успех"
        case .failure: return "Авария"
        }
    }

    /// Значение параметра `status__ids` (через запятую).
    var statusIDs: String? {
        switch self {
        case .all: return nil
        case .go: return "\(LaunchStatus.go.rawValue)"
        case .notConfirmed: return "\(LaunchStatus.toBeDetermined.rawValue),\(LaunchStatus.toBeConfirmed.rawValue)"
        case .success: return "\(LaunchStatus.success.rawValue)"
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

import Foundation

/// Популярные агентства для фильтра. Raw value — `launch_service_provider.id` в API.
enum Agency: Int, CaseIterable, Codable {
    case spaceX = 121
    case roscosmos = 63
    case nasa = 44
    case rocketLab = 147
    case casc = 88

    var title: String {
        switch self {
        case .spaceX: return "SpaceX"
        case .roscosmos: return L10n.text("agency.roscosmos")
        case .nasa: return "NASA"
        case .rocketLab: return "Rocket Lab"
        case .casc: return L10n.text("agency.casc")
        }
    }

    /// Имя для хранения: длинные названия заменяем аббревиатурой.
    static func shortName(name: String, abbreviation: String?) -> String {
        if name.count > 22, let abbreviation = abbreviation, !abbreviation.isEmpty {
            return abbreviation
        }
        return name
    }

    /// Имя на экране: известные агентства — на языке интерфейса, остальные — как в API.
    static func displayName(id: Int?, name: String) -> String {
        if let id = id, let agency = Agency(rawValue: id) {
            return agency.title
        }
        return name.isEmpty ? L10n.text("agency.unknown") : name
    }
}

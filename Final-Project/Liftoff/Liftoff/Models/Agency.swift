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
        case .roscosmos: return "Роскосмос"
        case .nasa: return "NASA"
        case .rocketLab: return "Rocket Lab"
        case .casc: return "CASC (Китай)"
        }
    }

    /// Короткое имя агентства для карточки: известные — по-русски, длинные — аббревиатурой.
    static func displayName(id: Int, name: String, abbreviation: String?) -> String {
        if let agency = Agency(rawValue: id) {
            return agency.title
        }
        if name.count > 22, let abbreviation = abbreviation, !abbreviation.isEmpty {
            return abbreviation
        }
        return name
    }
}

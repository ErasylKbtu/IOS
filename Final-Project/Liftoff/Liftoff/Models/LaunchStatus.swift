import UIKit

/// Статус запуска. Raw value — это `status.id` из Launch Library 2.
enum LaunchStatus: Int, Codable {
    case go = 1
    case toBeDetermined = 2
    case success = 3
    case failure = 4
    case hold = 5
    case inFlight = 6
    case partialFailure = 7
    case toBeConfirmed = 8

    // MARK: - Presentation

    var title: String {
        switch self {
        case .go: return "Go"
        case .toBeDetermined: return "TBD"
        case .toBeConfirmed: return "TBC"
        case .success: return "Успех"
        case .failure: return "Авария"
        case .partialFailure: return "Частично"
        case .hold: return "Пауза"
        case .inFlight: return "В полёте"
        }
    }

    var color: UIColor {
        switch self {
        case .go, .inFlight: return .systemGreen
        case .toBeDetermined, .toBeConfirmed, .hold: return .systemOrange
        case .success: return .systemBlue
        case .failure, .partialFailure: return .systemRed
        }
    }

    /// Дата подтверждена официально — можно показывать точный таймер.
    var isConfirmed: Bool {
        self == .go || self == .inFlight
    }
}

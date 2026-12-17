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
    /// Полезная нагрузка отделилась от ракеты. API ставит этот статус вместо «Success»,
    /// пока миссию окончательно не подтвердили.
    case payloadDeployed = 9

    // MARK: - Presentation

    var title: String {
        switch self {
        case .go: return L10n.text("status.go")
        case .toBeDetermined: return L10n.text("status.tbd")
        case .toBeConfirmed: return L10n.text("status.tbc")
        case .success: return L10n.text("status.success")
        case .failure: return L10n.text("status.failure")
        case .partialFailure: return L10n.text("status.partial")
        case .hold: return L10n.text("status.hold")
        case .inFlight: return L10n.text("status.inFlight")
        case .payloadDeployed: return L10n.text("status.deployed")
        }
    }

    var color: UIColor {
        switch self {
        case .go, .inFlight: return .systemGreen
        case .toBeDetermined, .toBeConfirmed, .hold: return .systemOrange
        case .success, .payloadDeployed: return .systemBlue
        case .failure, .partialFailure: return .systemRed
        }
    }

    /// Дата подтверждена официально — можно показывать точный таймер.
    var isConfirmed: Bool {
        self == .go || self == .inFlight
    }
}

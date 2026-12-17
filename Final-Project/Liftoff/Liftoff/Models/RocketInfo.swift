import Foundation

/// Ракета (конфигурация носителя): размеры, грузоподъёмность, статистика полётов.
/// Приходит в том же ответе API (`rocket.configuration`), отдельный запрос не нужен.
struct RocketInfo: Codable, Hashable {
    let name: String
    let fullName: String
    let manufacturer: String?
    let description: String?
    let imageURL: URL?
    let wikiURL: URL?
    let lengthMeters: Double?
    let diameterMeters: Double?
    let launchMassTons: Double?
    let leoCapacityKg: Double?
    let gtoCapacityKg: Double?
    let thrustKN: Double?
    let launchCostUSD: Double?
    let maidenFlight: Date?
    let totalLaunches: Int
    let successfulLaunches: Int
    let attemptedLandings: Int
    let successfulLandings: Int
    let isReusable: Bool

    // MARK: - Computed properties

    /// «99,8 %» или «—», если ракета ещё не летала.
    var successRateText: String {
        guard totalLaunches > 0 else { return "—" }
        // Округляем до одного знака: 98,3 %.
        let rate = (Double(successfulLaunches) / Double(totalLaunches) * 1_000).rounded() / 10
        return (NumberFormatter.rocket.string(from: NSNumber(value: rate)) ?? "\(Int(rate))") + " %"
    }

    var landingsText: String {
        attemptedLandings > 0 ? "\(successfulLandings) из \(attemptedLandings)" : "—"
    }

    var lengthText: String { Self.format(lengthMeters, unit: "м") }
    var diameterText: String { Self.format(diameterMeters, unit: "м") }
    var launchMassText: String { Self.format(launchMassTons, unit: "т") }
    var leoCapacityText: String { Self.format(leoCapacityKg, unit: "кг") }
    var gtoCapacityText: String { Self.format(gtoCapacityKg, unit: "кг") }
    var thrustText: String { Self.format(thrustKN, unit: "кН") }

    /// «$52 млн»
    var launchCostText: String {
        guard let cost = launchCostUSD, cost > 0 else { return "—" }
        return "$" + Self.format(cost / 1_000_000, unit: "млн")
    }

    var maidenFlightText: String {
        maidenFlight.map { DateFormatter.rocketDay.string(from: $0) } ?? "—"
    }

    var reusableText: String {
        isReusable ? "Да ♻︎" : "Нет"
    }

    // MARK: - Helpers

    /// «22 800 кг», «3,65 м» или «—», если значения нет.
    private static func format(_ value: Double?, unit: String) -> String {
        guard let value = value, value > 0,
              let number = NumberFormatter.rocket.string(from: NSNumber(value: value)) else {
            return "—"
        }
        return "\(number) \(unit)"
    }
}

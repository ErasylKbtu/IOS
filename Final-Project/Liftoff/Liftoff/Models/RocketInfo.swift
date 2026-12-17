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
        return L10n.format("rocket.rate", Self.number(rate) ?? "\(Int(rate))")
    }

    /// «639 из 644»
    var landingsText: String {
        guard attemptedLandings > 0 else { return "—" }
        return L10n.format("rocket.landings", "\(successfulLandings)", "\(attemptedLandings)")
    }

    var lengthText: String { Self.format(lengthMeters, unitKey: "unit.m") }
    var diameterText: String { Self.format(diameterMeters, unitKey: "unit.m") }
    var launchMassText: String { Self.format(launchMassTons, unitKey: "unit.t") }
    var leoCapacityText: String { Self.format(leoCapacityKg, unitKey: "unit.kg") }
    var gtoCapacityText: String { Self.format(gtoCapacityKg, unitKey: "unit.kg") }
    var thrustText: String { Self.format(thrustKN, unitKey: "unit.kN") }

    /// «$52 млн» / «$52M»
    var launchCostText: String {
        guard let cost = launchCostUSD, cost > 0, let millions = Self.number(cost / 1_000_000) else { return "—" }
        return L10n.format("rocket.cost", millions)
    }

    var maidenFlightText: String {
        maidenFlight.map { DateFormatter.rocketDay.string(from: $0) } ?? "—"
    }

    var reusableText: String {
        L10n.text(isReusable ? "common.yesReusable" : "common.no")
    }

    // MARK: - Helpers

    /// «22 800 кг», «3,65 м» или «—», если значения нет.
    private static func format(_ value: Double?, unitKey: String) -> String {
        guard let value = value, value > 0, let number = number(value) else {
            return "—"
        }
        return "\(number) \(L10n.text(unitKey))"
    }

    /// Разделители чисел — по языку интерфейса: «22 800» и «3,65» или «22,800» и «3.65».
    private static func number(_ value: Double) -> String? {
        NumberFormatter.rocket.string(from: NSNumber(value: value))
    }
}

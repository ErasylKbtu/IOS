import Foundation

/// Миссия полёта: цель, орбита, заказчик, первая ступень и хронология старта.
/// Собирается из того же ответа API, что и `Launch`.
struct MissionInfo: Codable, Hashable {
    let name: String
    let type: String?
    let description: String?
    let orbitName: String?
    let orbitAbbreviation: String?
    let customers: [String]
    let programs: [String]
    let patchURL: URL?
    let booster: BoosterInfo?
    let timeline: [TimelineEvent]

    // MARK: - Computed properties

    /// Тип миссии на языке интерфейса: «Связь», «Байланыс»… Нет перевода — как в API.
    var typeText: String {
        guard let type = type, type != "Unknown" else { return L10n.text("mission.typeUnknown") }
        return L10n.lookup("missionType.\(type)") ?? type
    }

    /// «Низкая околоземная (LEO)» или английское название, если перевода нет.
    var orbitText: String {
        guard let abbreviation = orbitAbbreviation, abbreviation != "N/A" else {
            return orbitName == "Unknown" ? "—" : (orbitName ?? "—")
        }
        let name = L10n.lookup("orbit.\(abbreviation)") ?? orbitName ?? abbreviation
        return "\(name) (\(abbreviation))"
    }

    var customersText: String {
        customers.isEmpty ? "—" : customers.joined(separator: ", ")
    }

    var programsText: String {
        programs.isEmpty ? "—" : programs.joined(separator: ", ")
    }

    /// События по порядку: от T−38 мин до выхода на орбиту.
    var sortedTimeline: [TimelineEvent] {
        timeline.sorted { $0.offsetSeconds < $1.offsetSeconds }
    }
}

/// Первая ступень (бустер): у SpaceX — с номером и посадкой.
struct BoosterInfo: Codable, Hashable {
    let serialNumber: String?
    let flightNumber: Int?
    let isReused: Bool?
    let landingAttempt: Bool?
    let landingLocation: String?
    let landingType: String?

    var serialText: String { serialNumber ?? "—" }

    var flightText: String {
        flightNumber.map { L10n.format("booster.flight", "\($0)") } ?? "—"
    }

    var reusedText: String {
        switch isReused {
        case .some(true): return L10n.text("common.yesReusable")
        case .some(false): return L10n.text("booster.new")
        case .none: return "—"
        }
    }

    /// «Landing Zone 4 · на площадку» или «Не планируется».
    var landingText: String {
        guard landingAttempt == true else {
            return landingAttempt == false ? L10n.text("booster.landing.none") : "—"
        }
        let place = landingLocation ?? L10n.text("booster.landing.unknownPlace")
        switch landingType {
        case "RTLS", "ASDS", "Ocean":
            return L10n.format("booster.landing.\(landingType ?? "")", place)
        default:
            return place
        }
    }
}

/// Событие хронологии старта. Смещение относительно T-0 в секундах (до старта — отрицательное).
struct TimelineEvent: Codable, Hashable {
    let title: String
    let offsetSeconds: Int

    /// «T−00:38:00» / «T+00:02:30»
    var timeText: String {
        let sign = offsetSeconds < 0 ? "−" : "+"
        let total = abs(offsetSeconds)
        return String(format: "T\(sign)%02d:%02d:%02d", total / 3_600, total % 3_600 / 60, total % 60)
    }

    /// Хронология строками: «T−00:38:00   GO for Prop Load».
    /// `titles` — переведённые названия событий в том же порядке; без них берутся английские.
    static func lines(for events: [TimelineEvent], titles: [String]? = nil) -> String {
        let names = titles?.count == events.count ? titles ?? [] : events.map(\.title)
        return zip(events, names).map { "\($0.timeText)   \($1)" }.joined(separator: "\n")
    }

    /// Разбирает длительность ISO 8601 из API: «-PT38M», «PT2M30S», «-P1DT2H».
    static func seconds(fromISODuration string: String) -> Int? {
        var text = Substring(string)
        let isNegative = text.hasPrefix("-")
        if isNegative { text = text.dropFirst() }
        guard text.hasPrefix("P") else { return nil }

        var total = 0.0
        var number = ""
        var isTimePart = false
        for character in text.dropFirst() {
            if character.isNumber || character == "." {
                number.append(character)
                continue
            }
            if character == "T" {
                isTimePart = true
                continue
            }
            guard let value = Double(number) else { return nil }
            switch (character, isTimePart) {
            case ("D", false): total += value * 86_400
            case ("H", true): total += value * 3_600
            case ("M", true): total += value * 60
            case ("S", true): total += value
            default: return nil
            }
            number = ""
        }
        let seconds = Int(total.rounded())
        return isNegative ? -seconds : seconds
    }
}

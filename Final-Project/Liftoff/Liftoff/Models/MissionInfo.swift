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

    /// Тип миссии по-русски: «Связь», «Наука о Земле»…
    var typeText: String {
        guard let type = type, type != "Unknown" else { return "Не указан" }
        return Self.typeNames[type] ?? type
    }

    /// «Низкая околоземная (LEO)» или английское название, если перевода нет.
    var orbitText: String {
        guard let abbreviation = orbitAbbreviation, abbreviation != "N/A" else {
            return orbitName == "Unknown" ? "—" : (orbitName ?? "—")
        }
        let name = Self.orbitNames[abbreviation] ?? orbitName ?? abbreviation
        return "\(name) (\(abbreviation))"
    }

    var customersText: String {
        customers.isEmpty ? "—" : customers.joined(separator: ", ")
    }

    var programsText: String {
        programs.isEmpty ? "—" : programs.joined(separator: ", ")
    }

    /// Хронология строками: «T−00:38:00  GO for Prop Load».
    var timelineText: String? {
        guard !timeline.isEmpty else { return nil }
        return timeline
            .sorted { $0.offsetSeconds < $1.offsetSeconds }
            .map { "\($0.timeText)   \($0.title)" }
            .joined(separator: "\n")
    }

    // MARK: - Dictionaries

    private static let typeNames = [
        "Communications": "Связь",
        "Earth Science": "Наука о Земле",
        "Government/Top Secret": "Государственная / секретная",
        "Navigation": "Навигация",
        "Resupply": "Снабжение станции",
        "Human Exploration": "Пилотируемая",
        "Technology": "Технологии",
        "Test Flight": "Испытательный полёт",
        "Planetary Science": "Изучение планет",
        "Astrophysics": "Астрофизика",
        "Heliophysics": "Изучение Солнца",
        "Robotic Exploration": "Автоматическая исследовательская",
        "Dedicated Rideshare": "Попутный запуск",
        "Tourism": "Космический туризм"
    ]

    private static let orbitNames = [
        "LEO": "Низкая околоземная",
        "VLEO": "Очень низкая околоземная",
        "SSO": "Солнечно-синхронная",
        "PO": "Полярная",
        "MEO": "Средняя околоземная",
        "GTO": "Геопереходная",
        "GEO": "Геостационарная",
        "HEO": "Высокоэллиптическая",
        "TLI": "Траектория к Луне",
        "Sub": "Суборбитальная",
        "ES-L1": "Точка Лагранжа L1",
        "ES-L2": "Точка Лагранжа L2"
    ]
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
        flightNumber.map { "\($0)-й полёт" } ?? "—"
    }

    var reusedText: String {
        switch isReused {
        case .some(true): return "Да ♻︎"
        case .some(false): return "Новая ступень"
        case .none: return "—"
        }
    }

    /// «Landing Zone 4 · на площадку» или «Не планируется».
    var landingText: String {
        guard landingAttempt == true else {
            return landingAttempt == false ? "Не планируется" : "—"
        }
        let place = landingLocation ?? "Место не указано"
        switch landingType {
        case "RTLS": return "\(place) · на площадку"
        case "ASDS": return "\(place) · на баржу в океане"
        case "Ocean": return "\(place) · в океан"
        default: return place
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

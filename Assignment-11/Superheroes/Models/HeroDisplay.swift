import UIKit

// MARK: - Cleaning messy API values

/// Turns raw API strings into values that are safe to show.
/// nil, "", "-", "null"… become nil, and the UI shows "Unknown" instead.
enum Clean {
    private static let junkValues: Set<String> = ["", "-", "--", "null", "none", "n/a", "unknown"]

    static func text(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) else { return nil }
        return junkValues.contains(trimmed.lowercased()) ? nil : trimmed
    }

    /// Cleans a list such as aliases: drops "-" and empty entries.
    static func list(_ values: [String]?) -> [String] {
        (values ?? []).compactMap { text($0) }
    }

    /// Height and weight: "0 cm", "0 kg", "- lb" and "-" all mean "unknown".
    static func measurement(_ value: String?) -> String? {
        guard let cleaned = text(value) else { return nil }
        let digits = cleaned.filter { $0.isNumber }
        guard digits.contains(where: { $0 != "0" }) else { return nil }
        return cleaned
    }

    /// Safe array access: returns nil instead of crashing on a short array.
    static func element(_ values: [String]?, at index: Int) -> String? {
        guard let values = values, values.indices.contains(index) else { return nil }
        return values[index]
    }
}

// MARK: - Gender

enum Gender {
    case male, female, unknown

    init(rawValue: String?) {
        switch Clean.text(rawValue)?.lowercased() {
        case "male": self = .male
        case "female": self = .female
        default: self = .unknown
        }
    }

    var title: String {
        switch self {
        case .male: return "Male"
        case .female: return "Female"
        case .unknown: return "Unknown"
        }
    }

    var color: UIColor {
        switch self {
        case .male: return .systemBlue
        case .female: return .systemPink
        case .unknown: return .systemGray
        }
    }

    /// The first symbol that exists on the running iOS version is used.
    var symbolNames: [String] {
        switch self {
        case .male: return ["figure.stand", "person.fill"]
        case .female: return ["figure.stand.dress", "person.fill"]
        case .unknown: return ["questionmark", "questionmark.circle"]
        }
    }
}

// MARK: - Alignment

enum HeroAlignment {
    case good, bad, neutral, unknown

    init(rawValue: String?) {
        switch Clean.text(rawValue)?.lowercased() {
        case "good": self = .good
        case "bad": self = .bad
        case "neutral": self = .neutral
        default: self = .unknown
        }
    }

    var title: String {
        switch self {
        case .good: return "Hero"
        case .bad: return "Villain"
        case .neutral: return "Neutral"
        case .unknown: return "Unknown"
        }
    }

    var color: UIColor {
        switch self {
        case .good: return .systemGreen
        case .bad: return .systemRed
        case .neutral: return .systemOrange
        case .unknown: return .systemGray
        }
    }

    var symbolNames: [String] {
        switch self {
        case .good: return ["checkmark.shield.fill", "checkmark.circle.fill"]
        case .bad: return ["flame.fill"]
        case .neutral: return ["circle.lefthalf.filled", "circle.fill"]
        case .unknown: return ["questionmark.circle.fill"]
        }
    }
}

// MARK: - Powerstats for display

struct StatItem {
    let title: String
    let value: Int?
    let symbolNames: [String]
    let color: UIColor

    /// Value clamped to 0…1 for progress bars and rings.
    var progress: CGFloat {
        CGFloat(min(max(value ?? 0, 0), 100)) / 100
    }

    static func rank(for value: Int) -> String {
        switch value {
        case 90...: return "Legendary"
        case 70..<90: return "Strong"
        case 40..<70: return "Average"
        default: return "Weak"
        }
    }

    static func items(for stats: Powerstats?) -> [StatItem] {
        [
            StatItem(title: "Intelligence", value: stats?.intelligence,
                     symbolNames: ["brain.head.profile", "lightbulb.fill"], color: .systemPurple),
            StatItem(title: "Strength", value: stats?.strength,
                     symbolNames: ["dumbbell.fill", "hand.raised.fill"], color: .systemRed),
            StatItem(title: "Speed", value: stats?.speed,
                     symbolNames: ["hare.fill", "speedometer"], color: .systemTeal),
            StatItem(title: "Durability", value: stats?.durability,
                     symbolNames: ["shield.fill"], color: .systemGreen),
            StatItem(title: "Power", value: stats?.power,
                     symbolNames: ["bolt.fill"], color: .systemOrange),
            StatItem(title: "Combat", value: stats?.combat,
                     symbolNames: ["figure.boxing", "flame.fill"], color: .systemPink)
        ]
    }
}

// MARK: - Colour names (eyes / hair)

enum ColorName {
    private static let table: [(String, UIColor)] = [
        ("strawberry", UIColor(red: 0.95, green: 0.60, blue: 0.45, alpha: 1)),
        ("blond", UIColor(red: 0.97, green: 0.85, blue: 0.52, alpha: 1)),
        ("auburn", UIColor(red: 0.62, green: 0.18, blue: 0.14, alpha: 1)),
        ("hazel", UIColor(red: 0.55, green: 0.44, blue: 0.24, alpha: 1)),
        ("amber", UIColor(red: 1.00, green: 0.75, blue: 0.00, alpha: 1)),
        ("gold", UIColor(red: 0.85, green: 0.65, blue: 0.13, alpha: 1)),
        ("silver", .systemGray3),
        ("grey", .systemGray),
        ("gray", .systemGray),
        ("blue", .systemBlue),
        ("green", .systemGreen),
        ("brown", .brown),
        ("black", UIColor(white: 0.12, alpha: 1)),
        ("white", UIColor(white: 0.97, alpha: 1)),
        ("red", .systemRed),
        ("yellow", .systemYellow),
        ("purple", .systemPurple),
        ("violet", .systemPurple),
        ("indigo", .systemIndigo),
        ("orange", .systemOrange),
        ("pink", .systemPink),
        ("magenta", .magenta)
    ]

    /// "Strawberry Blond" → a warm blond colour, "No Hair" / "-" → nil.
    static func color(for name: String?) -> UIColor? {
        guard let name = Clean.text(name)?.lowercased(), !name.contains("no hair"), name != "bald" else {
            return nil
        }
        return table.first { name.contains($0.0) }?.1
    }
}

// MARK: - Hero helpers used by the UI

extension Hero {
    var gender: Gender { Gender(rawValue: appearance?.gender) }

    var alignment: HeroAlignment { HeroAlignment(rawValue: biography?.alignment) }

    /// Large image first (480×640), medium as a fallback.
    var imageURL: URL? {
        guard let path = Clean.text(images?.lg) ?? Clean.text(images?.md) else { return nil }
        return URL(string: path)
    }

    /// "Richard Milhouse Jones · Marvel Comics"
    var subtitle: String? {
        let parts = [Clean.text(biography?.fullName), Clean.text(biography?.publisher)].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}

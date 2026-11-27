import Foundation

// Codable models for https://cdn.jsdelivr.net/gh/akabab/superhero-api@0.3.0/api/all.json
// Every nested value is optional, because the real data contains null, "-" and empty values.
// Fields that the app does not show (connections, alterEgos, …) are simply left out.

struct Hero: Codable {
    let id: Int
    let name: String
    let slug: String?
    let powerstats: Powerstats?
    let appearance: Appearance?
    let biography: Biography?
    let work: Work?
    let images: HeroImages?
}

struct Powerstats: Codable {
    let intelligence: Int?
    let strength: Int?
    let speed: Int?
    let durability: Int?
    let power: Int?
    let combat: Int?

    private enum CodingKeys: String, CodingKey {
        case intelligence, strength, speed, durability, power, combat
    }

    // Custom decoding: a stat may come as a number, as a string ("57"), as null or be missing.
    // None of these cases throws — an unreadable value just becomes nil ("Unknown" in the UI).
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        intelligence = container.flexibleInt(forKey: .intelligence)
        strength = container.flexibleInt(forKey: .strength)
        speed = container.flexibleInt(forKey: .speed)
        durability = container.flexibleInt(forKey: .durability)
        power = container.flexibleInt(forKey: .power)
        combat = container.flexibleInt(forKey: .combat)
    }
}

struct Appearance: Codable {
    let gender: String?
    let race: String?
    /// ["6'8", "203 cm"] — imperial first, metric second.
    let height: [String]?
    /// ["980 lb", "441 kg"] — imperial first, metric second.
    let weight: [String]?
    let eyeColor: String?
    let hairColor: String?
}

struct Biography: Codable {
    let fullName: String?
    let aliases: [String]?
    let placeOfBirth: String?
    let firstAppearance: String?
    let publisher: String?
    let alignment: String?
}

struct Work: Codable {
    let occupation: String?
    let base: String?
}

struct HeroImages: Codable {
    let xs: String?
    let sm: String?
    let md: String?
    let lg: String?
}

extension KeyedDecodingContainer {
    /// Reads an Int that may be stored as a number, as a numeric string, as null or be absent.
    func flexibleInt(forKey key: Key) -> Int? {
        if let number = try? decodeIfPresent(Int.self, forKey: key) {
            return number
        }
        if let text = try? decodeIfPresent(String.self, forKey: key) {
            return Int(text.trimmingCharacters(in: .whitespaces))
        }
        return nil
    }
}

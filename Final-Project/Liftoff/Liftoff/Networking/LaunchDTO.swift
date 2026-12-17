import Foundation

// DTO повторяют JSON Launch Library 2 один к одному.
// Даты и ссылки читаются как String и разбираются в маппинге:
// одно кривое поле не должно ломать всю страницу.

struct LaunchListResponseDTO: Decodable {
    let count: Int
    let next: String?
    let results: [LaunchDTO]
}

struct LaunchDTO: Decodable {
    let id: String
    let name: String
    let net: String?
    let windowStart: String?
    let windowEnd: String?
    let status: IdentifierDTO?
    let netPrecision: IdentifierDTO?
    let image: ImageDTO?
    let provider: ProviderDTO?
    let rocket: RocketDTO?
    let mission: MissionDTO?
    let pad: PadDTO?
    let probability: Int?
    let videos: [VideoDTO]?
    let webcastLive: Bool?
    let missionPatches: [PatchDTO]?
    let timeline: [TimelineDTO]?
    let programs: [NamedDTO]?

    enum CodingKeys: String, CodingKey {
        case id, name, net, status, image, rocket, mission, pad, probability, timeline
        case windowStart = "window_start"
        case windowEnd = "window_end"
        case netPrecision = "net_precision"
        case provider = "launch_service_provider"
        case videos = "vid_urls"
        case webcastLive = "webcast_live"
        case missionPatches = "mission_patches"
        case programs = "program"
    }
}

/// Для `status` и `net_precision` нужен только `id`.
struct IdentifierDTO: Decodable {
    let id: Int
}

struct ImageDTO: Decodable {
    let imageURL: String?
    let thumbnailURL: String?

    enum CodingKeys: String, CodingKey {
        case imageURL = "image_url"
        case thumbnailURL = "thumbnail_url"
    }
}

struct ProviderDTO: Decodable {
    let id: Int
    let name: String
    let abbrev: String?
}

struct RocketDTO: Decodable {
    let configuration: RocketConfigurationDTO?
    let launcherStages: [LauncherStageDTO]?

    enum CodingKeys: String, CodingKey {
        case configuration
        case launcherStages = "launcher_stage"
    }
}

/// Первая ступень: номер бустера, какой это его полёт и посадка.
struct LauncherStageDTO: Decodable {
    let reused: Bool?
    let launcherFlightNumber: Int?
    let launcher: LauncherDTO?
    let landing: LandingDTO?

    enum CodingKeys: String, CodingKey {
        case reused, launcher, landing
        case launcherFlightNumber = "launcher_flight_number"
    }
}

struct LauncherDTO: Decodable {
    let serialNumber: String?

    enum CodingKeys: String, CodingKey {
        case serialNumber = "serial_number"
    }
}

struct LandingDTO: Decodable {
    let attempt: Bool?
    let location: NamedDTO?
    let type: LandingTypeDTO?

    enum CodingKeys: String, CodingKey {
        case attempt, type
        case location = "landing_location"
    }
}

struct LandingTypeDTO: Decodable {
    let abbrev: String?
}

struct RocketConfigurationDTO: Decodable {
    let name: String?
    let fullName: String?
    let description: String?
    let manufacturer: ProviderDTO?
    let image: ImageDTO?
    let wikiURL: String?
    let length: Double?
    let diameter: Double?
    let launchMass: Double?
    let leoCapacity: Double?
    let gtoCapacity: Double?
    let thrust: Double?
    let launchCost: Double?
    let maidenFlight: String?
    let totalLaunchCount: Int?
    let successfulLaunches: Int?
    let attemptedLandings: Int?
    let successfulLandings: Int?
    let reusable: Bool?

    enum CodingKeys: String, CodingKey {
        case name, description, manufacturer, image, length, diameter, reusable
        case fullName = "full_name"
        case wikiURL = "wiki_url"
        case launchMass = "launch_mass"
        case leoCapacity = "leo_capacity"
        case gtoCapacity = "gto_capacity"
        case thrust = "to_thrust"
        case launchCost = "launch_cost"
        case maidenFlight = "maiden_flight"
        case totalLaunchCount = "total_launch_count"
        case successfulLaunches = "successful_launches"
        case attemptedLandings = "attempted_landings"
        case successfulLandings = "successful_landings"
    }
}

struct MissionDTO: Decodable {
    let name: String?
    let type: String?
    let description: String?
    let orbit: OrbitDTO?
    let agencies: [ProviderDTO]?
}

struct OrbitDTO: Decodable {
    let name: String?
    let abbrev: String?
}

/// Любой объект, от которого нужно только имя (программа, место посадки).
struct NamedDTO: Decodable {
    let name: String?
}

struct PatchDTO: Decodable {
    let imageURL: String?

    enum CodingKeys: String, CodingKey {
        case imageURL = "image_url"
    }
}

/// Событие хронологии: `{"type": {"abbrev": "Liftoff"}, "relative_time": "PT0S"}`.
struct TimelineDTO: Decodable {
    let type: TimelineTypeDTO?
    let relativeTime: String?

    enum CodingKeys: String, CodingKey {
        case type
        case relativeTime = "relative_time"
    }
}

struct TimelineTypeDTO: Decodable {
    let abbrev: String?
}

struct PadDTO: Decodable {
    let name: String?
    let location: LocationDTO?
}

struct LocationDTO: Decodable {
    let name: String?
}

struct VideoDTO: Decodable {
    let title: String?
    let url: String?
    let publisher: String?
    let type: VideoTypeDTO?
    let startTime: String?

    enum CodingKeys: String, CodingKey {
        case title, url, publisher, type
        case startTime = "start_time"
    }
}

struct VideoTypeDTO: Decodable {
    let name: String?
}

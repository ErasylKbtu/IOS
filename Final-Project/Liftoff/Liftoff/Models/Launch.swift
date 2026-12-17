import Foundation

/// Модель запуска, с которой работает всё приложение.
/// Не зависит от формата API: DTO превращается в `Launch` в `LaunchDTO+Mapping`.
struct Launch: Codable, Hashable {
    let id: String
    let missionName: String
    let rocketName: String
    let rocketFullName: String
    /// `nil` в старых сохранённых избранных и если API не прислал конфигурацию.
    let rocket: RocketInfo?
    /// `nil` в старых сохранённых избранных: тогда показываем `agencyName` как есть.
    let agencyID: Int?
    let agencyName: String
    let padName: String
    let locationName: String
    let net: Date
    let windowStart: Date?
    let windowEnd: Date?
    let precision: TimePrecision
    let status: LaunchStatus
    let imageURL: URL?
    let thumbnailURL: URL?
    /// Опционально: старые сохранённые избранные были без этого поля.
    let mission: MissionInfo?
    let weatherProbability: Int?
    let videos: [LaunchVideo]
    let isWebcastLive: Bool

    // MARK: - Computed properties

    var title: String {
        "\(rocketName) · \(missionName)"
    }

    /// Название агентства на языке интерфейса.
    var agencyTitle: String {
        Agency.displayName(id: agencyID, name: agencyName)
    }

    var subtitle: String {
        "\(agencyTitle) · \(locationName)"
    }

    var isUpcoming: Bool {
        net > Date()
    }

    /// Стартовал меньше суток назад: такие запуски живут во вкладке «Сейчас».
    var isRecent: Bool {
        let elapsed = Date().timeIntervalSince(net)
        return elapsed >= 0 && elapsed < LaunchFeed.recentInterval
    }

    /// Таймер показываем только если время известно до минуты и старт ещё впереди.
    var canShowCountdown: Bool {
        precision.allowsCountdown && isUpcoming
    }

    /// Окно старта: «5 дек, 19:48 — 5 дек, 22:48» или дата с учётом точности.
    var windowText: String {
        guard precision.allowsCountdown, let start = windowStart else {
            return precision.describe(net)
        }
        let startText = DateFormatter.launchDateTime.string(from: start)
        guard let end = windowEnd, end > start else { return startText }
        return "\(startText) — \(DateFormatter.launchDateTime.string(from: end))"
    }

    /// Официальные трансляции — первыми.
    var sortedVideos: [LaunchVideo] {
        videos.sorted { $0.isOfficial && !$1.isOfficial }
    }

    /// Текст времени для карточки: «через 2 ч 14 мин», «≈ 9 дек, 23:25», «Декабрь 2026».
    /// «через 2 часа» / «3 часа назад» или дата с учётом точности.
    var scheduleText: String {
        if canShowCountdown || (isRecent && precision.allowsCountdown) {
            return RelativeDateTimeFormatter.launch.localizedString(for: net, relativeTo: Date())
        }
        return precision.describe(net)
    }
}

/// Ссылка на трансляцию или запись запуска (YouTube, X, NASA+).
struct LaunchVideo: Codable, Hashable {
    let title: String
    let url: URL
    let publisher: String?
    let isOfficial: Bool
    let startTime: Date?
}

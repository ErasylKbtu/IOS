import Foundation

/// Запуск в избранном вместе с напоминанием (если оно включено).
/// Хранится в UserDefaults, поэтому `Codable`.
struct SavedLaunch: Codable, Hashable {
    var launch: Launch
    var reminder: Reminder?
    let savedAt: Date
}

/// Всё, что нужно ячейке `LaunchCell`. Протокол реализуют два типа:
/// `Launch` (лента) и `SavedLaunch` (избранное, с бейджем напоминания).
protocol LaunchCellDisplayable {
    var cellTitle: String { get }
    var cellSubtitle: String { get }
    var cellScheduleText: String { get }
    var cellStatus: LaunchStatus { get }
    var cellImageURL: URL? { get }
    var cellBadgeText: String? { get }
}

// MARK: - LaunchCellDisplayable

extension Launch: LaunchCellDisplayable {
    var cellTitle: String { title }
    var cellSubtitle: String { subtitle }
    var cellScheduleText: String { scheduleText }
    var cellStatus: LaunchStatus { status }
    var cellImageURL: URL? { thumbnailURL ?? imageURL }
    var cellBadgeText: String? { nil }
}

extension SavedLaunch: LaunchCellDisplayable {
    var cellTitle: String { launch.title }
    var cellSubtitle: String { launch.subtitle }
    var cellScheduleText: String { launch.scheduleText }
    var cellStatus: LaunchStatus { launch.status }
    var cellImageURL: URL? { launch.cellImageURL }
    var cellBadgeText: String? {
        guard let reminder = reminder else { return nil }
        return "🔔 " + reminder.offset.shortTitle
    }
}

import UIKit

/// Тема оформления: как в системе, всегда светлая или всегда тёмная.
/// Все цвета в приложении системные (`.label`, `.secondarySystemGroupedBackground`…),
/// поэтому тёмная тема — это просто `overrideUserInterfaceStyle` у окна.
enum AppTheme: Int, CaseIterable {
    case system = 0
    case light
    case dark

    var interfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .system: return .unspecified
        case .light: return .light
        case .dark: return .dark
        }
    }

    private static let storageKey = "liftoff.theme"

    static var current: AppTheme {
        get { AppTheme(rawValue: UserDefaults.standard.integer(forKey: storageKey)) ?? .system }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: storageKey) }
    }
}

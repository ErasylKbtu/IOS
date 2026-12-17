import UIKit

/// Таб-бар из Main.storyboard. Подписи вкладок ставим в коде — на выбранном языке.
final class MainTabBarController: UITabBarController {

    /// Вкладки в порядке storyboard.
    enum Tab: Int, CaseIterable {
        case launches = 0
        case favorites
        case settings

        var titleKey: String {
            switch self {
            case .launches: return "tab.launches"
            case .favorites: return "tab.favorites"
            case .settings: return "tab.settings"
            }
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        for (tab, controller) in zip(Tab.allCases, viewControllers ?? []) {
            controller.tabBarItem.title = L10n.text(tab.titleKey)
        }
    }
}

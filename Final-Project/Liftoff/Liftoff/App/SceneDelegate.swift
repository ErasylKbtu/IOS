import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        // Окно и первый экран (MainTabBarController) создаются из Main.storyboard.
        guard scene is UIWindowScene else { return }
        window?.tintColor = UIColor(named: "AccentColor")
        window?.overrideUserInterfaceStyle = AppTheme.current.interfaceStyle
        NotificationCenter.default.addObserver(self, selector: #selector(languageDidChange),
                                               name: .appLanguageDidChange, object: nil)
    }

    /// Язык меняется без перезапуска: заново создаём экраны из storyboard,
    /// и каждая подпись берёт текст на новом языке. Пользователь остаётся во вкладке «Настройки».
    @objc private func languageDidChange() {
        guard let window = window,
              let tabBar = UIStoryboard(name: StoryboardID.main, bundle: nil)
                .instantiateInitialViewController() as? MainTabBarController else { return }
        tabBar.selectedIndex = MainTabBarController.Tab.settings.rawValue
        window.rootViewController = tabBar
        UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: nil)
    }
}

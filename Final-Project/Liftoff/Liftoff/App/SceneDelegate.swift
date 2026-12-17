import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        // Окно и первый экран (UITabBarController) создаются из Main.storyboard.
        guard scene is UIWindowScene else { return }
        window?.tintColor = UIColor(named: "AccentColor")
    }
}

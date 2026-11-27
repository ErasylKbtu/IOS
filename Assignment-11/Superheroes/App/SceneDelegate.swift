import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        // The window and the first screen come from Main.storyboard.
        guard scene is UIWindowScene else { return }
        window?.tintColor = .systemIndigo
    }
}

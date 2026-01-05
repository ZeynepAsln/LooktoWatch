
import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        
        guard let windowScene = (scene as? UIWindowScene) else { return }
        window = UIWindow(windowScene: windowScene)
        let mainTabBar = MainTabBarController()
        window?.rootViewController = mainTabBar
        window?.makeKeyAndVisible()

        let isDark = UserDefaults.standard.bool(forKey: "darkModeEnabled")
        window?.overrideUserInterfaceStyle = isDark ? .dark : .light
    }
}

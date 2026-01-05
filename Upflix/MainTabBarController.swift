
import UIKit

class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()

        let homeVC = MainScreenViewController()
        homeVC.tabBarItem = UITabBarItem(title: "Upflix", image: UIImage(systemName: "house.fill"), tag: 0)

        let moviesVC = MoviesViewController()
        moviesVC.tabBarItem = UITabBarItem(title: "Filmler", image: UIImage(systemName: "film"), tag: 1)

        let seriesVC = SeriesViewController()
        seriesVC.tabBarItem = UITabBarItem(title: "Diziler", image: UIImage(systemName: "tv"), tag: 2)

        let searchVC = SearchViewController()
        searchVC.tabBarItem = UITabBarItem(title: "Ara", image: UIImage(systemName: "magnifyingglass"), tag: 3)

        let settingsVC = SettingsViewController()
        settingsVC.tabBarItem = UITabBarItem(title: "Ayarlar", image: UIImage(systemName: "gearshape"), tag: 4)

        viewControllers = [
            UINavigationController(rootViewController: homeVC),
            UINavigationController(rootViewController: moviesVC),
            UINavigationController(rootViewController: seriesVC),
            UINavigationController(rootViewController: searchVC),
            UINavigationController(rootViewController: settingsVC)
        ]
    }
}

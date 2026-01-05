
import UIKit

class SettingsViewController: UIViewController {

    private let darkModeLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = "Karanlık Mod"
        lbl.font = UIFont.systemFont(ofSize: 16)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let darkModeSwitch: UISwitch = {
        let sw = UISwitch()
        sw.translatesAutoresizingMaskIntoConstraints = false
        return sw
    }()

    private let savedItemsLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = "Kaydedilenler"
        lbl.font = UIFont.systemFont(ofSize: 16)
        lbl.textColor = .label
        lbl.isUserInteractionEnabled = true
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    // Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Ayarlar"
        view.backgroundColor = .systemBackground
        setupViews()
        setupActions()
        loadThemeSetting()
    }

    // Setup

    private func setupViews() {
        view.addSubview(darkModeLabel)
        view.addSubview(darkModeSwitch)
        view.addSubview(savedItemsLabel)

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            
            darkModeLabel.topAnchor.constraint(equalTo: safe.topAnchor, constant: 24),
            darkModeLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            darkModeSwitch.centerYAnchor.constraint(equalTo: darkModeLabel.centerYAnchor),
            darkModeSwitch.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            savedItemsLabel.topAnchor.constraint(equalTo: darkModeLabel.bottomAnchor, constant: 32),
            savedItemsLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16)
        ])
    }

    private func setupActions() {
        darkModeSwitch.addTarget(self, action: #selector(darkModeChanged), for: .valueChanged)

        let tap = UITapGestureRecognizer(target: self, action: #selector(savedItemsTapped))
        savedItemsLabel.addGestureRecognizer(tap)
    }

    private func loadThemeSetting() {
        let isDark = UserDefaults.standard.bool(forKey: "darkModeEnabled")
        darkModeSwitch.isOn = isDark

        if let window = UIApplication.shared.windows.first {
            window.overrideUserInterfaceStyle = isDark ? .dark : .light
        }
        overrideUserInterfaceStyle = isDark ? .dark : .light
    }

    // Actions

    @objc private func darkModeChanged() {
        let isDark = darkModeSwitch.isOn

        // Tüm uygulama penceresine uygula
        if let window = UIApplication.shared.windows.first {
            window.overrideUserInterfaceStyle = isDark ? .dark : .light
        }
        overrideUserInterfaceStyle = isDark ? .dark : .light

        // Tercihi kaydet
        UserDefaults.standard.set(isDark, forKey: "darkModeEnabled")
    }

    @objc private func savedItemsTapped() {
        let vc = SavedItemsViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}

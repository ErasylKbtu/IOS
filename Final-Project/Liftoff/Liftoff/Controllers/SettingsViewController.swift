import UIKit

/// Вкладка «Настройки»: язык интерфейса (қазақша / русский / English) и тема оформления.
final class SettingsViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var languageSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var themeSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var versionLabel: UILabel!
    @IBOutlet private var cardViews: [UIView]!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = L10n.text("tab.settings")
        cardViews.forEach { $0.applyCardStyle() }

        // Названия языков не переводим: каждый язык подписан на самом себе.
        for (index, language) in AppLanguage.allCases.enumerated() {
            languageSegmentedControl.setTitle(language.nativeName, forSegmentAt: index)
        }
        languageSegmentedControl.selectedSegmentIndex = AppLanguage.allCases.firstIndex(of: .current) ?? 0
        themeSegmentedControl.selectedSegmentIndex = AppTheme.current.rawValue

        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        versionLabel.text = "Liftoff · " + L10n.format("settings.version", version)
    }

    // MARK: - Actions

    /// Новый язык сохраняется, а SceneDelegate по уведомлению заново собирает экраны.
    @IBAction private func languageChanged(_ sender: UISegmentedControl) {
        let languages = AppLanguage.allCases
        guard languages.indices.contains(sender.selectedSegmentIndex) else { return }
        AppLanguage.current = languages[sender.selectedSegmentIndex]
    }

    /// Тема применяется сразу ко всему окну, перезапуск не нужен.
    @IBAction private func themeChanged(_ sender: UISegmentedControl) {
        let theme = AppTheme(rawValue: sender.selectedSegmentIndex) ?? .system
        AppTheme.current = theme
        view.window?.overrideUserInterfaceStyle = theme.interfaceStyle
    }
}

import UIKit
import SafariServices

/// Идентификаторы сцен в Main.storyboard.
enum StoryboardID {
    static let launchDetail = "LaunchDetailViewController"
    static let rocket = "RocketViewController"
    static let mission = "MissionViewController"
    static let main = "Main"
    static let filterNavigation = "FilterNavigationController"
    static let reminderNavigation = "ReminderNavigationController"
}

extension UIViewController {
    private var mainStoryboard: UIStoryboard {
        storyboard ?? UIStoryboard(name: StoryboardID.main, bundle: nil)
    }

    /// Открывает экран деталей (push). Один метод для ленты и избранного — без дублирования.
    func showLaunchDetail(_ launch: Launch) {
        guard let detail = mainStoryboard.instantiateViewController(
            withIdentifier: StoryboardID.launchDetail
        ) as? LaunchDetailViewController else { return }
        detail.configure(with: launch)
        navigationController?.pushViewController(detail, animated: true)
    }

    /// Открывает экран «О ракете» (push).
    func showRocket(_ rocket: RocketInfo) {
        guard let controller = mainStoryboard.instantiateViewController(
            withIdentifier: StoryboardID.rocket
        ) as? RocketViewController else { return }
        controller.configure(with: rocket)
        navigationController?.pushViewController(controller, animated: true)
    }

    /// Открывает экран «Миссия» (push). Фото запуска — запасная картинка, если нет эмблемы.
    func showMission(_ mission: MissionInfo, imageURL: URL?) {
        guard let controller = mainStoryboard.instantiateViewController(
            withIdentifier: StoryboardID.mission
        ) as? MissionViewController else { return }
        controller.configure(with: mission, fallbackImageURL: imageURL)
        navigationController?.pushViewController(controller, animated: true)
    }

    /// Веб-страница или видео (YouTube, X, NASA+) модально внутри приложения.
    func presentWebPage(_ url: URL) {
        guard let scheme = url.scheme?.lowercased(), scheme == "https" || scheme == "http" else {
            UIApplication.shared.open(url)
            return
        }
        present(SFSafariViewController(url: url), animated: true)
    }

    /// Одна трансляция — открываем сразу, несколько — даём выбрать (официальные со ★).
    func presentVideoChooser(_ videos: [LaunchVideo], from sourceView: UIView) {
        guard let first = videos.first else { return }
        guard videos.count > 1 else {
            presentWebPage(first.url)
            return
        }
        let sheet = UIAlertController(title: L10n.text("detail.chooseWebcast"), message: nil, preferredStyle: .actionSheet)
        for video in videos {
            let name = video.publisher ?? video.title
            let title = (video.isOfficial ? "★ " : "") + (name.isEmpty ? L10n.text("detail.webcast") : name)
            sheet.addAction(UIAlertAction(title: title, style: .default) { [weak self] _ in
                self?.presentWebPage(video.url)
            })
        }
        sheet.addAction(UIAlertAction(title: L10n.text("common.cancel"), style: .cancel))
        sheet.popoverPresentationController?.sourceView = sourceView
        present(sheet, animated: true)
    }

    /// Достаёт из storyboard навигационный контроллер модального окна и возвращает его корневой экран.
    /// Показывать нужно `root.navigationController`.
    func instantiateModalRoot<T: UIViewController>(_ identifier: String, as type: T.Type) -> T? {
        let navigation = mainStoryboard.instantiateViewController(withIdentifier: identifier) as? UINavigationController
        return navigation?.topViewController as? T
    }

    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: L10n.text("common.ok"), style: .default))
        present(alert, animated: true)
    }
}

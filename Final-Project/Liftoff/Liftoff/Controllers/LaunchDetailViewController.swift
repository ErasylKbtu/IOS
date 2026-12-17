import UIKit

/// Экран 2: детали запуска — фото, живой обратный отсчёт, переходы к ракете и миссии,
/// трансляция, избранное и напоминание.
final class LaunchDetailViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var headerImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var statusLabel: PaddingLabel!
    @IBOutlet private weak var liveLabel: PaddingLabel!
    @IBOutlet private weak var countdownCardView: UIView!
    @IBOutlet private weak var countdownCaptionLabel: UILabel!
    @IBOutlet private weak var countdownStackView: UIStackView!
    @IBOutlet private weak var daysLabel: UILabel!
    @IBOutlet private weak var hoursLabel: UILabel!
    @IBOutlet private weak var minutesLabel: UILabel!
    @IBOutlet private weak var secondsLabel: UILabel!
    @IBOutlet private weak var countdownInfoLabel: UILabel!
    @IBOutlet private weak var weatherLabel: UILabel!
    @IBOutlet private weak var infoCardView: UIView!
    @IBOutlet private weak var rocketValueLabel: UILabel!
    @IBOutlet private weak var orbitValueLabel: UILabel!
    @IBOutlet private weak var windowValueLabel: UILabel!
    @IBOutlet private weak var padValueLabel: UILabel!
    @IBOutlet private weak var rocketButton: UIButton!
    @IBOutlet private weak var missionButton: UIButton!
    @IBOutlet private weak var missionCardView: UIView!
    @IBOutlet private weak var missionLabel: UILabel!
    @IBOutlet private weak var watchButton: UIButton!
    @IBOutlet private weak var reminderButton: UIButton!
    @IBOutlet private weak var favoriteBarButton: UIBarButtonItem!

    // MARK: - Properties

    private var launch: Launch?
    private var countdownTimer: Timer?
    private let favorites = FavoritesStore.shared

    // MARK: - Configuration

    /// Вызывается до показа экрана (см. `showLaunchDetail`).
    func configure(with launch: Launch) {
        self.launch = launch
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupAppearance()
        fillContent()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateFavoriteButton()
        updateReminderButton()
        startCountdown()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        countdownTimer?.invalidate()
        countdownTimer = nil
    }

    // MARK: - Setup

    private func setupAppearance() {
        [countdownCardView, infoCardView, missionCardView].forEach { $0?.applyCardStyle() }
        headerImageView.tintColor = .tertiaryLabel
        let digitsFont = UIFont.monospacedDigitSystemFont(ofSize: 34, weight: .bold)
        [daysLabel, hoursLabel, minutesLabel, secondsLabel].forEach { $0?.font = digitsFont }
        liveLabel.applyStatusStyle(.failure)
        liveLabel.text = "● LIVE"
    }

    private func fillContent() {
        guard let launch = launch else { return }
        navigationItem.title = launch.missionName
        headerImageView.setLaunchImage(launch.imageURL ?? launch.thumbnailURL)
        titleLabel.text = launch.title
        subtitleLabel.text = "\(launch.agencyName) · \(launch.padName), \(launch.locationName)"
        statusLabel.applyStatusStyle(launch.status)
        liveLabel.isHidden = !launch.isWebcastLive

        rocketValueLabel.text = launch.rocketFullName
        orbitValueLabel.text = launch.mission?.orbitText ?? "—"
        windowValueLabel.text = launch.windowText
        padValueLabel.text = launch.padName
        rocketButton.isEnabled = launch.rocket != nil
        rocketButton.applyTintedStyle(title: "Ракета", systemImage: "flame")
        missionButton.isEnabled = launch.mission != nil
        missionButton.applyTintedStyle(title: "Миссия", systemImage: "scope")

        if let probability = launch.weatherProbability, probability >= 0 {
            weatherLabel.text = "☀︎ Погода благоприятна на \(probability)%"
            weatherLabel.isHidden = false
        } else {
            weatherLabel.isHidden = true
        }

        let description = launch.mission?.description ?? ""
        missionLabel.text = description.isEmpty ? "Описание миссии пока не опубликовано." : description
        updateWatchButton(for: launch)
    }

    // MARK: - Countdown

    private func startCountdown() {
        countdownTimer?.invalidate()
        guard let launch = launch, launch.canShowCountdown else {
            showStaticSchedule()
            return
        }
        countdownStackView.isHidden = false
        countdownCaptionLabel.text = "ДО СТАРТА"
        countdownInfoLabel.text = DateFormatter.launchFull.string(from: launch.net)
        tick()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    private func tick() {
        guard let launch = launch else { return }
        guard let countdown = Countdown(from: Date(), to: launch.net) else {
            countdownTimer?.invalidate()
            showStaticSchedule()
            return
        }
        daysLabel.text = countdown.daysText
        hoursLabel.text = countdown.hoursText
        minutesLabel.text = countdown.minutesText
        secondsLabel.text = countdown.secondsText
        countdownStackView.accessibilityLabel =
            "До старта \(countdown.days) дн \(countdown.hours) ч \(countdown.minutes) мин"
    }

    /// Нет точного времени или старт уже прошёл — вместо таймера показываем дату.
    private func showStaticSchedule() {
        guard let launch = launch else { return }
        countdownStackView.isHidden = true
        if launch.isUpcoming {
            countdownCaptionLabel.text = "ВРЕМЯ СТАРТА УТОЧНЯЕТСЯ"
            countdownInfoLabel.text = launch.precision.describe(launch.net)
        } else {
            countdownCaptionLabel.text = "СТАРТ СОСТОЯЛСЯ"
            countdownInfoLabel.text = DateFormatter.launchFull.string(from: launch.net)
        }
    }

    // MARK: - Buttons state

    private func updateWatchButton(for launch: Launch) {
        guard let video = launch.sortedVideos.first else {
            watchButton.isHidden = true
            return
        }
        watchButton.isHidden = false
        if launch.isWebcastLive {
            watchButton.applyFilledStyle(title: "Смотреть LIVE", systemImage: "play.fill", color: .systemRed)
        } else if launch.isUpcoming {
            watchButton.applyFilledStyle(title: "Трансляция", systemImage: "play.fill")
            if let start = video.startTime, start > Date() {
                watchButton.configuration?.subtitle = "Начнётся "
                    + RelativeDateTimeFormatter.launch.localizedString(for: start, relativeTo: Date())
            }
        } else {
            watchButton.applyFilledStyle(title: "Смотреть запись", systemImage: "play.rectangle.fill")
        }
    }

    private func updateReminderButton() {
        guard let launch = launch else { return }
        guard launch.isUpcoming else {
            reminderButton.isHidden = true
            return
        }
        reminderButton.isHidden = false
        reminderButton.isEnabled = launch.canShowCountdown
        if let reminder = favorites.item(for: launch.id)?.reminder {
            reminderButton.applyTintedStyle(title: "Напоминание: \(reminder.offset.title.lowercased())",
                                            systemImage: "bell.fill")
        } else {
            reminderButton.applyTintedStyle(title: "Напомнить о старте", systemImage: "bell")
            if !launch.canShowCountdown {
                reminderButton.configuration?.subtitle = "Точное время ещё неизвестно"
            }
        }
    }

    private func updateFavoriteButton() {
        guard let launch = launch else { return }
        let isFavorite = favorites.contains(launch.id)
        favoriteBarButton.image = UIImage(systemName: isFavorite ? "star.fill" : "star")
        favoriteBarButton.accessibilityLabel = isFavorite ? "Убрать из избранного" : "В избранное"
    }

    // MARK: - Actions

    @IBAction private func favoriteTapped(_ sender: UIBarButtonItem) {
        guard let launch = launch else { return }
        if favorites.item(for: launch.id)?.reminder != nil {
            ReminderScheduler.shared.cancel(launchID: launch.id)
        }
        favorites.toggle(launch)
        updateFavoriteButton()
        updateReminderButton()
    }

    @IBAction private func watchTapped(_ sender: UIButton) {
        guard let videos = launch?.sortedVideos else { return }
        presentVideoChooser(videos, from: sender)
    }

    @IBAction private func rocketTapped(_ sender: UIButton) {
        guard let rocket = launch?.rocket else { return }
        showRocket(rocket)
    }

    @IBAction private func missionTapped(_ sender: UIButton) {
        guard let launch = launch, let mission = launch.mission else { return }
        showMission(mission, imageURL: launch.imageURL)
    }

    @IBAction private func reminderTapped(_ sender: UIButton) {
        guard let launch = launch,
              let reminderController = instantiateModalRoot(StoryboardID.reminderNavigation, as: ReminderViewController.self),
              let navigation = reminderController.navigationController else { return }
        reminderController.configure(launch: launch, currentReminder: favorites.item(for: launch.id)?.reminder)
        reminderController.delegate = self
        present(navigation, animated: true)
    }
}

// MARK: - ReminderViewControllerDelegate

extension LaunchDetailViewController: ReminderViewControllerDelegate {
    func reminderViewController(_ controller: ReminderViewController, didSave reminder: Reminder?) {
        // Алерты показываем только после закрытия модального окна.
        controller.dismiss(animated: true) { [weak self] in
            self?.applyReminder(reminder)
        }
    }

    func reminderViewControllerDidCancel(_ controller: ReminderViewController) {
        controller.dismiss(animated: true)
    }

    private func applyReminder(_ reminder: Reminder?) {
        guard let launch = launch else { return }
        guard let reminder = reminder else {
            ReminderScheduler.shared.cancel(launchID: launch.id)
            favorites.setReminder(nil, for: launch)
            updateReminderButton()
            return
        }

        ReminderScheduler.shared.schedule(reminder, for: launch) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .scheduled:
                self.favorites.setReminder(reminder, for: launch)
                self.updateFavoriteButton()
                self.updateReminderButton()
            case .permissionDenied:
                self.showAlert(title: "Уведомления выключены",
                               message: "Разрешите уведомления для Liftoff в Настройках iPhone.")
            case .tooLate:
                self.showAlert(title: "Слишком поздно",
                               message: "До старта осталось меньше, чем выбранное время.")
            case .failed:
                self.showAlert(title: "Ошибка", message: "Не удалось создать напоминание.")
            }
        }
    }
}

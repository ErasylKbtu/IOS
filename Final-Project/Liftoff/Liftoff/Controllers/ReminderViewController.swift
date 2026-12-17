import UIKit

/// Свой протокол делегата: экран напоминания возвращает результат экрану деталей.
protocol ReminderViewControllerDelegate: AnyObject {
    /// `reminder == nil` — пользователь выключил напоминание.
    func reminderViewController(_ controller: ReminderViewController, didSave reminder: Reminder?)
    func reminderViewControllerDidCancel(_ controller: ReminderViewController)
}

/// Экран 3 (модальный): настройка напоминания о старте.
final class ReminderViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var launchTitleLabel: UILabel!
    @IBOutlet private weak var launchDateLabel: UILabel!
    @IBOutlet private weak var reminderSwitch: UISwitch!
    @IBOutlet private weak var optionsStackView: UIStackView!
    @IBOutlet private weak var offsetSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var noteTextField: UITextField!
    @IBOutlet private weak var previewLabel: UILabel!
    @IBOutlet private weak var saveBarButton: UIBarButtonItem!

    // MARK: - Properties

    weak var delegate: ReminderViewControllerDelegate?
    private var launch: Launch?
    private var currentReminder: Reminder?

    private var selectedOffset: ReminderOffset {
        let index = offsetSegmentedControl.selectedSegmentIndex
        return ReminderOffset.allCases.indices.contains(index) ? ReminderOffset.allCases[index] : .oneHour
    }

    private var trimmedNote: String {
        (noteTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Configuration

    func configure(launch: Launch, currentReminder: Reminder?) {
        self.launch = launch
        self.currentReminder = currentReminder
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupContent()
        updatePreview()
    }

    // MARK: - Setup

    private func setupContent() {
        navigationItem.title = L10n.text("reminder.title")
        navigationItem.leftBarButtonItem?.title = L10n.text("common.cancel")
        saveBarButton.title = L10n.text("common.save")
        noteTextField.delegate = self
        for (index, offset) in ReminderOffset.allCases.enumerated() {
            offsetSegmentedControl.setTitle(offset.title, forSegmentAt: index)
        }

        guard let launch = launch else { return }
        launchTitleLabel.text = launch.title
        launchDateLabel.text = L10n.format("reminder.launchDate", DateFormatter.launchFull.string(from: launch.net))

        // Экран открывают, чтобы включить напоминание, поэтому переключатель включён сразу.
        reminderSwitch.isOn = true
        if let reminder = currentReminder,
           let index = ReminderOffset.allCases.firstIndex(of: reminder.offset) {
            offsetSegmentedControl.selectedSegmentIndex = index
            noteTextField.text = reminder.note
        }
    }

    // MARK: - Actions

    @IBAction private func switchChanged(_ sender: UISwitch) {
        updatePreview()
    }

    @IBAction private func offsetChanged(_ sender: UISegmentedControl) {
        updatePreview()
    }

    @IBAction private func cancelTapped(_ sender: UIBarButtonItem) {
        delegate?.reminderViewControllerDidCancel(self)
    }

    @IBAction private func saveTapped(_ sender: UIBarButtonItem) {
        view.endEditing(true)
        let reminder = reminderSwitch.isOn ? Reminder(offset: selectedOffset, note: trimmedNote) : nil
        delegate?.reminderViewController(self, didSave: reminder)
    }

    // MARK: - Preview

    /// Показывает, когда придёт уведомление, и блокирует «Сохранить», если это время уже прошло.
    private func updatePreview() {
        let isOn = reminderSwitch.isOn
        optionsStackView.alpha = isOn ? 1 : 0.4
        optionsStackView.isUserInteractionEnabled = isOn

        guard isOn else {
            previewLabel.textColor = .secondaryLabel
            previewLabel.text = L10n.text(currentReminder == nil ? "reminder.off" : "reminder.willDelete")
            saveBarButton.isEnabled = true
            return
        }

        guard let launch = launch else { return }
        let fireDate = Reminder(offset: selectedOffset, note: "").fireDate(for: launch.net)
        if fireDate > Date() {
            previewLabel.textColor = .secondaryLabel
            previewLabel.text = L10n.format("reminder.preview", DateFormatter.launchFull.string(from: fireDate))
            saveBarButton.isEnabled = true
        } else {
            previewLabel.textColor = .systemRed
            previewLabel.text = L10n.text("reminder.tooLate")
            saveBarButton.isEnabled = false
        }
    }
}

// MARK: - UITextFieldDelegate

extension ReminderViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    /// Ограничиваем заметку 80 символами.
    func textField(_ textField: UITextField,
                   shouldChangeCharactersIn range: NSRange,
                   replacementString string: String) -> Bool {
        let current = textField.text ?? ""
        guard let textRange = Range(range, in: current) else { return false }
        return current.replacingCharacters(in: textRange, with: string).count <= 80
    }
}

import UIKit

/// Модальный экран фильтров. Результат возвращается списку через замыкание `onApply`.
final class FilterViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var searchTextField: UITextField!
    @IBOutlet private weak var agencyButton: UIButton!
    @IBOutlet private weak var statusSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var applyButton: UIButton!

    // MARK: - Properties

    /// Функция, принимающая замыкание: список передаёт сюда, что делать с новым фильтром.
    var onApply: ((LaunchFilter) -> Void)?
    private var filter = LaunchFilter.empty

    // MARK: - Configuration

    func configure(filter: LaunchFilter) {
        self.filter = filter
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = L10n.text("list.filters")
        navigationItem.leftBarButtonItem?.title = L10n.text("common.cancel")
        navigationItem.rightBarButtonItem?.title = L10n.text("common.reset")
        searchTextField.delegate = self
        applyButton.applyFilledStyle(title: L10n.text("filter.apply"), systemImage: "checkmark")
        for status in StatusFilter.allCases {
            statusSegmentedControl.setTitle(status.title, forSegmentAt: status.rawValue)
        }
        fillControls()
    }

    // MARK: - Actions

    @IBAction private func cancelTapped(_ sender: UIBarButtonItem) {
        dismiss(animated: true)
    }

    @IBAction private func resetTapped(_ sender: UIBarButtonItem) {
        filter = .empty
        fillControls()
    }

    @IBAction private func statusChanged(_ sender: UISegmentedControl) {
        filter.status = StatusFilter(rawValue: sender.selectedSegmentIndex) ?? .all
    }

    @IBAction private func searchChanged(_ sender: UITextField) {
        filter.searchText = sender.text ?? ""
    }

    @IBAction private func applyTapped(_ sender: UIButton) {
        view.endEditing(true)
        onApply?(filter)
        dismiss(animated: true)
    }

    // MARK: - Private

    private func fillControls() {
        searchTextField.text = filter.searchText
        statusSegmentedControl.selectedSegmentIndex = filter.status.rawValue
        updateAgencyMenu()
    }

    /// Выпадающее меню агентств (UIMenu у кнопки, iOS 15).
    private func updateAgencyMenu() {
        let allAction = UIAction(title: L10n.text("filter.allAgencies"), state: filter.agency == nil ? .on : .off) { [weak self] _ in
            self?.selectAgency(nil)
        }
        let agencyActions = Agency.allCases.map { agency in
            UIAction(title: agency.title, state: filter.agency == agency ? .on : .off) { [weak self] _ in
                self?.selectAgency(agency)
            }
        }
        agencyButton.menu = UIMenu(title: L10n.text("filter.agencyMenu"), children: [allAction] + agencyActions)
        agencyButton.showsMenuAsPrimaryAction = true

        var configuration = UIButton.Configuration.gray()
        configuration.title = filter.agency?.title ?? L10n.text("filter.allAgencies")
        configuration.image = UIImage(systemName: "chevron.up.chevron.down")
        configuration.imagePlacement = .trailing
        configuration.imagePadding = 6
        configuration.cornerStyle = .medium
        agencyButton.configuration = configuration
        agencyButton.contentHorizontalAlignment = .leading
    }

    private func selectAgency(_ agency: Agency?) {
        filter.agency = agency
        updateAgencyMenu()
    }
}

// MARK: - UITextFieldDelegate

extension FilterViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

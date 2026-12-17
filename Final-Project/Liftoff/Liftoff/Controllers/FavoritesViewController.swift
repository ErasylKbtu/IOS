import UIKit

/// Вкладка «Избранное»: сохранённые запуски и напоминания (UserDefaults).
final class FavoritesViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var segmentedControl: UISegmentedControl!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var emptyView: UIStackView!
    @IBOutlet private weak var emptyTitleLabel: UILabel!
    @IBOutlet private weak var emptyTextLabel: UILabel!

    // MARK: - Properties

    private let store = FavoritesStore.shared
    private var items: [SavedLaunch] = []
    /// Удаление свайпом анимируем сами, поэтому своё же уведомление пропускаем.
    private var isDeletingLocally = false

    /// В избранном два сегмента: 0 — предстоящие, 1 — прошедшие.
    private var showsUpcoming: Bool {
        segmentedControl.selectedSegmentIndex == 0
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = L10n.text("tab.favorites")
        tableView.register(LaunchCell.nib, forCellReuseIdentifier: LaunchCell.reuseIdentifier)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 112
        NotificationCenter.default.addObserver(self, selector: #selector(favoritesDidChange),
                                               name: .favoritesDidChange, object: nil)
        reload()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reload()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Actions

    @IBAction private func segmentChanged(_ sender: UISegmentedControl) {
        reload()
    }

    @objc private func favoritesDidChange() {
        guard !isDeletingLocally else { return }
        reload()
    }

    // MARK: - Data

    private func reload() {
        let showUpcoming = showsUpcoming
        items = store.items(where: { $0.launch.isUpcoming == showUpcoming })
        if !showUpcoming {
            items.reverse()
        }
        tableView.reloadData()
        updateEmptyState()
    }

    private func updateEmptyState() {
        let isEmpty = items.isEmpty
        emptyView.isHidden = !isEmpty
        tableView.isHidden = isEmpty
        if showsUpcoming {
            emptyTitleLabel.text = L10n.text("favorites.empty.title")
            emptyTextLabel.text = L10n.text("favorites.empty.text")
        } else {
            emptyTitleLabel.text = L10n.text("feed.empty.past")
            emptyTextLabel.text = L10n.text("favorites.emptyPast.text")
        }
    }

    private func delete(at indexPath: IndexPath) {
        let saved = items[indexPath.row]
        if saved.reminder != nil {
            ReminderScheduler.shared.cancel(launchID: saved.launch.id)
        }
        isDeletingLocally = true
        store.remove(launchID: saved.launch.id)
        isDeletingLocally = false

        items.remove(at: indexPath.row)
        tableView.deleteRows(at: [indexPath], with: .automatic)
        updateEmptyState()
    }
}

// MARK: - UITableViewDataSource

extension FavoritesViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: LaunchCell.reuseIdentifier, for: indexPath) as! LaunchCell
        cell.configure(with: items[indexPath.row])
        return cell
    }
}

// MARK: - UITableViewDelegate

extension FavoritesViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        showLaunchDetail(items[indexPath.row].launch)
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: L10n.text("favorites.delete")) { [weak self] _, _, completion in
            self?.delete(at: indexPath)
            completion(true)
        }
        deleteAction.image = UIImage(systemName: "trash")
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}

import UIKit

/// Экран 1: лента запусков (предстоящие / прошедшие) с пагинацией,
/// pull-to-refresh, состояниями загрузки/ошибки и фильтрами.
final class LaunchListViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var feedSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var summaryLabel: UILabel!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var loadingView: UIStackView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var messageView: UIStackView!
    @IBOutlet private weak var messageImageView: UIImageView!
    @IBOutlet private weak var messageTitleLabel: UILabel!
    @IBOutlet private weak var messageTextLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!
    @IBOutlet private weak var filterBarButton: UIBarButtonItem!

    // MARK: - Properties

    private let service: LaunchProviding = LaunchService.shared
    private var feed: LaunchFeed = .upcoming
    private var filter = LaunchFilter.empty
    private var launches: [Launch] = []
    private var totalCount = 0
    private var hasMore = false
    private var isLoadingPage = false
    private var isFromBackupServer = false
    /// Защита от «гонки»: ответ на устаревший запрос (например, после смены вкладки) игнорируется.
    private var requestToken = 0
    private var scheduleTimer: Timer?
    private let footerSpinner = UIActivityIndicatorView(style: .medium)

    private var state: ViewState = .loading {
        didSet { render() }
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = L10n.text("tab.launches")
        setupTableView()
        updateFilterButton()
        render()
        loadFirstPage(ignoringCache: false)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        startScheduleTimer()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        scheduleTimer?.invalidate()
        scheduleTimer = nil
    }

    // MARK: - Setup

    private func setupTableView() {
        tableView.register(LaunchCell.nib, forCellReuseIdentifier: LaunchCell.reuseIdentifier)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 112

        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl

        footerSpinner.frame = CGRect(x: 0, y: 0, width: tableView.bounds.width, height: 56)
    }

    // MARK: - Actions

    @IBAction private func feedChanged(_ sender: UISegmentedControl) {
        guard let newFeed = LaunchFeed(rawValue: sender.selectedSegmentIndex) else { return }
        feed = newFeed
        launches = []
        tableView.reloadData()
        loadFirstPage(ignoringCache: false)
    }

    @IBAction private func retryTapped(_ sender: UIButton) {
        if case .empty = state, filter.isActive {
            filter = .empty
            updateFilterButton()
        }
        loadFirstPage(ignoringCache: true)
    }

    @IBAction private func filterTapped(_ sender: UIBarButtonItem) {
        guard let filterController = instantiateModalRoot(StoryboardID.filterNavigation, as: FilterViewController.self),
              let navigation = filterController.navigationController else { return }
        filterController.configure(filter: filter)
        // Данные назад — через замыкание.
        filterController.onApply = { [weak self] newFilter in
            guard let self = self, newFilter != self.filter else { return }
            self.filter = newFilter
            self.updateFilterButton()
            self.loadFirstPage(ignoringCache: false)
        }
        present(navigation, animated: true)
    }

    @objc private func handleRefresh() {
        loadFirstPage(ignoringCache: true)
    }

    // MARK: - Loading

    private func loadFirstPage(ignoringCache: Bool) {
        requestToken += 1
        let token = requestToken
        isLoadingPage = true
        if tableView.refreshControl?.isRefreshing != true {
            state = .loading
        }

        service.fetchLaunches(feed: feed, filter: filter, offset: 0, ignoringCache: ignoringCache) { [weak self] result in
            guard let self = self, token == self.requestToken else { return }
            self.isLoadingPage = false
            self.tableView.refreshControl?.endRefreshing()

            switch result {
            case .success(let page):
                self.apply(page, replacing: true)
                self.state = page.launches.isEmpty ? .empty(self.feed.emptyTitle) : .loaded
                if !page.launches.isEmpty {
                    self.tableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: false)
                }
            case .failure(.cancelled):
                break
            case .failure(let error):
                self.state = .error(error.userMessage)
            }
        }
    }

    private func loadNextPage() {
        guard hasMore, !isLoadingPage, state == .loaded else { return }
        let token = requestToken
        isLoadingPage = true
        tableView.tableFooterView = footerSpinner
        footerSpinner.startAnimating()

        service.fetchLaunches(feed: feed, filter: filter, offset: launches.count, ignoringCache: false) { [weak self] result in
            guard let self = self, token == self.requestToken else { return }
            self.isLoadingPage = false
            self.footerSpinner.stopAnimating()
            self.tableView.tableFooterView = nil

            switch result {
            case .success(let page):
                self.apply(page, replacing: false)
            case .failure(let error):
                // Список уже на экране — не прячем его, а показываем алерт и
                // останавливаем подгрузку до следующего обновления.
                self.hasMore = false
                self.showAlert(title: L10n.text("list.loadMoreFailed"), message: error.userMessage)
            }
        }
    }

    private func apply(_ page: LaunchPage, replacing: Bool) {
        if replacing {
            launches = page.launches
        } else {
            let knownIDs = Set(launches.map(\.id))
            launches += page.launches.filter { !knownIDs.contains($0.id) }
        }
        totalCount = page.totalCount
        hasMore = page.hasMore
        isFromBackupServer = page.isFromBackupServer
        FavoritesStore.shared.refresh(with: page.launches)
        tableView.reloadData()
        updateSummary()
    }

    // MARK: - Rendering

    private func render() {
        switch state {
        case .loading:
            tableView.isHidden = true
            messageView.isHidden = true
            loadingView.isHidden = false
            activityIndicator.startAnimating()
            summaryLabel.text = L10n.text("list.loading")
        case .loaded:
            tableView.isHidden = false
            messageView.isHidden = true
            loadingView.isHidden = true
            activityIndicator.stopAnimating()
            updateSummary()
        case .empty(let title):
            showMessage(systemImage: "magnifyingglass",
                        title: title,
                        text: L10n.text(filter.isActive ? "list.empty.filtered" : "list.empty.later"),
                        buttonTitle: L10n.text(filter.isActive ? "list.resetFilters" : "list.refresh"))
        case .error(let message):
            showMessage(systemImage: "wifi.exclamationmark",
                        title: L10n.text("list.error.title"),
                        text: message,
                        buttonTitle: L10n.text("list.retry"))
        }
    }

    private func showMessage(systemImage: String, title: String, text: String, buttonTitle: String) {
        tableView.isHidden = true
        loadingView.isHidden = true
        activityIndicator.stopAnimating()
        messageView.isHidden = false
        messageImageView.image = UIImage(systemName: systemImage)
        messageTitleLabel.text = title
        messageTextLabel.text = text
        retryButton.applyFilledStyle(title: buttonTitle, systemImage: "arrow.clockwise")
        summaryLabel.text = nil
    }

    private func updateSummary() {
        guard state == .loaded else { return }
        var text = L10n.plural("list.count", count: totalCount)
        if feed == .upcoming, let next = launches.first(where: \.canShowCountdown) {
            let relative = RelativeDateTimeFormatter.launch.localizedString(for: next.net, relativeTo: Date())
            text += L10n.format("list.next", relative)
        } else if feed == .now {
            text += L10n.text("list.lastDay")
        }
        if isFromBackupServer {
            text += "\n" + L10n.text("list.backupServer")
        }
        summaryLabel.text = text
    }

    private func updateFilterButton() {
        let name = filter.isActive
            ? "line.3.horizontal.decrease.circle.fill"
            : "line.3.horizontal.decrease.circle"
        filterBarButton.image = UIImage(systemName: name)
        filterBarButton.accessibilityLabel = filter.isActive
            ? L10n.format("list.filtersCount", "\(filter.activeCount)")
            : L10n.text("list.filters")
    }

    /// Раз в 30 секунд обновляем «через 2 часа» в видимых ячейках.
    private func startScheduleTimer() {
        scheduleTimer?.invalidate()
        scheduleTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            self?.refreshVisibleSchedules()
        }
    }

    private func refreshVisibleSchedules() {
        for case let cell as LaunchCell in tableView.visibleCells {
            guard let indexPath = tableView.indexPath(for: cell), launches.indices.contains(indexPath.row) else {
                continue
            }
            cell.updateSchedule(launches[indexPath.row].scheduleText)
        }
        updateSummary()
    }
}

// MARK: - UITableViewDataSource

extension LaunchListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        launches.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: LaunchCell.reuseIdentifier, for: indexPath) as! LaunchCell
        cell.configure(with: launches[indexPath.row])
        return cell
    }
}

// MARK: - UITableViewDelegate

extension LaunchListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        showLaunchDetail(launches[indexPath.row])
    }

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if indexPath.row >= launches.count - 3 {
            loadNextPage()
        }
    }
}

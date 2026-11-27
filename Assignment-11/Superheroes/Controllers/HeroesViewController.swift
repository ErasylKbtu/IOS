import UIKit

/// List screen: a UITableView inside a UINavigationController, titled "Heroes".
final class HeroesViewController: UIViewController {

    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!

    private var heroes: [Hero] = []
    private var filteredHeroes: [Hero] = []
    private let searchController = UISearchController(searchResultsController: nil)

    private var isFiltering: Bool {
        let query = searchController.searchBar.text?.trimmingCharacters(in: .whitespaces) ?? ""
        return searchController.isActive && !query.isEmpty
    }

    /// The array the table is currently showing (all heroes or search results).
    private var visibleHeroes: [Hero] {
        isFiltering ? filteredHeroes : heroes
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Heroes"
        navigationController?.navigationBar.prefersLargeTitles = true
        setupTableView()
        setupSearch()
        loadHeroes()   // loaded once, when the screen opens
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let selected = tableView.indexPathForSelectedRow {
            tableView.deselectRow(at: selected, animated: animated)
        }
    }

    // MARK: - Setup

    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 76
        tableView.separatorStyle = .none
        tableView.contentInset = UIEdgeInsets(top: 6, left: 0, bottom: 16, right: 0)
    }

    private func setupSearch() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search heroes"
        // Hero names are proper names: don't let iOS "fix" them.
        searchController.searchBar.autocorrectionType = .no
        searchController.searchBar.autocapitalizationType = .none
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = true
        definesPresentationContext = true
    }

    // MARK: - Networking

    /// URLSession → JSON → [Hero] (Codable) → main thread → reloadData() → cellForRowAt.
    private func loadHeroes() {
        activityIndicator.startAnimating()

        HeroService.shared.fetchAllHeroes { [weak self] result in
            // We are on a background thread here.
            // UIKit may only be used from the main thread, so we switch to it.
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.activityIndicator.stopAnimating()

                switch result {
                case .success(let heroes):
                    self.heroes = heroes
                    self.searchController.searchBar.placeholder = "Search \(heroes.count) heroes"
                    self.tableView.reloadData()
                case .failure(let error):
                    self.showError(error)
                }
            }
        }
    }

    private func showError(_ error: Error) {
        let alert = UIAlertController(title: "Couldn't load heroes",
                                      message: error.localizedDescription,
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Try again", style: .default) { [weak self] _ in
            self?.loadHeroes()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    // MARK: - Navigation

    /// Passes the already downloaded hero forward. The detail screen does NOT download it again.
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == "showHeroDetail",
              let detail = segue.destination as? HeroDetailViewController,
              let cell = sender as? UITableViewCell,
              let indexPath = tableView.indexPath(for: cell),
              visibleHeroes.indices.contains(indexPath.row) else { return }

        detail.hero = visibleHeroes[indexPath.row]
    }
}

// MARK: - UITableViewDataSource

extension HeroesViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        visibleHeroes.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: HeroCell.reuseIdentifier,
                                                       for: indexPath) as? HeroCell else {
            return UITableViewCell()
        }
        cell.configure(with: visibleHeroes[indexPath.row])
        return cell
    }
}

// MARK: - UITableViewDelegate

extension HeroesViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // The push itself is the "showHeroDetail" segue from the storyboard cell.
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

// MARK: - Search

extension HeroesViewController: UISearchResultsUpdating {

    func updateSearchResults(for searchController: UISearchController) {
        let query = searchController.searchBar.text?.trimmingCharacters(in: .whitespaces) ?? ""
        filteredHeroes = heroes.filter { hero in
            hero.name.localizedCaseInsensitiveContains(query)
                || (Clean.text(hero.biography?.fullName)?.localizedCaseInsensitiveContains(query) ?? false)
        }
        tableView.reloadData()
    }
}

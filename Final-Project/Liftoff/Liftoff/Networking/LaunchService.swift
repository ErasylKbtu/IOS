import Foundation

/// Одна страница ленты запусков.
struct LaunchPage {
    let launches: [Launch]
    let totalCount: Int
    let hasMore: Bool
    /// `true`, если основной сервер упёрся в лимит и данные пришли с запасного.
    let isFromBackupServer: Bool
}

/// Источник запусков. Экраны зависят от протокола, а не от конкретного класса.
protocol LaunchProviding {
    func fetchLaunches(feed: LaunchFeed,
                       filter: LaunchFilter,
                       offset: Int,
                       ignoringCache: Bool,
                       completion: @escaping (Result<LaunchPage, NetworkError>) -> Void)
}

final class LaunchService: LaunchProviding {
    static let shared = LaunchService()

    private let client: NetworkClient
    /// До этого момента сразу ходим на запасной сервер, чтобы не тратить попытки на 429.
    private var useBackupUntil: Date?

    init(client: NetworkClient = .shared) {
        self.client = client
    }

    // MARK: - LaunchProviding

    func fetchLaunches(feed: LaunchFeed,
                       filter: LaunchFilter,
                       offset: Int,
                       ignoringCache: Bool,
                       completion: @escaping (Result<LaunchPage, NetworkError>) -> Void) {
        let server: LaunchAPI.Server
        if let until = useBackupUntil, until > Date() {
            server = .development
        } else {
            server = .production
        }
        fetch(feed: feed, filter: filter, offset: offset, server: server,
              ignoringCache: ignoringCache, completion: completion)
    }

    // MARK: - Private

    private func fetch(feed: LaunchFeed,
                       filter: LaunchFilter,
                       offset: Int,
                       server: LaunchAPI.Server,
                       ignoringCache: Bool,
                       completion: @escaping (Result<LaunchPage, NetworkError>) -> Void) {
        guard let url = LaunchAPI.launchesURL(feed: feed, filter: filter, offset: offset, server: server) else {
            completion(.failure(.invalidURL))
            return
        }

        client.get(LaunchListResponseDTO.self, from: url, ignoringCache: ignoringCache) { [weak self] result in
            switch result {
            case .success(let response):
                let page = LaunchPage(
                    launches: response.results.compactMap { $0.toDomain() },
                    totalCount: response.count,
                    hasMore: response.next != nil,
                    isFromBackupServer: server == .development
                )
                completion(.success(page))
            case .failure(.rateLimited(let retryAfter)) where server == .production:
                // Лимит исчерпан — повторяем тот же запрос на запасном сервере.
                self?.useBackupUntil = Date().addingTimeInterval(TimeInterval(retryAfter ?? 900))
                self?.fetch(feed: feed, filter: filter, offset: offset, server: .development,
                            ignoringCache: ignoringCache, completion: completion)
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}

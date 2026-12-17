import Foundation

/// Универсальный GET-клиент: URLSession + Codable.
/// Отвечает только за сеть — ничего не знает про экраны и UIKit.
final class NetworkClient {
    static let shared = NetworkClient()

    // MARK: - Private properties

    private struct CachedResponse {
        let data: Data
        let date: Date
    }

    private let session: URLSession
    private let decoder = JSONDecoder()
    private let userAgent = "Liftoff-iOS/1.0 (student project)"
    /// Launch Library 2 даёт всего 15 запросов в час, поэтому ответы кешируются на 10 минут.
    private let cacheLifetime: TimeInterval = 600
    /// Читается и пишется только на главном потоке.
    private var cache: [URL: CachedResponse] = [:]

    init(session: URLSession = .shared) {
        self.session = session
    }

    // MARK: - Public

    /// Загружает и декодирует JSON. `completion` всегда вызывается на главном потоке.
    func get<T: Decodable>(_ type: T.Type,
                           from url: URL,
                           ignoringCache: Bool = false,
                           completion: @escaping (Result<T, NetworkError>) -> Void) {
        if !ignoringCache, let cached = cache[url], Date().timeIntervalSince(cached.date) < cacheLifetime {
            decode(type, from: cached.data, url: nil, completion: completion)
            return
        }

        var request = URLRequest(url: url, timeoutInterval: 20)
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        session.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            switch self.validate(data: data, response: response, error: error) {
            case .success(let data):
                self.decode(T.self, from: data, url: url, completion: completion)
            case .failure(let networkError):
                DispatchQueue.main.async { completion(.failure(networkError)) }
            }
        }.resume()
    }

    // MARK: - Private

    private func validate(data: Data?, response: URLResponse?, error: Error?) -> Result<Data, NetworkError> {
        if let urlError = error as? URLError {
            return .failure(NetworkError(urlError: urlError))
        }
        if error != nil {
            return .failure(.unknown)
        }
        guard let httpResponse = response as? HTTPURLResponse else {
            return .failure(.unknown)
        }
        switch httpResponse.statusCode {
        case 200..<300:
            guard let data = data, !data.isEmpty else { return .failure(.emptyResponse) }
            return .success(data)
        case 429:
            return .failure(.rateLimited(retryAfter: retryAfterSeconds(response: httpResponse, data: data)))
        default:
            return .failure(.server(statusCode: httpResponse.statusCode))
        }
    }

    /// Декодирует на фоне, результат и запись в кеш — на главном потоке.
    /// `url == nil` означает, что данные уже из кеша и сохранять их не нужно.
    private func decode<T: Decodable>(_ type: T.Type,
                                      from data: Data,
                                      url: URL?,
                                      completion: @escaping (Result<T, NetworkError>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            let result: Result<T, NetworkError>
            do {
                result = .success(try self.decoder.decode(T.self, from: data))
            } catch {
                result = .failure(.decoding)
            }
            DispatchQueue.main.async {
                if case .success = result, let url = url {
                    self.cache[url] = CachedResponse(data: data, date: Date())
                }
                completion(result)
            }
        }
    }

    /// Сколько секунд ждать после ошибки 429: заголовок `Retry-After`
    /// или число из тела ответа вида «Expected available in 1234 seconds.»
    private func retryAfterSeconds(response: HTTPURLResponse, data: Data?) -> Int? {
        if let header = response.value(forHTTPHeaderField: "Retry-After"), let seconds = Int(header) {
            return seconds
        }
        guard let data = data, let body = try? decoder.decode(ThrottleResponseDTO.self, from: data) else {
            return nil
        }
        return body.detail
            .components(separatedBy: CharacterSet.decimalDigits.inverted)
            .compactMap { Int($0) }
            .first
    }
}

/// Тело ответа 429 от Launch Library 2.
private struct ThrottleResponseDTO: Decodable {
    let detail: String
}

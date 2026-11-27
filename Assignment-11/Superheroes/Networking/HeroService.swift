import Foundation

enum HeroServiceError: LocalizedError {
    case badStatus(Int)
    case noData

    var errorDescription: String? {
        switch self {
        case .badStatus(let code): return "The server answered with status \(code)."
        case .noData: return "The server sent an empty response."
        }
    }
}

/// Loads every hero with ONE request. There is no pagination in this API.
final class HeroService {
    static let shared = HeroService()

    private let allHeroesURL = URL(string: "https://cdn.jsdelivr.net/gh/akabab/superhero-api@0.3.0/api/all.json")!

    /// The completion handler is called on a BACKGROUND thread (URLSession's queue).
    /// The caller must switch to DispatchQueue.main before touching UIKit.
    func fetchAllHeroes(completion: @escaping (Result<[Hero], Error>) -> Void) {
        let task = URLSession.shared.dataTask(with: allHeroesURL) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                completion(.failure(HeroServiceError.badStatus(http.statusCode)))
                return
            }
            guard let data = data else {
                completion(.failure(HeroServiceError.noData))
                return
            }
            do {
                // Each hero is decoded on its own: one broken hero is skipped
                // instead of failing the whole list.
                let decoded = try JSONDecoder().decode([LossyDecodable<Hero>].self, from: data)
                completion(.success(decoded.compactMap { $0.value }))
            } catch {
                completion(.failure(error))
            }
        }
        task.resume()
    }
}

/// Wraps a value whose decoding may fail. A failure gives nil instead of an error.
struct LossyDecodable<Value: Decodable>: Decodable {
    let value: Value?

    init(from decoder: Decoder) throws {
        value = try? Value(from: decoder)
    }
}

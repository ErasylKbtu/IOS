import Foundation

/// Ошибки сети. `userMessage` — готовый текст для экрана ошибки.
enum NetworkError: Error, Equatable {
    case invalidURL
    case noConnection
    case timeout
    case cancelled
    case rateLimited(retryAfter: Int?)
    case server(statusCode: Int)
    case emptyResponse
    case decoding
    case unknown

    init(urlError: URLError) {
        switch urlError.code {
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed, .cannotFindHost, .cannotConnectToHost:
            self = .noConnection
        case .timedOut:
            self = .timeout
        case .cancelled:
            self = .cancelled
        default:
            self = .unknown
        }
    }

    var userMessage: String {
        switch self {
        case .invalidURL:
            return L10n.text("error.invalidURL")
        case .noConnection:
            return L10n.text("error.noConnection")
        case .timeout:
            return L10n.text("error.timeout")
        case .cancelled:
            return L10n.text("error.cancelled")
        case .rateLimited(let retryAfter):
            guard let seconds = retryAfter else {
                return L10n.text("error.rateLimited")
            }
            let minutes = max(1, Int((Double(seconds) / 60).rounded(.up)))
            return L10n.format("error.rateLimitedMinutes", "\(minutes)")
        case .server(let statusCode):
            return L10n.format("error.server", "\(statusCode)")
        case .emptyResponse:
            return L10n.text("error.emptyResponse")
        case .decoding:
            return L10n.text("error.decoding")
        case .unknown:
            return L10n.text("error.unknown")
        }
    }
}

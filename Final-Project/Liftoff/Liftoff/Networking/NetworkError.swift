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
            return "Неверный адрес запроса."
        case .noConnection:
            return "Нет подключения к интернету. Проверьте сеть и попробуйте ещё раз."
        case .timeout:
            return "Сервер долго не отвечает. Попробуйте ещё раз."
        case .cancelled:
            return "Запрос отменён."
        case .rateLimited(let retryAfter):
            guard let seconds = retryAfter else {
                return "Лимит запросов к API исчерпан. Попробуйте позже."
            }
            let minutes = max(1, Int((Double(seconds) / 60).rounded(.up)))
            return "Лимит запросов к API исчерпан. Попробуйте через \(minutes) мин."
        case .server(let statusCode):
            return "Ошибка сервера (код \(statusCode)). Попробуйте позже."
        case .emptyResponse:
            return "Сервер вернул пустой ответ."
        case .decoding:
            return "Не удалось прочитать данные сервера."
        case .unknown:
            return "Что-то пошло не так. Попробуйте ещё раз."
        }
    }
}

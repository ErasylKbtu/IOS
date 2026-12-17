import Foundation

/// Адреса Launch Library 2 (The Space Devs). Документация: https://ll.thespacedevs.com/docs/
/// API бесплатный и без ключа.
enum LaunchAPI {
    enum Server {
        /// Живые данные, лимит 15 запросов в час.
        case production
        /// Зеркало без лимита, данные могут отставать. Используется как запасной сервер.
        case development

        var baseURL: String {
            switch self {
            case .production: return "https://ll.thespacedevs.com/2.3.0/"
            case .development: return "https://lldev.thespacedevs.com/2.3.0/"
            }
        }
    }

    static let pageSize = 15

    /// `mode=detailed` сразу возвращает ракету, миссию, площадку и `vid_urls`,
    /// поэтому экрану деталей не нужен отдельный запрос (экономим лимит).
    static func launchesURL(feed: LaunchFeed, filter: LaunchFilter, offset: Int, server: Server) -> URL? {
        var components = URLComponents(string: server.baseURL + feed.path)
        components?.queryItems = [
            URLQueryItem(name: "mode", value: "detailed"),
            URLQueryItem(name: "limit", value: "\(pageSize)"),
            URLQueryItem(name: "offset", value: "\(offset)")
        ] + feed.queryItems() + filter.queryItems
        return components?.url
    }
}

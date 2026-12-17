import Foundation

/// MyMemory — бесплатный API перевода без ключа: https://mymemory.translated.net/doc/spec.php
/// Ограничения: до 500 символов в одном запросе и 5000 символов в день без регистрации.
enum TranslationAPI {
    /// С запасом от лимита в 500 символов.
    static let maxQueryLength = 450

    /// `GET https://api.mymemory.translated.net/get?q=...&langpair=en|ru`
    static func url(text: String, to language: AppLanguage) -> URL? {
        guard var components = URLComponents(string: "https://api.mymemory.translated.net/get") else { return nil }
        components.queryItems = [
            URLQueryItem(name: "q", value: text),
            URLQueryItem(name: "langpair", value: "en|\(language.rawValue)")
        ]
        // «+» в query сервер прочитает как пробел, поэтому кодируем его сами.
        let query = components.percentEncodedQuery ?? ""
        components.percentEncodedQuery = query.replacingOccurrences(of: "+", with: "%2B")
        return components.url
    }
}

/// Ответ MyMemory. Когда дневной лимит исчерпан, API всё равно отвечает кодом 200,
/// но с `quotaFinished: true` и предупреждением вместо перевода.
struct TranslationResponseDTO: Decodable {
    let responseData: TranslationDataDTO
    let quotaFinished: Bool?
    let responseDetails: String?

    var translatedText: String? {
        let text = responseData.translatedText
        guard quotaFinished != true,
              (responseDetails ?? "").isEmpty,
              !text.isEmpty,
              !text.hasPrefix("MYMEMORY WARNING") else {
            return nil
        }
        return text
    }
}

struct TranslationDataDTO: Decodable {
    let translatedText: String
}

import Foundation

/// Переводит английские тексты из Launch Library 2 (описания миссий и ракет, хронологию старта)
/// на язык интерфейса через MyMemory. Переводы сохраняются в UserDefaults, чтобы один и тот же
/// текст не тратил дневной лимит API второй раз.
final class TranslationService {
    static let shared = TranslationService()

    private let client: NetworkClient
    private let defaults: UserDefaults
    private let storageKey = "liftoff.translations.v1"
    private let cacheLimit = 300
    private var cache: [String: String]

    init(client: NetworkClient = .shared, defaults: UserDefaults = .standard) {
        self.client = client
        self.defaults = defaults
        cache = defaults.dictionary(forKey: storageKey) as? [String: String] ?? [:]
    }

    // MARK: - Public

    /// Отдаёт перевод на текущий язык. Если язык английский, нет сети или кончился лимит —
    /// отдаёт исходный текст, то есть экран просто остаётся на английском. Вызывается на главном потоке.
    func translate(_ text: String, completion: @escaping (String) -> Void) {
        let language = AppLanguage.current
        let source = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard language != .english, !source.isEmpty else {
            completion(text)
            return
        }
        let cacheKey = "\(language.rawValue)|\(source)"
        if let cached = cache[cacheKey] {
            completion(cached)
            return
        }

        let chunks = Self.chunks(of: source, maxLength: TranslationAPI.maxQueryLength)
        var parts = [String?](repeating: nil, count: chunks.count)
        let group = DispatchGroup()
        for (index, chunk) in chunks.enumerated() {
            guard let url = TranslationAPI.url(text: chunk.text, to: language) else { continue }
            group.enter()
            client.get(TranslationResponseDTO.self, from: url) { result in
                if case .success(let response) = result {
                    parts[index] = response.translatedText.map(Self.decodingEntities)
                }
                group.leave()
            }
        }
        group.notify(queue: .main) { [weak self] in
            let translated = parts.compactMap { $0 }
            guard translated.count == chunks.count else {
                completion(text)
                return
            }
            let result = zip(translated, chunks).map { $0 + $1.separator }.joined()
                .trimmingCharacters(in: .whitespacesAndNewlines)
            self?.store(result, for: cacheKey)
            completion(result)
        }
    }

    // MARK: - Chunks

    struct Chunk: Equatable {
        let text: String
        /// Чем кусок отделялся от следующего: пробел или перенос строки (у хронологии).
        let separator: String
    }

    /// Режет текст на куски не длиннее `maxLength` по границам предложений и строк.
    static func chunks(of text: String, maxLength: Int) -> [Chunk] {
        var sentences: [String] = []
        var sentence = ""
        for character in text {
            sentence.append(character)
            if ".!?\n".contains(character) {
                sentences.append(sentence)
                sentence = ""
            }
        }
        if !sentence.isEmpty {
            sentences.append(sentence)
        }

        var chunks: [Chunk] = []
        var current = ""
        func flush() {
            let trimmed = current.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                chunks.append(Chunk(text: trimmed, separator: current.hasSuffix("\n") ? "\n" : " "))
            }
            current = ""
        }
        for sentence in sentences {
            if current.count + sentence.count > maxLength {
                flush()
            }
            // Одно предложение длиннее лимита — режем по словам.
            if sentence.count > maxLength {
                for word in sentence.split(separator: " ") {
                    if current.count + word.count + 1 > maxLength {
                        flush()
                    }
                    current += word + " "
                }
                continue
            }
            current += sentence
        }
        flush()
        return chunks
    }

    // MARK: - Private

    private func store(_ translation: String, for key: String) {
        if cache.count >= cacheLimit {
            cache.removeAll()
        }
        cache[key] = translation
        defaults.set(cache, forKey: storageKey)
    }

    /// MyMemory иногда возвращает HTML-сущности: `&#39;` вместо апострофа.
    private static func decodingEntities(_ text: String) -> String {
        [("&#39;", "'"), ("&quot;", "\""), ("&lt;", "<"), ("&gt;", ">"), ("&amp;", "&")]
            .reduce(text) { $0.replacingOccurrences(of: $1.0, with: $1.1) }
    }
}

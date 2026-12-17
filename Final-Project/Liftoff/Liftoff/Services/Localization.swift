import Foundation

/// Язык интерфейса. Выбирается на вкладке «Настройки» и хранится в UserDefaults.
enum AppLanguage: String, CaseIterable {
    case kazakh = "kk"
    case russian = "ru"
    case english = "en"

    /// Название языка на нём самом — так его узнает любой пользователь.
    var nativeName: String {
        switch self {
        case .kazakh: return "Қазақша"
        case .russian: return "Русский"
        case .english: return "English"
        }
    }

    var locale: Locale {
        switch self {
        case .kazakh: return Locale(identifier: "kk_KZ")
        case .russian: return Locale(identifier: "ru_RU")
        case .english: return Locale(identifier: "en_US")
        }
    }

    // MARK: - Current language

    private static let storageKey = "liftoff.language"
    private static var cachedCurrent: AppLanguage?

    /// По умолчанию — русский. Смена языка рассылает `.appLanguageDidChange`.
    static var current: AppLanguage {
        get {
            if let language = cachedCurrent {
                return language
            }
            let saved = UserDefaults.standard.string(forKey: storageKey).flatMap(AppLanguage.init(rawValue:))
            let language = saved ?? .russian
            cachedCurrent = language
            return language
        }
        set {
            guard newValue != current else { return }
            cachedCurrent = newValue
            UserDefaults.standard.set(newValue.rawValue, forKey: storageKey)
            NotificationCenter.default.post(name: .appLanguageDidChange, object: nil)
        }
    }
}

extension Notification.Name {
    static let appLanguageDidChange = Notification.Name("liftoff.appLanguageDidChange")
}

/// Тексты интерфейса из `Localizable.strings` выбранного языка (ru.lproj, kk.lproj, en.lproj).
/// Язык меняется внутри приложения, поэтому берём строки не из системного языка, а из нужной папки .lproj.
enum L10n {
    private static var bundles: [AppLanguage: Bundle] = [:]
    private static let missing = "\u{1}missing"

    /// Перевод по ключу. Если ключа нет — сам ключ (так пропуск сразу видно на экране).
    static func text(_ key: String) -> String {
        lookup(key) ?? key
    }

    /// `nil`, если перевода нет: например, для нового типа орбиты, которого нет в словаре.
    static func lookup(_ key: String) -> String? {
        let value = bundle(for: AppLanguage.current).localizedString(forKey: key, value: missing, table: nil)
        return value == missing ? nil : value
    }

    /// Строка с подстановками: `"%1$@ из %2$@"`. Порядок слов в языках разный, поэтому номера.
    static func format(_ key: String, _ arguments: String...) -> String {
        String(format: text(key), locale: AppLanguage.current.locale, arguments: arguments)
    }

    /// Число со словом в правильной форме: «5 запусков», «5 launches», «5 ұшырылым».
    /// В таблице для каждого ключа есть формы `.one`, `.few` и `.many`.
    static func plural(_ key: String, count: Int) -> String {
        format("\(key).\(pluralForm(for: count))", "\(count)")
    }

    /// Правила разные: в русском три формы, в английском две, в казахском после числа одна.
    static func pluralForm(for count: Int) -> String {
        switch AppLanguage.current {
        case .kazakh:
            return "many"
        case .english:
            return count == 1 ? "one" : "many"
        case .russian:
            let lastTwo = count % 100
            let last = count % 10
            if (11...14).contains(lastTwo) { return "many" }
            if last == 1 { return "one" }
            if (2...4).contains(last) { return "few" }
            return "many"
        }
    }

    private static func bundle(for language: AppLanguage) -> Bundle {
        if let bundle = bundles[language] {
            return bundle
        }
        let bundle = Bundle.main.path(forResource: language.rawValue, ofType: "lproj").flatMap(Bundle.init(path:))
            ?? Bundle.main
        bundles[language] = bundle
        return bundle
    }
}

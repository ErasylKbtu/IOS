import UIKit

// Перевод подписей из storyboard. В Interface Builder у подписи задаётся
// User Defined Runtime Attribute `l10nKey`, и при загрузке экрана текст
// берётся из Localizable.strings выбранного языка.

extension UILabel {
    @IBInspectable var l10nKey: String? {
        get { nil }
        set { text = newValue.map(L10n.text) }
    }

    /// Текст из API (он на английском): показываем сразу, а когда придёт перевод — заменяем.
    func setTranslatedText(_ original: String?, placeholderKey: String) {
        guard let original = original, !original.isEmpty else {
            text = L10n.text(placeholderKey)
            return
        }
        text = original
        TranslationService.shared.translate(original) { [weak self] translated in
            self?.text = translated
        }
    }
}

extension UISegmentedControl {
    /// Ключи сегментов через запятую: `feed.upcoming,feed.past`.
    @IBInspectable var l10nKeys: String? {
        get { nil }
        set {
            let keys = (newValue ?? "").split(separator: ",").map(String.init)
            for (index, key) in keys.enumerated() where index < numberOfSegments {
                setTitle(L10n.text(key), forSegmentAt: index)
            }
        }
    }
}

extension UITextField {
    @IBInspectable var l10nPlaceholderKey: String? {
        get { nil }
        set { placeholder = newValue.map(L10n.text) }
    }
}

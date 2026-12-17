import UIKit

extension UIView {
    /// Белая карточка со скруглением — одна и та же в ячейке и на экране деталей.
    func applyCardStyle(cornerRadius: CGFloat = 16) {
        backgroundColor = .secondarySystemGroupedBackground
        layer.cornerRadius = cornerRadius
        layer.cornerCurve = .continuous
        layer.masksToBounds = true
    }
}

extension UILabel {
    /// Цветной бейдж статуса: «Go», «TBD», «Успех».
    func applyStatusStyle(_ status: LaunchStatus) {
        text = status.title
        textColor = status.color
        backgroundColor = status.color.withAlphaComponent(0.15)
        layer.cornerRadius = 6
        layer.masksToBounds = true
    }
}

extension UIButton {
    /// Основная кнопка (iOS 15 `UIButton.Configuration`).
    func applyFilledStyle(title: String, systemImage: String? = nil, color: UIColor = .systemBlue) {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.baseBackgroundColor = color
        configuration.cornerStyle = .large
        configuration.buttonSize = .large
        if let systemImage = systemImage {
            configuration.image = UIImage(systemName: systemImage)
            configuration.imagePadding = 8
        }
        self.configuration = configuration
    }

    /// Кнопка-ссылка внутри карточки: «Подробнее о миссии ›».
    func applyLinkStyle(title: String) {
        var configuration = UIButton.Configuration.plain()
        configuration.title = title
        configuration.image = UIImage(systemName: "chevron.right")
        configuration.imagePlacement = .trailing
        configuration.imagePadding = 4
        configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(textStyle: .footnote)
        configuration.contentInsets = .zero
        self.configuration = configuration
        contentHorizontalAlignment = .leading
    }

    /// Второстепенная кнопка.
    func applyTintedStyle(title: String, systemImage: String? = nil) {
        var configuration = UIButton.Configuration.tinted()
        configuration.title = title
        configuration.cornerStyle = .large
        configuration.buttonSize = .large
        if let systemImage = systemImage {
            configuration.image = UIImage(systemName: systemImage)
            configuration.imagePadding = 8
        }
        self.configuration = configuration
    }
}

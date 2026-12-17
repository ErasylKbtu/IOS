import UIKit
import Kingfisher

// Kingfisher (SPM) импортируется только здесь: если библиотеку заменить,
// менять придётся один файл.

extension UIImageView {
    static let launchPlaceholder = UIImage(systemName: "photo")

    /// Загружает картинку с кешем и плавным появлением.
    /// Kingfisher привязывает загрузку к конкретному imageView, поэтому
    /// при переиспользовании ячейки старая картинка не «прилетит» в новую строку.
    func setLaunchImage(_ url: URL?) {
        kf.indicatorType = .activity
        kf.setImage(
            with: url,
            placeholder: UIImageView.launchPlaceholder,
            options: [.transition(.fade(0.25)), .cacheOriginalImage]
        )
    }

    /// Отменяет загрузку — вызывается в `prepareForReuse`.
    func cancelLaunchImage() {
        kf.cancelDownloadTask()
        image = UIImageView.launchPlaceholder
    }
}

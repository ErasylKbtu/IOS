import UIKit

/// UILabel с внутренними отступами — для бейджей «Go», «TBD», «🔔 1 ч».
/// Класс указан в storyboard/XIB (Custom Class), размеры задаёт intrinsicContentSize.
final class PaddingLabel: UILabel {
    var insets = UIEdgeInsets(top: 3, left: 8, bottom: 3, right: 8) {
        didSet { invalidateIntrinsicContentSize() }
    }

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + insets.left + insets.right,
                      height: size.height + insets.top + insets.bottom)
    }
}

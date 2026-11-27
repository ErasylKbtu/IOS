import UIKit

extension UIImage {
    /// Returns the first SF Symbol from the list that exists on this iOS version.
    static func symbol(_ names: [String],
                       pointSize: CGFloat = 17,
                       weight: UIImage.SymbolWeight = .semibold) -> UIImage? {
        let configuration = UIImage.SymbolConfiguration(pointSize: pointSize, weight: weight)
        for name in names {
            if let image = UIImage(systemName: name, withConfiguration: configuration) {
                return image
            }
        }
        return nil
    }
}

extension UIView {
    /// Adds a subview and pins it to all four edges with the given insets.
    func addPinnedSubview(_ subview: UIView, insets: UIEdgeInsets = .zero) {
        subview.translatesAutoresizingMaskIntoConstraints = false
        addSubview(subview)
        NSLayoutConstraint.activate([
            subview.topAnchor.constraint(equalTo: topAnchor, constant: insets.top),
            subview.leadingAnchor.constraint(equalTo: leadingAnchor, constant: insets.left),
            trailingAnchor.constraint(equalTo: subview.trailingAnchor, constant: insets.right),
            bottomAnchor.constraint(equalTo: subview.bottomAnchor, constant: insets.bottom)
        ])
    }
}

extension UIStackView {
    convenience init(_ views: [UIView],
                     axis: NSLayoutConstraint.Axis,
                     spacing: CGFloat = 0,
                     alignment: UIStackView.Alignment = .fill) {
        self.init(arrangedSubviews: views)
        self.axis = axis
        self.spacing = spacing
        self.alignment = alignment
    }
}

extension UILabel {
    convenience init(text: String?, font: UIFont, color: UIColor, lines: Int = 1) {
        self.init()
        self.text = text
        self.font = font
        self.textColor = color
        self.numberOfLines = lines
    }
}

extension UIFont {
    static func rounded(ofSize size: CGFloat, weight: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        guard let descriptor = base.fontDescriptor.withDesign(.rounded) else { return base }
        return UIFont(descriptor: descriptor, size: size)
    }
}

/// A rounded "card" that holds one content view with padding.
final class CardView: UIView {
    init(content: UIView, insets: UIEdgeInsets = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)) {
        super.init(frame: .zero)
        backgroundColor = .secondarySystemGroupedBackground
        layer.cornerRadius = 20
        layer.cornerCurve = .continuous
        addPinnedSubview(content, insets: insets)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

/// A label with inner padding, used for small "chips" like HERO / VILLAIN.
final class PaddedLabel: UILabel {
    var insets = UIEdgeInsets(top: 5, left: 10, bottom: 5, right: 10)

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + insets.left + insets.right,
                      height: size.height + insets.top + insets.bottom)
    }
}

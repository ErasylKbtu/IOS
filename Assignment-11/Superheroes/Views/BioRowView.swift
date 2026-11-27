import UIKit

/// One row of the biography list: icon, title and value.
/// Long values are cut to 2 lines; a tap expands or collapses them.
final class BioRowView: UIView {

    private let valueLabel = UILabel()
    private let chevronView = UIImageView()
    private let isExpandable: Bool
    private var isExpanded = false
    private let collapsedLines = 2

    init(title: String, symbolNames: [String], value: String?, accent: UIColor = .systemIndigo, valueColor: UIColor? = nil) {
        isExpandable = (value?.count ?? 0) > 70
        super.init(frame: .zero)

        let iconView = UIImageView(image: UIImage.symbol(symbolNames, pointSize: 14, weight: .semibold))
        iconView.tintColor = accent
        iconView.contentMode = .center
        iconView.backgroundColor = accent.withAlphaComponent(0.12)
        iconView.layer.cornerRadius = 9
        iconView.layer.cornerCurve = .continuous

        let titleLabel = UILabel(text: title, font: .systemFont(ofSize: 13, weight: .medium), color: .secondaryLabel)

        valueLabel.text = value ?? "Unknown"
        valueLabel.font = .systemFont(ofSize: 16, weight: .regular)
        valueLabel.textColor = value == nil ? .tertiaryLabel : (valueColor ?? .label)
        valueLabel.numberOfLines = isExpandable ? collapsedLines : 0

        chevronView.image = UIImage.symbol(["chevron.down"], pointSize: 12, weight: .semibold)
        chevronView.tintColor = .tertiaryLabel
        chevronView.contentMode = .center
        chevronView.isHidden = !isExpandable
        chevronView.setContentHuggingPriority(.required, for: .horizontal)

        let textStack = UIStackView([titleLabel, valueLabel], axis: .vertical, spacing: 2)
        let row = UIStackView([iconView, textStack, chevronView], axis: .horizontal, spacing: 12, alignment: .center)
        addPinnedSubview(row, insets: UIEdgeInsets(top: 12, left: 0, bottom: 12, right: 0))

        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 30),
            iconView.heightAnchor.constraint(equalToConstant: 30),
            chevronView.widthAnchor.constraint(equalToConstant: 16)
        ])

        isAccessibilityElement = true
        accessibilityLabel = "\(title): \(value ?? "Unknown")"
        if isExpandable {
            accessibilityTraits = .button
            addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(toggle)))
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @objc private func toggle() {
        isExpanded.toggle()
        UISelectionFeedbackGenerator().selectionChanged()
        UIView.animate(withDuration: 0.35,
                       delay: 0,
                       usingSpringWithDamping: 0.9,
                       initialSpringVelocity: 0.3,
                       options: [.allowUserInteraction],
                       animations: {
            self.valueLabel.numberOfLines = self.isExpanded ? 0 : self.collapsedLines
            self.chevronView.transform = self.isExpanded ? CGAffineTransform(rotationAngle: .pi) : .identity
            self.window?.layoutIfNeeded()
        })
    }
}

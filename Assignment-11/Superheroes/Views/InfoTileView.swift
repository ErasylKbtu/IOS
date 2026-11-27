import UIKit

/// A small card for one appearance property (Gender, Race, Height…).
/// If it has several values (e.g. "203 cm" and "6'8"), a tap flips between them.
final class InfoTileView: UIView {

    private let values: [String]
    private var index = 0

    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()
    private let hintLabel = UILabel()
    private let dotView = UIView()

    private var isInteractive: Bool { values.count > 1 }

    init(title: String,
         symbolNames: [String],
         tint: UIColor,
         values: [String],
         hint: String? = nil,
         dotColor: UIColor? = nil) {
        self.values = values
        super.init(frame: .zero)

        backgroundColor = .secondarySystemGroupedBackground
        layer.cornerRadius = 18
        layer.cornerCurve = .continuous

        iconView.image = UIImage.symbol(symbolNames, pointSize: 15, weight: .semibold)
        iconView.tintColor = tint
        iconView.contentMode = .center
        iconView.backgroundColor = tint.withAlphaComponent(0.14)
        iconView.layer.cornerRadius = 10
        iconView.layer.cornerCurve = .continuous

        titleLabel.text = title.uppercased()
        titleLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        titleLabel.textColor = .secondaryLabel

        valueLabel.font = .rounded(ofSize: 19, weight: .bold)
        valueLabel.numberOfLines = 2
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.7

        dotView.backgroundColor = dotColor
        dotView.layer.cornerRadius = 6
        dotView.layer.borderWidth = 1
        dotView.layer.borderColor = UIColor.black.withAlphaComponent(0.12).cgColor
        dotView.isHidden = dotColor == nil || values.isEmpty

        hintLabel.text = hint
        hintLabel.font = .systemFont(ofSize: 11, weight: .semibold)
        hintLabel.textColor = tint
        hintLabel.isHidden = hint == nil || !isInteractive

        let valueRow = UIStackView([dotView, valueLabel], axis: .horizontal, spacing: 6, alignment: .center)
        let stack = UIStackView([iconView, titleLabel, valueRow, hintLabel], axis: .vertical, spacing: 4, alignment: .leading)
        stack.setCustomSpacing(12, after: iconView)
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        // The bottom is "≤" plus a low-priority "=", so tiles in one row can share
        // the height of the tallest tile while the content stays at the top.
        let bottomEqual = bottomAnchor.constraint(equalTo: stack.bottomAnchor, constant: 14)
        bottomEqual.priority = .defaultLow

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            trailingAnchor.constraint(equalTo: stack.trailingAnchor, constant: 14),
            bottomAnchor.constraint(greaterThanOrEqualTo: stack.bottomAnchor, constant: 14),
            bottomEqual,
            iconView.widthAnchor.constraint(equalToConstant: 34),
            iconView.heightAnchor.constraint(equalToConstant: 34),
            dotView.widthAnchor.constraint(equalToConstant: 12),
            dotView.heightAnchor.constraint(equalToConstant: 12)
        ])

        updateValue()

        isAccessibilityElement = true
        accessibilityLabel = "\(title): \(valueLabel.text ?? "Unknown")"
        if isInteractive {
            accessibilityTraits = .button
            addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap)))
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func updateValue() {
        if values.isEmpty {
            valueLabel.text = "Unknown"
            valueLabel.textColor = .tertiaryLabel
        } else {
            valueLabel.text = values[index]
            valueLabel.textColor = .label
        }
    }

    @objc private func handleTap() {
        guard isInteractive else { return }
        index = (index + 1) % values.count
        UISelectionFeedbackGenerator().selectionChanged()
        UIView.transition(with: valueLabel,
                          duration: 0.35,
                          options: [.transitionFlipFromBottom, .allowUserInteraction],
                          animations: { self.updateValue() })
        accessibilityLabel = "\(titleLabel.text ?? ""): \(valueLabel.text ?? "")"
    }

    // Press-down feedback for tiles that can be tapped.
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        guard isInteractive else { return }
        UIView.animate(withDuration: 0.15) { self.transform = CGAffineTransform(scaleX: 0.96, y: 0.96) }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        releasePress()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        releasePress()
    }

    private func releasePress() {
        guard isInteractive else { return }
        UIView.animate(withDuration: 0.4,
                       delay: 0,
                       usingSpringWithDamping: 0.5,
                       initialSpringVelocity: 0.8,
                       options: [.allowUserInteraction],
                       animations: { self.transform = .identity })
    }
}

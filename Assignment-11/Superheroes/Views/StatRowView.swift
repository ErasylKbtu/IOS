import UIKit

/// One powerstat: icon, title, value and an animated progress bar.
/// Tap → the value flips to a rank ("Legendary", "Strong"…) and the bar fills again.
final class StatRowView: UIView {

    private let item: StatItem
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()
    private let barView = BarView()
    private var showsRank = false

    init(item: StatItem) {
        self.item = item
        super.init(frame: .zero)
        setupViews()
        updateValueText()

        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap)))
        isAccessibilityElement = true
        accessibilityTraits = .button
        accessibilityLabel = "\(item.title): \(item.value.map { "\($0) of 100" } ?? "Unknown")"
        accessibilityHint = "Shows the rank of this stat"
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {
        iconView.image = UIImage.symbol(item.symbolNames, pointSize: 14, weight: .semibold)
        iconView.tintColor = item.color
        iconView.contentMode = .center
        iconView.backgroundColor = item.color.withAlphaComponent(0.14)
        iconView.layer.cornerRadius = 9
        iconView.layer.cornerCurve = .continuous

        titleLabel.text = item.title
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textColor = .label
        titleLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

        valueLabel.font = .monospacedDigitSystemFont(ofSize: 16, weight: .bold)
        valueLabel.textAlignment = .right
        valueLabel.setContentHuggingPriority(.required, for: .horizontal)
        valueLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        barView.fillColor = item.color
        barView.trackColor = item.color.withAlphaComponent(0.15)

        let topRow = UIStackView([iconView, titleLabel, valueLabel], axis: .horizontal, spacing: 10, alignment: .center)
        let stack = UIStackView([topRow, barView], axis: .vertical, spacing: 8)
        addPinnedSubview(stack)

        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 30),
            iconView.heightAnchor.constraint(equalToConstant: 30),
            barView.heightAnchor.constraint(equalToConstant: 10)
        ])
    }

    /// Empties the bar and fills it again up to the stat value.
    func animateBar(delay: TimeInterval) {
        barView.setProgress(0, animated: false)
        barView.setProgress(item.progress, animated: true, delay: delay)
    }

    private func updateValueText() {
        guard let value = item.value else {
            valueLabel.text = "Unknown"
            valueLabel.textColor = .tertiaryLabel
            return
        }
        valueLabel.text = showsRank ? StatItem.rank(for: value) : "\(value)"
        valueLabel.textColor = showsRank ? item.color : .label
    }

    @objc private func handleTap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        showsRank.toggle()
        UIView.transition(with: valueLabel,
                          duration: 0.3,
                          options: [.transitionFlipFromTop, .allowUserInteraction],
                          animations: { self.updateValueText() })
        animateBar(delay: 0)
    }
}

/// A rounded progress bar. The fill is laid out by frame, so it can be animated with UIView.animate.
final class BarView: UIView {

    var fillColor: UIColor = .systemBlue {
        didSet { fillView.backgroundColor = fillColor }
    }

    var trackColor: UIColor = .systemFill {
        didSet { backgroundColor = trackColor }
    }

    private let fillView = UIView()
    private var progress: CGFloat = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = true
        backgroundColor = trackColor
        fillView.backgroundColor = fillColor
        addSubview(fillView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.height / 2
        fillView.layer.cornerRadius = bounds.height / 2
        fillView.frame = CGRect(x: 0, y: 0, width: bounds.width * progress, height: bounds.height)
    }

    func setProgress(_ value: CGFloat, animated: Bool, delay: TimeInterval = 0) {
        progress = min(max(value, 0), 1)
        setNeedsLayout()
        guard animated else {
            layoutIfNeeded()
            return
        }
        UIView.animate(withDuration: 0.9,
                       delay: delay,
                       usingSpringWithDamping: 0.8,
                       initialSpringVelocity: 0.3,
                       options: [.allowUserInteraction],
                       animations: { self.layoutIfNeeded() })
    }
}

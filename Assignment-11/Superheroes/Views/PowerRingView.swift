import UIKit

/// A circular gauge that shows a 0…100 score and animates its stroke.
final class PowerRingView: UIView {

    private let trackLayer = CAShapeLayer()
    private let progressLayer = CAShapeLayer()
    private let valueLabel = UILabel()
    private let captionLabel = UILabel()
    private let lineWidth: CGFloat = 9
    private var progress: CGFloat = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        for shape in [trackLayer, progressLayer] {
            shape.fillColor = UIColor.clear.cgColor
            shape.lineWidth = lineWidth
            shape.lineCap = .round
            layer.addSublayer(shape)
        }
        progressLayer.strokeEnd = 0

        valueLabel.font = .rounded(ofSize: 26, weight: .heavy)
        valueLabel.textAlignment = .center
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.6

        captionLabel.text = "/ 100"
        captionLabel.font = .systemFont(ofSize: 11, weight: .semibold)
        captionLabel.textColor = .secondaryLabel
        captionLabel.textAlignment = .center

        let stack = UIStackView([valueLabel, captionLabel], axis: .vertical, spacing: 0, alignment: .center)
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            stack.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor, constant: -2 * lineWidth - 8)
        ])
        isAccessibilityElement = true
    }

    func configure(value: Int?, color: UIColor) {
        valueLabel.text = value.map { String($0) } ?? "?"
        valueLabel.textColor = value == nil ? .tertiaryLabel : .label
        progress = CGFloat(min(max(value ?? 0, 0), 100)) / 100
        progressLayer.strokeColor = color.cgColor
        trackLayer.strokeColor = color.withAlphaComponent(0.16).cgColor
        accessibilityLabel = "Power score: \(value.map { "\($0) of 100" } ?? "Unknown")"
    }

    func animate() {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        progressLayer.strokeEnd = progress
        CATransaction.commit()

        let animation = CABasicAnimation(keyPath: "strokeEnd")
        animation.fromValue = 0
        animation.toValue = progress
        animation.duration = 1.0
        animation.timingFunction = CAMediaTimingFunction(name: .easeOut)
        progressLayer.add(animation, forKey: "fill")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let radius = (min(bounds.width, bounds.height) - lineWidth) / 2
        let path = UIBezierPath(arcCenter: CGPoint(x: bounds.midX, y: bounds.midY),
                                radius: max(radius, 0),
                                startAngle: -.pi / 2,
                                endAngle: 1.5 * .pi,
                                clockwise: true)
        trackLayer.frame = bounds
        progressLayer.frame = bounds
        trackLayer.path = path.cgPath
        progressLayer.path = path.cgPath
    }
}

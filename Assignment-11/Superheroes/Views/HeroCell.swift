import UIKit

/// Prototype cell from Main.storyboard. Shows ONLY the name and the gender (as an icon + colour).
final class HeroCell: UITableViewCell {
    static let reuseIdentifier = "HeroCell"

    @IBOutlet private weak var cardView: UIView!
    @IBOutlet private weak var genderBadgeView: UIView!
    @IBOutlet private weak var genderImageView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var chevronImageView: UIImageView!

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        selectionStyle = .none

        cardView.backgroundColor = .secondarySystemGroupedBackground
        cardView.layer.cornerRadius = 18
        cardView.layer.cornerCurve = .continuous
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.06
        cardView.layer.shadowRadius = 8
        cardView.layer.shadowOffset = CGSize(width: 0, height: 3)

        genderBadgeView.layer.cornerRadius = 22
        genderBadgeView.layer.cornerCurve = .continuous
        genderImageView.contentMode = .scaleAspectFit

        chevronImageView.image = UIImage.symbol(["chevron.right"], pointSize: 14, weight: .semibold)
        chevronImageView.tintColor = .tertiaryLabel
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        // A shadow path makes the shadow cheap to draw while scrolling fast.
        cardView.layer.shadowPath = UIBezierPath(roundedRect: cardView.bounds, cornerRadius: 18).cgPath
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        // Reset everything, so a reused cell never shows the previous hero.
        nameLabel.text = nil
        genderImageView.image = nil
        cardView.transform = .identity
        cardView.backgroundColor = .secondarySystemGroupedBackground
    }

    /// Everything is set synchronously from the model, so fast scrolling
    /// can never show a wrong name or a wrong gender mark.
    func configure(with hero: Hero) {
        let gender = hero.gender
        nameLabel.text = hero.name
        genderImageView.image = UIImage.symbol(gender.symbolNames, pointSize: 18, weight: .semibold)
        genderImageView.tintColor = gender.color
        genderBadgeView.backgroundColor = gender.color.withAlphaComponent(0.15)

        accessibilityLabel = "\(hero.name), gender: \(gender.title)"
        accessibilityTraits = .button
    }

    // Interactive feedback: the card shrinks a little and changes colour while it is pressed.
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        UIView.animate(withDuration: highlighted ? 0.15 : 0.4,
                       delay: 0,
                       usingSpringWithDamping: 0.6,
                       initialSpringVelocity: 0.8,
                       options: [.allowUserInteraction, .beginFromCurrentState],
                       animations: {
            self.cardView.transform = highlighted ? CGAffineTransform(scaleX: 0.96, y: 0.96) : .identity
            self.cardView.backgroundColor = highlighted
                ? .tertiarySystemGroupedBackground
                : .secondarySystemGroupedBackground
        })
    }
}

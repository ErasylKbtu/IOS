import UIKit

/// Карточка запуска. Вёрстка — в LaunchCell.xib (Auto Layout),
/// используется и в ленте, и в избранном.
final class LaunchCell: UITableViewCell {
    static let reuseIdentifier = "LaunchCell"
    static let nib = UINib(nibName: "LaunchCell", bundle: nil)

    // MARK: - Outlets

    @IBOutlet private weak var cardView: UIView!
    @IBOutlet private weak var thumbnailImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var statusLabel: PaddingLabel!
    @IBOutlet private weak var scheduleLabel: UILabel!
    @IBOutlet private weak var badgeLabel: PaddingLabel!

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        isAccessibilityElement = true
        cardView.applyCardStyle()
        thumbnailImageView.layer.cornerRadius = 12
        thumbnailImageView.layer.cornerCurve = .continuous
        thumbnailImageView.tintColor = .tertiaryLabel
        badgeLabel.backgroundColor = UIColor.systemYellow.withAlphaComponent(0.2)
        badgeLabel.layer.cornerRadius = 6
        badgeLabel.layer.masksToBounds = true
    }

    /// Ячейки переиспользуются: отменяем загрузку старой картинки и сбрасываем
    /// всё, что настраивается не в каждом `configure`, — иначе после прокрутки
    /// в строке мелькнёт чужая ракета.
    override func prepareForReuse() {
        super.prepareForReuse()
        thumbnailImageView.cancelLaunchImage()
        badgeLabel.isHidden = true
        badgeLabel.text = nil
    }

    // MARK: - Configure

    func configure(with item: LaunchCellDisplayable) {
        titleLabel.text = item.cellTitle
        subtitleLabel.text = item.cellSubtitle
        scheduleLabel.text = item.cellScheduleText
        statusLabel.applyStatusStyle(item.cellStatus)
        badgeLabel.text = item.cellBadgeText
        badgeLabel.isHidden = item.cellBadgeText == nil
        thumbnailImageView.setLaunchImage(item.cellImageURL)

        accessibilityLabel = "\(item.cellTitle), \(item.cellSubtitle), \(item.cellStatus.title), \(item.cellScheduleText)"
    }

    /// Обновляет только текст времени (раз в минуту, без перезагрузки картинки).
    func updateSchedule(_ text: String) {
        scheduleLabel.text = text
    }
}

import UIKit

/// Экран «Миссия» (push из деталей запуска): цель полёта, орбита, заказчик,
/// первая ступень и хронология старта.
final class MissionViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var patchImageView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var typeLabel: UILabel!
    @IBOutlet private weak var orbitValueLabel: UILabel!
    @IBOutlet private weak var customerValueLabel: UILabel!
    @IBOutlet private weak var programValueLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var boosterCardView: UIView!
    @IBOutlet private weak var boosterSerialValueLabel: UILabel!
    @IBOutlet private weak var boosterFlightValueLabel: UILabel!
    @IBOutlet private weak var boosterReusedValueLabel: UILabel!
    @IBOutlet private weak var boosterLandingValueLabel: UILabel!
    @IBOutlet private weak var timelineCardView: UIView!
    @IBOutlet private weak var timelineLabel: UILabel!
    @IBOutlet private var cardViews: [UIView]!

    // MARK: - Properties

    private var mission: MissionInfo?
    private var fallbackImageURL: URL?

    // MARK: - Configuration

    func configure(with mission: MissionInfo, fallbackImageURL: URL?) {
        self.mission = mission
        self.fallbackImageURL = fallbackImageURL
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        cardViews.forEach { $0.applyCardStyle() }
        patchImageView.layer.cornerRadius = 16
        patchImageView.layer.cornerCurve = .continuous
        patchImageView.tintColor = .tertiaryLabel
        timelineLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 14, weight: .regular)
        fillContent()
    }

    // MARK: - Content

    private func fillContent() {
        guard let mission = mission else { return }
        navigationItem.title = mission.name
        // Эмблема миссии есть не всегда — тогда показываем фото запуска.
        patchImageView.contentMode = mission.patchURL == nil ? .scaleAspectFill : .scaleAspectFit
        patchImageView.setLaunchImage(mission.patchURL ?? fallbackImageURL)
        nameLabel.text = mission.name
        typeLabel.text = mission.typeText

        orbitValueLabel.text = mission.orbitText
        customerValueLabel.text = mission.customersText
        programValueLabel.text = mission.programsText

        let description = mission.description ?? ""
        descriptionLabel.text = description.isEmpty ? "Цель миссии пока не опубликована." : description

        fillBooster(mission.booster)

        timelineCardView.isHidden = mission.timelineText == nil
        timelineLabel.text = mission.timelineText
    }

    /// Карточка первой ступени видна, только если API знает номер бустера.
    private func fillBooster(_ booster: BoosterInfo?) {
        guard let booster = booster, booster.serialNumber != nil else {
            boosterCardView.isHidden = true
            return
        }
        boosterCardView.isHidden = false
        boosterSerialValueLabel.text = booster.serialText
        boosterFlightValueLabel.text = booster.flightText
        boosterReusedValueLabel.text = booster.reusedText
        boosterLandingValueLabel.text = booster.landingText
    }
}

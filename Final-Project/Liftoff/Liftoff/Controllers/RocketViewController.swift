import UIKit

/// Экран «О ракете» (push из деталей запуска): характеристики и статистика полётов.
final class RocketViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var headerImageView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var manufacturerLabel: UILabel!
    @IBOutlet private weak var launchesValueLabel: UILabel!
    @IBOutlet private weak var successValueLabel: UILabel!
    @IBOutlet private weak var landingsValueLabel: UILabel!
    @IBOutlet private weak var lengthValueLabel: UILabel!
    @IBOutlet private weak var diameterValueLabel: UILabel!
    @IBOutlet private weak var massValueLabel: UILabel!
    @IBOutlet private weak var leoValueLabel: UILabel!
    @IBOutlet private weak var gtoValueLabel: UILabel!
    @IBOutlet private weak var thrustValueLabel: UILabel!
    @IBOutlet private weak var costValueLabel: UILabel!
    @IBOutlet private weak var maidenFlightValueLabel: UILabel!
    @IBOutlet private weak var reusableValueLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var wikiButton: UIButton!
    @IBOutlet private var cardViews: [UIView]!

    // MARK: - Properties

    private var rocket: RocketInfo?

    // MARK: - Configuration

    func configure(with rocket: RocketInfo) {
        self.rocket = rocket
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        cardViews.forEach { $0.applyCardStyle() }
        headerImageView.tintColor = .tertiaryLabel
        fillContent()
    }

    // MARK: - Content

    private func fillContent() {
        guard let rocket = rocket else { return }
        navigationItem.title = rocket.name
        headerImageView.setLaunchImage(rocket.imageURL)
        nameLabel.text = rocket.fullName
        manufacturerLabel.text = rocket.manufacturer ?? "Производитель неизвестен"

        launchesValueLabel.text = "\(rocket.totalLaunches)"
        successValueLabel.text = rocket.successRateText
        landingsValueLabel.text = rocket.landingsText

        lengthValueLabel.text = rocket.lengthText
        diameterValueLabel.text = rocket.diameterText
        massValueLabel.text = rocket.launchMassText
        leoValueLabel.text = rocket.leoCapacityText
        gtoValueLabel.text = rocket.gtoCapacityText
        thrustValueLabel.text = rocket.thrustText
        costValueLabel.text = rocket.launchCostText
        maidenFlightValueLabel.text = rocket.maidenFlightText
        reusableValueLabel.text = rocket.reusableText

        let description = rocket.description ?? ""
        descriptionLabel.text = description.isEmpty ? "Описание ракеты пока не опубликовано." : description

        wikiButton.isHidden = rocket.wikiURL == nil
        wikiButton.applyTintedStyle(title: "Открыть в Википедии", systemImage: "book")
    }

    // MARK: - Actions

    @IBAction private func wikiTapped(_ sender: UIButton) {
        guard let url = rocket?.wikiURL else { return }
        presentWebPage(url)
    }
}

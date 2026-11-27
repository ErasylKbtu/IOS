import UIKit

/// Detail screen. The layout skeleton (scroll view, header image, name, segmented control,
/// section stack) lives in Main.storyboard; the rows inside the sections are built here.
final class HeroDetailViewController: UIViewController {

    /// Set by HeroesViewController in prepare(for:sender:). The hero is NOT downloaded again.
    var hero: Hero?

    @IBOutlet private weak var scrollView: UIScrollView!
    @IBOutlet private weak var headerView: UIView!
    @IBOutlet private weak var heroImageView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var segmentedControl: UISegmentedControl!
    @IBOutlet private weak var sectionStackView: UIStackView!

    private enum Layout {
        static let headerCornerRadius: CGFloat = 28
    }

    private enum Section: Int {
        case stats, appearance, biography
    }

    private let gradientLayer = CAGradientLayer()
    private let alignmentChip = PaddedLabel()
    private let imageSpinner = UIActivityIndicatorView(style: .medium)
    private var imageTask: URLSessionDataTask?
    private var isOverlayHidden = false
    private var didAnimateIn = false

    private var statRows: [StatRowView] = []
    private var powerRing: PowerRingView?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.largeTitleDisplayMode = .never
        view.backgroundColor = .systemGroupedBackground
        scrollView.delegate = self

        guard let hero = hero else {
            nameLabel.text = "Unknown hero"
            subtitleLabel.text = nil
            return
        }
        configureHeader(with: hero)
        loadImage(for: hero)
        showSection(.stats, animated: false)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        gradientLayer.frame = heroImageView.bounds
        CATransaction.commit()
        headerView.layer.shadowPath = UIBezierPath(roundedRect: headerView.bounds,
                                                   cornerRadius: Layout.headerCornerRadius).cgPath
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !didAnimateIn else { return }
        didAnimateIn = true
        animateStats()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isMovingFromParent {
            imageTask?.cancel()
        }
    }

    // MARK: - Header

    private func configureHeader(with hero: Hero) {
        headerView.backgroundColor = .clear
        headerView.layer.shadowColor = UIColor.black.cgColor
        headerView.layer.shadowOpacity = 0.22
        headerView.layer.shadowRadius = 20
        headerView.layer.shadowOffset = CGSize(width: 0, height: 12)

        heroImageView.layer.cornerRadius = Layout.headerCornerRadius
        heroImageView.layer.cornerCurve = .continuous
        heroImageView.clipsToBounds = true
        heroImageView.backgroundColor = .tertiarySystemFill
        showPlaceholder(symbolName: "person.fill")

        gradientLayer.colors = [UIColor.black.withAlphaComponent(0).cgColor,
                                UIColor.black.withAlphaComponent(0.85).cgColor]
        gradientLayer.locations = [0.45, 1.0]
        heroImageView.layer.addSublayer(gradientLayer)

        nameLabel.text = hero.name
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.5
        subtitleLabel.text = hero.subtitle ?? "Secret identity unknown"

        let alignment = hero.alignment
        alignmentChip.text = alignment.title.uppercased()
        alignmentChip.font = .systemFont(ofSize: 12, weight: .heavy)
        alignmentChip.textColor = .white
        alignmentChip.backgroundColor = alignment.color.withAlphaComponent(0.92)
        alignmentChip.layer.cornerRadius = 12
        alignmentChip.layer.masksToBounds = true
        alignmentChip.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(alignmentChip)

        imageSpinner.color = .secondaryLabel
        imageSpinner.hidesWhenStopped = true
        imageSpinner.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(imageSpinner)

        NSLayoutConstraint.activate([
            alignmentChip.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 16),
            alignmentChip.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            imageSpinner.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            imageSpinner.centerYAnchor.constraint(equalTo: headerView.centerYAnchor, constant: 56)
        ])

        headerView.isUserInteractionEnabled = true
        headerView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(headerTapped)))
        headerView.isAccessibilityElement = true
        headerView.accessibilityLabel = "\(hero.name), \(alignment.title)"
        headerView.accessibilityHint = "Shows or hides the text over the picture"
    }

    /// Placeholder until the real image arrives (or if it cannot be loaded).
    private func showPlaceholder(symbolName: String) {
        heroImageView.contentMode = .center
        heroImageView.tintColor = .tertiaryLabel
        heroImageView.image = UIImage.symbol([symbolName], pointSize: 72, weight: .light)
    }

    private func loadImage(for hero: Hero) {
        guard let url = hero.imageURL else {
            showPlaceholder(symbolName: "photo")
            return
        }
        imageSpinner.startAnimating()

        imageTask = ImageLoader.shared.loadImage(from: url) { [weak self] image in
            // Background thread → main thread for every UIKit call.
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.imageSpinner.stopAnimating()
                guard let image = image else {
                    self.showPlaceholder(symbolName: "photo")
                    return
                }
                UIView.transition(with: self.heroImageView,
                                  duration: 0.35,
                                  options: .transitionCrossDissolve,
                                  animations: {
                    self.heroImageView.contentMode = .scaleAspectFill
                    self.heroImageView.image = image
                })
            }
        }
    }

    /// Tap on the picture: hide / show the name and gradient to see the full artwork.
    @objc private func headerTapped() {
        isOverlayHidden.toggle()
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()

        let alpha: CGFloat = isOverlayHidden ? 0 : 1
        UIView.animate(withDuration: 0.3) {
            self.nameLabel.alpha = alpha
            self.subtitleLabel.alpha = alpha
            self.alignmentChip.alpha = alpha
        }
        CATransaction.begin()
        CATransaction.setAnimationDuration(0.3)
        gradientLayer.opacity = Float(alpha)
        CATransaction.commit()

        UIView.animate(withDuration: 0.12, animations: {
            self.headerView.transform = CGAffineTransform(scaleX: 0.98, y: 0.98)
        }, completion: { _ in
            UIView.animate(withDuration: 0.45,
                           delay: 0,
                           usingSpringWithDamping: 0.5,
                           initialSpringVelocity: 0.8,
                           options: [.allowUserInteraction],
                           animations: { self.headerView.transform = .identity })
        })
    }

    // MARK: - Sections

    @IBAction private func sectionChanged(_ sender: UISegmentedControl) {
        UISelectionFeedbackGenerator().selectionChanged()
        showSection(Section(rawValue: sender.selectedSegmentIndex) ?? .stats, animated: true)
    }

    private func showSection(_ section: Section, animated: Bool) {
        guard let hero = hero else { return }

        sectionStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        statRows = []
        powerRing = nil

        let views: [UIView]
        switch section {
        case .stats: views = makeStatsSection(for: hero)
        case .appearance: views = makeAppearanceSection(for: hero)
        case .biography: views = makeBiographySection(for: hero)
        }
        views.forEach { sectionStackView.addArrangedSubview($0) }

        guard animated else { return }
        view.layoutIfNeeded()
        for (index, item) in views.enumerated() {
            item.alpha = 0
            item.transform = CGAffineTransform(translationX: 0, y: 24)
            UIView.animate(withDuration: 0.5,
                           delay: Double(index) * 0.06,
                           usingSpringWithDamping: 0.85,
                           initialSpringVelocity: 0.3,
                           options: [.allowUserInteraction],
                           animations: {
                item.alpha = 1
                item.transform = .identity
            })
        }
        animateStats()
    }

    private func animateStats() {
        powerRing?.animate()
        for (index, row) in statRows.enumerated() {
            row.animateBar(delay: 0.1 + Double(index) * 0.07)
        }
    }

    // MARK: Powerstats (6 properties)

    private func makeStatsSection(for hero: Hero) -> [UIView] {
        let items = StatItem.items(for: hero.powerstats)
        let knownValues = items.compactMap { $0.value }
        let average: Int? = knownValues.isEmpty ? nil : knownValues.reduce(0, +) / knownValues.count
        let strongest = items
            .filter { $0.value != nil }
            .max { ($0.value ?? 0) < ($1.value ?? 0) }

        // Summary card: ring with the average + the strongest stat.
        let ring = PowerRingView()
        ring.configure(value: average, color: strongest?.color ?? .systemIndigo)
        ring.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            ring.widthAnchor.constraint(equalToConstant: 88),
            ring.heightAnchor.constraint(equalToConstant: 88)
        ])
        powerRing = ring

        let title = UILabel(text: "Power score", font: .systemFont(ofSize: 20, weight: .bold), color: .label)
        let caption = UILabel(text: knownValues.isEmpty
                                ? "No powerstats in the database"
                                : "Average of \(knownValues.count) powerstats",
                              font: .systemFont(ofSize: 14, weight: .regular),
                              color: .secondaryLabel,
                              lines: 0)
        let strongestText = strongest.map { "Strongest: \($0.title) · \($0.value ?? 0)" } ?? "Strongest: Unknown"
        let strongestLabel = UILabel(text: strongestText,
                                     font: .systemFont(ofSize: 15, weight: .semibold),
                                     color: strongest?.color ?? .tertiaryLabel,
                                     lines: 0)

        let texts = UIStackView([title, caption, strongestLabel], axis: .vertical, spacing: 4)
        let summaryRow = UIStackView([ring, texts], axis: .horizontal, spacing: 16, alignment: .center)
        let summaryCard = CardView(content: summaryRow)

        // Six animated bars.
        let rows = items.map { StatRowView(item: $0) }
        statRows = rows
        let statsCard = CardView(content: UIStackView(rows, axis: .vertical, spacing: 18),
                                 insets: UIEdgeInsets(top: 18, left: 16, bottom: 18, right: 16))

        return [
            makeSectionTitle("Powerstats"),
            summaryCard,
            statsCard,
            makeHint("Tap a stat to see its rank and replay the bar.")
        ]
    }

    // MARK: Appearance (6 properties)

    private func makeAppearanceSection(for hero: Hero) -> [UIView] {
        let appearance = hero.appearance
        let gender = hero.gender

        // Metric first, imperial second. "0 cm" / "-" are dropped.
        let heights = [Clean.element(appearance?.height, at: 1),
                       Clean.element(appearance?.height, at: 0)].compactMap { Clean.measurement($0) }
        let weights = [Clean.element(appearance?.weight, at: 1),
                       Clean.element(appearance?.weight, at: 0)].compactMap { Clean.measurement($0) }
        let race = Clean.text(appearance?.race)
        let eyes = Clean.text(appearance?.eyeColor)
        let hair = Clean.text(appearance?.hairColor)

        let tiles = [
            InfoTileView(title: "Gender", symbolNames: gender.symbolNames, tint: gender.color,
                         values: gender == .unknown ? [] : [gender.title]),
            InfoTileView(title: "Race", symbolNames: ["globe.americas.fill", "globe"], tint: .systemTeal,
                         values: race.map { [$0] } ?? []),
            InfoTileView(title: "Height", symbolNames: ["ruler.fill", "ruler"], tint: .systemOrange,
                         values: heights, hint: "Tap: cm ↔ ft"),
            InfoTileView(title: "Weight", symbolNames: ["scalemass.fill", "scalemass"], tint: .systemBrown,
                         values: weights, hint: "Tap: kg ↔ lb"),
            InfoTileView(title: "Eyes", symbolNames: ["eye.fill"], tint: .systemBlue,
                         values: eyes.map { [$0] } ?? [], dotColor: ColorName.color(for: eyes)),
            InfoTileView(title: "Hair", symbolNames: ["comb.fill", "scissors"], tint: .systemPurple,
                         values: hair.map { [$0] } ?? [], dotColor: ColorName.color(for: hair))
        ]

        return [
            makeSectionTitle("Appearance"),
            makeGrid(tiles, columns: 2),
            makeHint("Tap height or weight to switch units.")
        ]
    }

    // MARK: Biography + Work (8 properties)

    private func makeBiographySection(for hero: Hero) -> [UIView] {
        let biography = hero.biography
        let alignment = hero.alignment
        let aliases = Clean.list(biography?.aliases)

        let bioRows = [
            BioRowView(title: "Full name", symbolNames: ["person.text.rectangle", "person.fill"],
                       value: Clean.text(biography?.fullName)),
            BioRowView(title: "Aliases", symbolNames: ["theatermasks.fill", "person.2.fill"],
                       value: aliases.isEmpty ? nil : aliases.joined(separator: ", ")),
            BioRowView(title: "Place of birth", symbolNames: ["mappin.and.ellipse"],
                       value: Clean.text(biography?.placeOfBirth)),
            BioRowView(title: "First appearance", symbolNames: ["book.closed.fill", "book.fill"],
                       value: Clean.text(biography?.firstAppearance)),
            BioRowView(title: "Publisher", symbolNames: ["building.columns.fill"],
                       value: Clean.text(biography?.publisher)),
            BioRowView(title: "Alignment", symbolNames: alignment.symbolNames,
                       value: alignment == .unknown ? nil : alignment.title,
                       accent: alignment.color, valueColor: alignment.color)
        ]

        let workRows = [
            BioRowView(title: "Occupation", symbolNames: ["briefcase.fill"],
                       value: Clean.text(hero.work?.occupation), accent: .systemBrown),
            BioRowView(title: "Base", symbolNames: ["house.fill"],
                       value: Clean.text(hero.work?.base), accent: .systemBrown)
        ]

        return [
            makeSectionTitle("Biography"),
            makeListCard(bioRows),
            makeSectionTitle("Work"),
            makeListCard(workRows),
            makeHint("Tap a long text to read all of it.")
        ]
    }

    // MARK: - Small builders

    private func makeSectionTitle(_ text: String) -> UIView {
        let label = UILabel(text: text.uppercased(),
                            font: .systemFont(ofSize: 13, weight: .semibold),
                            color: .secondaryLabel)
        let container = UIView()
        container.addPinnedSubview(label, insets: UIEdgeInsets(top: 8, left: 6, bottom: 0, right: 6))
        return container
    }

    private func makeHint(_ text: String) -> UILabel {
        let label = UILabel(text: text,
                            font: .systemFont(ofSize: 12, weight: .regular),
                            color: .tertiaryLabel,
                            lines: 0)
        label.textAlignment = .center
        return label
    }

    private func makeGrid(_ tiles: [UIView], columns: Int) -> UIStackView {
        var rows: [UIView] = []
        var index = 0
        while index < tiles.count {
            let rowTiles = Array(tiles[index..<min(index + columns, tiles.count)])
            let row = UIStackView(rowTiles, axis: .horizontal, spacing: 12)
            row.distribution = .fillEqually
            rows.append(row)
            index += columns
        }
        return UIStackView(rows, axis: .vertical, spacing: 12)
    }

    private func makeListCard(_ rows: [UIView]) -> UIView {
        let stack = UIStackView([], axis: .vertical, spacing: 0)
        for (index, row) in rows.enumerated() {
            if index > 0 {
                let separator = UIView()
                separator.backgroundColor = .separator
                separator.heightAnchor.constraint(equalToConstant: 0.5).isActive = true
                stack.addArrangedSubview(separator)
            }
            stack.addArrangedSubview(row)
        }
        return CardView(content: stack, insets: UIEdgeInsets(top: 4, left: 16, bottom: 4, right: 16))
    }
}

// MARK: - UIScrollViewDelegate

extension HeroDetailViewController: UIScrollViewDelegate {

    /// The navigation bar title appears only after the big name has scrolled away.
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard let hero = hero else { return }
        let nameBottom = nameLabel.convert(nameLabel.bounds, to: scrollView).maxY
        let visibleTop = scrollView.contentOffset.y + scrollView.adjustedContentInset.top
        let newTitle: String? = nameBottom < visibleTop ? hero.name : nil
        guard navigationItem.title != newTitle else { return }

        let fade = CATransition()
        fade.duration = 0.2
        fade.type = .fade
        navigationController?.navigationBar.layer.add(fade, forKey: "titleFade")
        navigationItem.title = newTitle
    }
}

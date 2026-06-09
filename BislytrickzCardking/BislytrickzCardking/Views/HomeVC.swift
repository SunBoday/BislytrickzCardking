import UIKit

final class HomeVC: AppViewController {

    private let viewModel = HomeViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()

        Decor.scatterSuits(in: view, specs: [
            ("♣", 140, 0.07, 0.82, 0.05,  0.18),
            ("♦", 120, 0.95, 0.18, 0.06, -0.22),
            ("♠", 130, 0.93, 0.85, 0.05,  0.10),
        ])

        let header = makeHeader()
        view.addSubview(header)

        let tiles: [GameMenuButton] = viewModel.games.map { kind in
            let button = GameMenuButton(title: kind.title,
                                        tag: kind.tag,
                                        rank: kind.signatureRank,
                                        suit: kind.signatureSuit,
                                        colors: colors(for: kind))
            button.kind = kind
            button.addTarget(self, action: #selector(tileTapped(_:)), for: .touchUpInside)
            return button
        }

        let row = UIStackView(arrangedSubviews: tiles)
        row.axis = .horizontal
        row.spacing = 20
        row.distribution = .fillEqually
        row.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(row)

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: safe.topAnchor, constant: 10),
            header.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 24),
            header.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -24),
            header.heightAnchor.constraint(equalToConstant: 52),

            row.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 12),
            row.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 28),
            row.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -28),
            row.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -16),
        ])
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        Decor.layoutScatter(in: view)
    }

    private func makeHeader() -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false

        let logo = UIImageView(image: UIImage(named: K.Asset.logo))
        logo.contentMode = .scaleAspectFit
        logo.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(logo)

        let wordmark = UILabel()
        wordmark.text = K.App.name
        wordmark.font = .systemFont(ofSize: 26, weight: .heavy)
        wordmark.textColor = Theme.gold
        wordmark.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(wordmark)

        let subtitle = UILabel()
        subtitle.text = viewModel.subtitle
        subtitle.font = .systemFont(ofSize: 12, weight: .semibold)
        subtitle.textColor = UIColor(white: 1, alpha: 0.8)
        subtitle.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(subtitle)

        let settings = UIFactory.roundIconButton(K.Asset.home, tint: Theme.gold, diameter: 50)
        settings.addTarget(self, action: #selector(openSettings), for: .touchUpInside)
        settings.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(settings)

        NSLayoutConstraint.activate([
            logo.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            logo.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            logo.widthAnchor.constraint(equalToConstant: 46),
            logo.heightAnchor.constraint(equalToConstant: 46),

            wordmark.leadingAnchor.constraint(equalTo: logo.trailingAnchor, constant: 12),
            wordmark.topAnchor.constraint(equalTo: container.topAnchor, constant: 4),

            subtitle.leadingAnchor.constraint(equalTo: wordmark.leadingAnchor),
            subtitle.topAnchor.constraint(equalTo: wordmark.bottomAnchor, constant: 1),

            settings.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            settings.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            settings.widthAnchor.constraint(equalToConstant: 50),
            settings.heightAnchor.constraint(equalToConstant: 50),
        ])
        return container
    }

    private func colors(for kind: GameKind) -> [UIColor] {
        switch kind {
        case .mendikot:  return [Theme.teal, Theme.tealLo]
        case .acesKings: return [Theme.purple, Theme.purpLo]
        case .bisley:    return [Theme.green, Theme.greenLo]
        }
    }

    private func makeViewController(for kind: GameKind) -> UIViewController {
        switch kind {
        case .mendikot:  return GameViewController()
        case .acesKings: return SolitaireViewController()
        case .bisley:    return BisleyViewController()
        }
    }

    @objc private func tileTapped(_ sender: GameMenuButton) {
        guard let kind = sender.kind else { return }
        navigationController?.pushViewController(makeViewController(for: kind), animated: true)
    }

    @objc private func openSettings() {
        navigationController?.pushViewController(SetiingVC(), animated: true)
    }
}

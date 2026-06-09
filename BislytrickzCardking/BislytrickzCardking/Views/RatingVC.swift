import UIKit

final class RatingVC: AppViewController {

    private let viewModel = RatingViewModel()
    private let stars = StarRatingView()
    private let caption = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        let header = installHeader(title: viewModel.title, subtitle: viewModel.subtitle)

        Decor.scatterSuits(in: view, specs: [
            ("♥", 150, 0.12, 0.74, 0.07,  0.2),
            ("♠", 120, 0.88, 0.72, 0.06, -0.2),
        ])

        let panel = UIFactory.panel()
        panel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(panel)

        let cardsRow = UIStackView()
        cardsRow.axis = .horizontal
        cardsRow.spacing = -16
        cardsRow.translatesAutoresizingMaskIntoConstraints = false
        for (rank, suit) in [(Rank.ace, Suit.hearts), (Rank.king, Suit.spades)] {
            let cv = CardView(frame: CGRect(x: 0, y: 0, width: 54, height: 80))
            cv.card = Card(suit: suit, rank: rank)
            cv.isFaceUp = true
            cv.highlightsTens = false
            cv.widthAnchor.constraint(equalToConstant: 54).isActive = true
            cv.heightAnchor.constraint(equalToConstant: 80).isActive = true
            cardsRow.addArrangedSubview(cv)
        }

        let prompt = UILabel()
        prompt.text = viewModel.prompt
        prompt.font = .systemFont(ofSize: 20, weight: .heavy)
        prompt.textColor = Theme.cream
        prompt.textAlignment = .center
        prompt.translatesAutoresizingMaskIntoConstraints = false

        caption.text = viewModel.caption
        caption.font = .systemFont(ofSize: 14, weight: .semibold)
        caption.textColor = Theme.gold
        caption.textAlignment = .center
        caption.translatesAutoresizingMaskIntoConstraints = false

        stars.onChange = { [weak self] value in
            guard let self = self else { return }
            self.viewModel.setRating(value)
            self.caption.text = self.viewModel.caption
        }
        stars.translatesAutoresizingMaskIntoConstraints = false

        let submit = UIFactory.pillButton(viewModel.submitTitle,
                                          colors: [Theme.gold, UIColor(red: 0.85, green: 0.55, blue: 0.1, alpha: 1)],
                                          icon: K.Asset.submit)
        submit.addTarget(self, action: #selector(submitTapped), for: .touchUpInside)
        submit.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [cardsRow, prompt, stars, caption, submit])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 14
        stack.setCustomSpacing(18, after: caption)
        stack.translatesAutoresizingMaskIntoConstraints = false
        panel.addSubview(stack)

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            panel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            panel.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 12),
            panel.widthAnchor.constraint(equalToConstant: 460),
            panel.bottomAnchor.constraint(lessThanOrEqualTo: safe.bottomAnchor, constant: -14),

            stack.topAnchor.constraint(equalTo: panel.topAnchor, constant: 18),
            stack.bottomAnchor.constraint(equalTo: panel.bottomAnchor, constant: -20),
            stack.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -24),

            submit.widthAnchor.constraint(greaterThanOrEqualToConstant: 260),
        ])
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        Decor.layoutScatter(in: view)
    }

    @objc private func submitTapped() {
        guard viewModel.isValid else {
            presentInfo(title: viewModel.title, message: viewModel.invalidMessage)
            return
        }
        let alert = UIAlertController(title: viewModel.thanksTitle,
                                      message: viewModel.thanksBody,
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: K.Button.ok, style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }
}

extension UIViewController {
    func presentInfo(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: K.Button.ok, style: .default))
        present(alert, animated: true)
    }
}

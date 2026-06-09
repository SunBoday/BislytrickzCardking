import UIKit

final class HistoryVC: AppViewController {

    private let viewModel = HistoryViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        let header = installHeader(title: viewModel.title, subtitle: viewModel.subtitle)

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.showsVerticalScrollIndicator = true
        scroll.alwaysBounceVertical = true
        view.addSubview(scroll)

        let content = UIStackView()
        content.axis = .vertical
        content.spacing = 10
        content.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(content)

        if viewModel.isEmpty {
            content.addArrangedSubview(emptyView())
        } else {
            for row in viewModel.rows {
                content.addArrangedSubview(rowView(for: row))
            }
        }

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 12),
            scroll.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 24),
            scroll.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -24),
            scroll.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -12),

            content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            content.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor),
        ])
    }

    private func rowView(for r: HistoryViewModel.Row) -> UIView {
        let row = UIView()
        row.backgroundColor = Theme.panel(0.5)
        row.layer.cornerRadius = 12
        row.layer.borderWidth = 1
        row.layer.borderColor = Theme.hairline.cgColor
        row.heightAnchor.constraint(equalToConstant: 60).isActive = true

        let pill = UILabel()
        pill.text = r.pillText
        pill.font = .systemFont(ofSize: 11, weight: .heavy)
        pill.textColor = .white
        pill.textAlignment = .center
        pill.backgroundColor = (r.won ? Theme.green : UIColor(white: 0.4, alpha: 0.9))
        pill.layer.cornerRadius = 9
        pill.clipsToBounds = true
        pill.translatesAutoresizingMaskIntoConstraints = false
        row.addSubview(pill)

        let game = UILabel()
        game.text = r.game
        game.font = .systemFont(ofSize: 17, weight: .bold)
        game.textColor = Theme.cream
        game.translatesAutoresizingMaskIntoConstraints = false
        row.addSubview(game)

        let outcome = UILabel()
        outcome.text = r.outcome
        outcome.font = .systemFont(ofSize: 12, weight: .medium)
        outcome.textColor = UIColor(white: 1, alpha: 0.7)
        outcome.translatesAutoresizingMaskIntoConstraints = false
        row.addSubview(outcome)

        let date = UILabel()
        date.text = r.dateText
        date.font = .systemFont(ofSize: 13, weight: .semibold)
        date.textColor = UIColor(white: 1, alpha: 0.85)
        date.textAlignment = .right
        date.translatesAutoresizingMaskIntoConstraints = false
        row.addSubview(date)

        let duration = UILabel()
        duration.text = r.durationText
        duration.font = .systemFont(ofSize: 12, weight: .medium)
        duration.textColor = Theme.gold
        duration.textAlignment = .right
        duration.translatesAutoresizingMaskIntoConstraints = false
        row.addSubview(duration)

        NSLayoutConstraint.activate([
            pill.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 12),
            pill.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            pill.widthAnchor.constraint(equalToConstant: 64),
            pill.heightAnchor.constraint(equalToConstant: 24),

            game.leadingAnchor.constraint(equalTo: pill.trailingAnchor, constant: 14),
            game.topAnchor.constraint(equalTo: row.topAnchor, constant: 11),

            outcome.leadingAnchor.constraint(equalTo: game.leadingAnchor),
            outcome.topAnchor.constraint(equalTo: game.bottomAnchor, constant: 1),
            outcome.trailingAnchor.constraint(lessThanOrEqualTo: date.leadingAnchor, constant: -10),

            date.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -14),
            date.topAnchor.constraint(equalTo: row.topAnchor, constant: 11),

            duration.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -14),
            duration.topAnchor.constraint(equalTo: date.bottomAnchor, constant: 1),
        ])
        return row
    }

    private func emptyView() -> UIView {
        let v = UIView()
        v.heightAnchor.constraint(equalToConstant: 200).isActive = true
        let label = UILabel()
        label.text = viewModel.emptyText
        label.numberOfLines = 0
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = UIColor(white: 1, alpha: 0.7)
        label.translatesAutoresizingMaskIntoConstraints = false
        v.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: v.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: v.centerYAnchor),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: v.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(lessThanOrEqualTo: v.trailingAnchor, constant: -20),
        ])
        return v
    }
}

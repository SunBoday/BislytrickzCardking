import UIKit

final class SetiingVC: AppViewController {

    private let viewModel = SettingsViewModel()
    private var rowDestinations: [SettingsDestination] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        let header = installHeader(title: viewModel.title, subtitle: viewModel.subtitle)

        let column = UIStackView()
        column.axis = .vertical
        column.spacing = 12
        column.distribution = .fillEqually
        column.translatesAutoresizingMaskIntoConstraints = false
        for (i, item) in viewModel.rows.enumerated() {
            let row = UIFactory.menuRow(title: item.title, asset: item.asset, accent: accent(for: item.destination))
            row.tag = i
            row.addTarget(self, action: #selector(rowTapped(_:)), for: .touchUpInside)
            column.addArrangedSubview(row)
        }
        rowDestinations = viewModel.rows.map { $0.destination }
        view.addSubview(column)

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            column.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 14),
            column.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            column.widthAnchor.constraint(equalToConstant: 540),
            column.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -16),
        ])
    }

    private func accent(for destination: SettingsDestination) -> UIColor {
        switch destination {
        case .dashboard: return Theme.teal
        case .history:   return Theme.purple
        case .about:     return Theme.green
        case .privacy:   return Theme.tealLo
        case .rating:    return Theme.gold
        }
    }

    private func makeViewController(for destination: SettingsDestination) -> UIViewController {
        switch destination {
        case .dashboard: return DashboardVC()
        case .history:   return HistoryVC()
        case .about:     return AboutUsVC()
        case .privacy:   return BislytrickzPrivacyVC()
        case .rating:    return RatingVC()
        }
    }

    @objc private func rowTapped(_ sender: UIControl) {
        guard sender.tag < rowDestinations.count else { return }
        let vc = makeViewController(for: rowDestinations[sender.tag])
        navigationController?.pushViewController(vc, animated: true)
    }
}

import UIKit

final class DashboardVC: AppViewController {

    private let viewModel = DashboardViewModel()
    private let tileAccents: [UIColor] = [Theme.cream, Theme.green, Theme.gold, Theme.teal]
    private let gameColors: [UIColor] = [Theme.teal, Theme.purple, Theme.green]

    override func viewDidLoad() {
        super.viewDidLoad()
        let header = installHeader(title: viewModel.title, subtitle: viewModel.subtitle)

        let tileViews = viewModel.tiles.enumerated().map { i, tile in
            StatTile(value: tile.value, caption: tile.caption,
                     accent: tileAccents[i % tileAccents.count])
        }
        let tiles = UIStackView(arrangedSubviews: tileViews)
        tiles.axis = .horizontal
        tiles.spacing = 14
        tiles.distribution = .fillEqually
        tiles.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tiles)

        let playsPanel = chartPanel(title: viewModel.playsTitle, series: viewModel.playsByGame)
        let winsPanel = chartPanel(title: viewModel.winsTitle, series: viewModel.winsByGame)

        let charts = UIStackView(arrangedSubviews: [playsPanel, winsPanel])
        charts.axis = .horizontal
        charts.spacing = 16
        charts.distribution = .fillEqually
        charts.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(charts)

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            tiles.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 14),
            tiles.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 24),
            tiles.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -24),
            tiles.heightAnchor.constraint(equalToConstant: 84),

            charts.topAnchor.constraint(equalTo: tiles.bottomAnchor, constant: 16),
            charts.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 24),
            charts.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -24),
            charts.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -16),
        ])
    }

    private func chartPanel(title: String, series: [DashboardViewModel.Series]) -> UIView {
        let panel = UIFactory.panel()
        panel.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = title
        label.font = .systemFont(ofSize: 15, weight: .heavy)
        label.textColor = Theme.gold
        label.translatesAutoresizingMaskIntoConstraints = false
        panel.addSubview(label)

        let chart = BarChartView()
        chart.bars = series.enumerated().map { i, s in
            BarChartView.Bar(label: s.label, value: CGFloat(s.value),
                             color: gameColors[i % gameColors.count])
        }
        chart.translatesAutoresizingMaskIntoConstraints = false
        panel.addSubview(chart)

        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: panel.topAnchor, constant: 12),
            label.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 16),

            chart.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 8),
            chart.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 10),
            chart.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -10),
            chart.bottomAnchor.constraint(equalTo: panel.bottomAnchor, constant: -10),
        ])
        return panel
    }
}

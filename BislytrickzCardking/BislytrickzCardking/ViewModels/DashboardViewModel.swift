import Foundation

struct DashboardViewModel {

    struct Tile { let value: String; let caption: String }
    struct Series { let label: String; let value: Int }

    let title = K.Title.dashboard
    let subtitle = K.Subtitle.dashboard
    let playsTitle = K.Stats.playsByGame
    let winsTitle = K.Stats.winsByGame

    private let stats = GameStats.shared

    var tiles: [Tile] {
        [
            Tile(value: "\(stats.totalPlays)", caption: K.Stats.totalPlays),
            Tile(value: "\(stats.totalWins)", caption: K.Stats.totalWins),
            Tile(value: "\(Int((stats.winRate * 100).rounded()))%", caption: K.Stats.winRate),
            Tile(value: GameStats.formatDuration(stats.totalTime), caption: K.Stats.timePlayed),
        ]
    }

    var playsByGame: [Series] {
        GameKind.allCases.map { Series(label: shortLabel($0), value: stats.plays(for: $0.canonicalName)) }
    }

    var winsByGame: [Series] {
        GameKind.allCases.map { Series(label: shortLabel($0), value: stats.wins(for: $0.canonicalName)) }
    }

    private func shortLabel(_ kind: GameKind) -> String {
        kind == .acesKings ? "Aces&K" : kind.title
    }
}

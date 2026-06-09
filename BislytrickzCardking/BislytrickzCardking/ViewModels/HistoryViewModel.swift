import Foundation

struct HistoryViewModel {

    struct Row {
        let pillText: String
        let won: Bool
        let game: String
        let outcome: String
        let dateText: String
        let durationText: String
    }

    let title = K.Title.history
    let subtitle = K.Subtitle.history
    let emptyText = K.Stats.emptyHistory

    let rows: [Row]
    var isEmpty: Bool { rows.isEmpty }

    init() {
        rows = GameStats.shared.recent().map { r in
            Row(pillText: r.won ? "WON" : "PLAYED",
                won: r.won,
                game: r.game,
                outcome: r.outcome,
                dateText: GameStats.formatDate(r.date),
                durationText: "⏱ " + GameStats.formatDuration(r.duration))
        }
    }
}

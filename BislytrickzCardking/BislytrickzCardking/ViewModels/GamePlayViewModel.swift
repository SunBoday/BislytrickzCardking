import Foundation

class GamePlayViewModel {

    let gameName: String
    let rulesTitle: String
    let rulesBody: String

    private var startTime: Date?
    private var outcome = "Played"
    private var won = false
    private var recorded = false

    init(gameName: String, rulesTitle: String, rulesBody: String) {
        self.gameName = gameName
        self.rulesTitle = rulesTitle
        self.rulesBody = rulesBody
    }

    func startSession() {
        startTime = Date()
        outcome = "Played"
        won = false
        recorded = false
    }

    func setOutcome(_ text: String, won: Bool) {
        outcome = text
        self.won = won
    }

    func finishSession() {
        guard let start = startTime, !recorded else { return }
        recorded = true
        GameStats.shared.add(GameRecord(
            game: gameName,
            date: start,
            duration: Date().timeIntervalSince(start),
            outcome: outcome,
            won: won))
    }
}

final class MendikotViewModel: GamePlayViewModel {
    let engine = GameEngine()
    init() {
        super.init(gameName: K.Game.mendikot,
                   rulesTitle: K.Text.rulesTitle(for: K.Title.mendikot),
                   rulesBody: K.Text.mendikotRules)
    }
}

final class SolitaireViewModel: GamePlayViewModel {
    let engine = SolitaireEngine()
    init() {
        super.init(gameName: K.Game.acesKings,
                   rulesTitle: K.Text.rulesTitle(for: K.Title.acesKings),
                   rulesBody: K.Text.acesRules)
    }
}

final class BisleyViewModel: GamePlayViewModel {
    let engine = BisleyEngine()
    init() {
        super.init(gameName: K.Game.bisley,
                   rulesTitle: K.Text.rulesTitle(for: K.Title.bisley),
                   rulesBody: K.Text.bisleyRules)
    }
}

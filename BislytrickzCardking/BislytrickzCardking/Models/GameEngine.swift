import Foundation

class GameEngine {
    var state = GameState()

    private let handSize = 26

    func startNewRound() {
        var deck: [Card] = []
        for suit in Suit.allCases {
            for rank in Rank.allCases {
                deck.append(Card(suit: suit, rank: rank))
            }
        }
        deck.shuffle()

        state.youHand = Array(deck[0..<handSize]).sorted(by: sortForHand)
        state.cpuHand = Array(deck[handSize..<52])
        state.youCaptured = []
        state.cpuCaptured = []
        state.trick = Trick(leader: .you)
        state.trumpSuit = nil
        state.hiddenTrumpCard = nil
        state.trumpRevealed = false
        state.youTricks = 0
        state.cpuTricks = 0
        state.turn = .you
        state.lastWinner = nil
        state.phase = .dealing
        state.statusMessage = "Dealing the cards…"
    }

    func beginTrumpSelection() {
        state.phase = .hidingTrump
        state.statusMessage = "Pick a card to set as your hidden trump"
    }

    func sortForHand(_ a: Card, _ b: Card) -> Bool {
        if a.suit != b.suit { return a.suit.rawValue < b.suit.rawValue }
        return a.rank.power > b.rank.power
    }

    func playerHidesCard(_ card: Card) {
        guard state.phase == .hidingTrump,
              state.youHand.contains(card) else { return }
        state.hiddenTrumpCard = card
        state.trumpSuit = card.suit
        state.phase = .playing
        state.turn = .you
        state.trick = Trick(leader: .you)
        state.statusMessage = "Trump set (hidden from CPU). Your lead."
    }

    func canFollow(_ seat: Seat) -> Bool {
        guard let led = state.trick.ledSuit else { return true }
        return hand(seat).contains { $0.suit == led }
    }

    private func hand(_ seat: Seat) -> [Card] {
        seat == .you ? state.youHand : state.cpuHand
    }

    var playerMayOpenTrump: Bool {
        state.phase == .playing
            && state.turn == .you
            && !state.trumpRevealed
            && state.hiddenTrumpCard != nil
            && state.trick.ledSuit != nil
            && state.trick.youCard == nil
            && !canFollow(.you)
    }

    var isLegalLead: Bool { state.trick.ledSuit == nil }

    func playerCanPlay(_ card: Card) -> Bool {
        guard state.phase == .playing, state.turn == .you else { return false }
        guard state.youHand.contains(card) else { return false }
        guard let led = state.trick.ledSuit else { return true }

        if card.suit == led { return true }
        return !canFollow(.you)
    }

    @discardableResult
    func playerPlaysCard(_ card: Card, openTrump: Bool = false) -> Bool {
        guard playerCanPlay(card) else { return false }

        if openTrump, playerMayOpenTrump {
            revealTrump(openedBy: .you)
        }

        place(card, for: .you)
        advanceAfterPlay(justPlayed: .you)
        return true
    }

    func cpuPlay() {
        guard state.phase == .playing, state.turn == .cpu else { return }

        let card: Card
        if state.trick.ledSuit == nil {
            card = cpuLeadCard()
        } else {
            card = cpuResponseCard()
        }

        place(card, for: .cpu)
        advanceAfterPlay(justPlayed: .cpu)
    }

    private func cpuLeadCard() -> Card {
        let hand = state.cpuHand

        let nonTens = hand.filter { !$0.isTen }
        if let highish = nonTens.max(by: { $0.rank.power < $1.rank.power }),
           highish.rank.power >= 12 {
            return highish
        }

        let pool = nonTens.isEmpty ? hand : nonTens
        return pool.max(by: { $0.rank.power < $1.rank.power }) ?? hand[0]
    }

    private func cpuResponseCard() -> Card {
        let hand = state.cpuHand
        guard let led = state.trick.ledSuit,
              let opponentCard = state.trick.youCard else {
            return hand[0]
        }

        let followers = hand.filter { $0.suit == led }
        let tenAtStake = opponentCard.isTen

        if !followers.isEmpty {

            let winners = followers.filter { $0.rank.power > opponentCard.rank.power }
            if tenAtStake, let cheapestWin = winners.min(by: { $0.rank.power < $1.rank.power }) {
                return cheapestWin
            }
            if let cheapestWin = winners.min(by: { $0.rank.power < $1.rank.power }),
               opponentCard.rank.power >= 11 {

                return cheapestWin
            }

            let safe = followers.filter { !$0.isTen }
            let pool = safe.isEmpty ? followers : safe
            return pool.min(by: { $0.rank.power < $1.rank.power }) ?? followers[0]
        }

        if !state.trumpRevealed, let trump = state.trumpSuit {
            let trumps = hand.filter { $0.suit == trump }
            let worthIt = tenAtStake || opponentCard.rank.power >= 12
            if worthIt, let winningTrump = trumps.min(by: { $0.rank.power < $1.rank.power }) {
                revealTrump(openedBy: .cpu)
                return winningTrump
            }
        } else if state.trumpRevealed, let trump = state.trumpSuit {

            let trumps = hand.filter { $0.suit == trump }
            let worthIt = tenAtStake || opponentCard.rank.power >= 11
            if worthIt, let winningTrump = trumps.min(by: { $0.rank.power < $1.rank.power }) {
                return winningTrump
            }
        }

        let safe = hand.filter { !$0.isTen }
        let pool = safe.isEmpty ? hand : safe
        return pool.min(by: { $0.rank.power < $1.rank.power }) ?? hand[0]
    }

    private func place(_ card: Card, for seat: Seat) {
        if seat == .you {
            if let i = state.youHand.firstIndex(of: card) { state.youHand.remove(at: i) }
            state.trick.youCard = card
        } else {
            if let i = state.cpuHand.firstIndex(of: card) { state.cpuHand.remove(at: i) }
            state.trick.cpuCard = card
        }
    }

    private func advanceAfterPlay(justPlayed seat: Seat) {
        if state.trick.isComplete {

            return
        }

        state.turn = seat.opponent
        let nextName = seat.opponent == .you ? "Your" : "CPU's"
        if seat == .you {
            state.statusMessage = "CPU is responding…"
        } else {
            state.statusMessage = "CPU led \(state.trick.cpuCard!.label). \(nextName) turn."
        }
    }

    private func revealTrump(openedBy seat: Seat) {
        guard !state.trumpRevealed, let trump = state.trumpSuit else { return }
        state.trumpRevealed = true
        let who = seat == .you ? "You" : "CPU"
        state.statusMessage = "\(who) opened the trump — \(trump.symbol) \(trump.name)!"
    }

    var trickIsComplete: Bool { state.trick.isComplete }

    @discardableResult
    func resolveTrick() -> TrickOutcome? {
        guard let youCard = state.trick.youCard,
              let cpuCard = state.trick.cpuCard else { return nil }

        let winner = trickWinner(youCard: youCard, cpuCard: cpuCard)
        let capturedTens = (youCard.isTen ? 1 : 0) + (cpuCard.isTen ? 1 : 0)

        if winner == .you {
            state.youCaptured.append(contentsOf: [youCard, cpuCard])
            state.youTricks += 1
        } else {
            state.cpuCaptured.append(contentsOf: [youCard, cpuCard])
            state.cpuTricks += 1
        }

        state.lastWinner = winner
        state.turn = winner
        state.trick = Trick(leader: winner)

        if state.youHand.isEmpty && state.cpuHand.isEmpty {
            evaluateRound()
        } else {
            let who = winner == .you ? "You win" : "CPU wins"
            state.statusMessage = "\(who) the trick." + (capturedTens > 0 ? " 🔟×\(capturedTens) captured!" : "")
        }

        return TrickOutcome(winner: winner, youCard: youCard, cpuCard: cpuCard, capturedTens: capturedTens)
    }

    private func trickWinner(youCard: Card, cpuCard: Card) -> Seat {
        let leader = state.trick.leader
        let ledSuit = (leader == .you ? youCard : cpuCard).suit
        let trump = state.activeTrump

        let youIsTrump = trump != nil && youCard.suit == trump
        let cpuIsTrump = trump != nil && cpuCard.suit == trump

        if youIsTrump != cpuIsTrump {
            return youIsTrump ? .you : .cpu
        }
        if youIsTrump && cpuIsTrump {
            return youCard.rank.power > cpuCard.rank.power ? .you : .cpu
        }

        let youFollowed = youCard.suit == ledSuit
        let cpuFollowed = cpuCard.suit == ledSuit
        if youFollowed != cpuFollowed {
            return youFollowed ? .you : .cpu
        }

        if youFollowed && cpuFollowed {
            return youCard.rank.power > cpuCard.rank.power ? .you : .cpu
        }
        return leader
    }

    private func evaluateRound() {
        let yt = state.youTens
        let ct = state.cpuTens

        if yt == 4 {
            state.youScore += 3
            state.statusMessage = "MENDIKOT! You captured all four Tens!"
        } else if ct == 4 {
            state.cpuScore += 3
            state.statusMessage = "CPU MENDIKOT! The CPU swept all four Tens."
        } else if yt >= 3 {
            state.youScore += 1
            state.statusMessage = "You win the hand with \(yt) Tens."
        } else if ct >= 3 {
            state.cpuScore += 1
            state.statusMessage = "CPU wins the hand with \(ct) Tens."
        } else {

            if state.youTricks > state.cpuTricks {
                state.youScore += 1
                state.statusMessage = "Tens split 2-2 — you win on tricks (\(state.youTricks)-\(state.cpuTricks))."
            } else if state.cpuTricks > state.youTricks {
                state.cpuScore += 1
                state.statusMessage = "Tens split 2-2 — CPU wins on tricks (\(state.cpuTricks)-\(state.youTricks))."
            } else {
                state.statusMessage = "A dead heat — 2 Tens and 13 tricks each. No score."
            }
        }

        state.phase = .roundOver
    }

    func countTens(_ cards: [Card]) -> Int { cards.filter { $0.isTen }.count }
}

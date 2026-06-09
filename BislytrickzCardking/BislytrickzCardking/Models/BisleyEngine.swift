import Foundation

enum BisleyPile: Equatable, Hashable {
    case ace(Int)
    case king(Int)
    case column(Int)
}

struct BisleyState {
    var ace: [[Card]] = [[], [], [], []]
    var king: [[Card]] = [[], [], [], []]
    var columns: [[Card]] = Array(repeating: [], count: 13)
    var moves: Int = 0

    var foundationCount: Int {
        ace.reduce(0) { $0 + $1.count } + king.reduce(0) { $0 + $1.count }
    }
    var isWon: Bool { foundationCount == 52 }
}

final class BisleyEngine {

    private(set) var state = BisleyState()
    private var history: [BisleyState] = []

    var canUndo: Bool { !history.isEmpty }

    private let columnSizes = [3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4, 4]

    func newGame() {
        var deck: [Card] = []
        for suit in Suit.allCases {
            for rank in Rank.allCases { deck.append(Card(suit: suit, rank: rank)) }
        }

        let aces = Suit.allCases.map { Card(suit: $0, rank: .ace) }
        var rest = deck.filter { $0.rank != .ace }
        rest.shuffle()

        var s = BisleyState()
        s.ace = aces.map { [$0] }
        s.king = [[], [], [], []]
        s.columns = Array(repeating: [], count: 13)
        var idx = 0
        for (col, size) in columnSizes.enumerated() {
            s.columns[col] = Array(rest[idx..<idx + size])
            idx += size
        }
        state = s
        history = []
    }

    func topCard(_ pile: BisleyPile) -> Card? {
        switch pile {
        case .ace(let i): return state.ace[i].last
        case .king(let i): return state.king[i].last
        case .column(let i): return state.columns[i].last
        }
    }

    func isMovableSource(_ pile: BisleyPile) -> Bool {
        if case .column(let i) = pile { return !state.columns[i].isEmpty }
        return false
    }

    func canPlace(_ card: Card, on dest: BisleyPile) -> Bool {
        switch dest {
        case .ace(let i):
            guard let top = state.ace[i].last else { return false }
            return card.suit == top.suit && card.rank.lowAceValue == top.rank.lowAceValue + 1
        case .king(let i):
            if let top = state.king[i].last {
                return card.suit == top.suit && card.rank.lowAceValue == top.rank.lowAceValue - 1
            }
            return card.rank == .king
        case .column(let i):
            guard let top = state.columns[i].last else { return false }
            return card.suit == top.suit && abs(card.rank.lowAceValue - top.rank.lowAceValue) == 1
        }
    }

    func foundationDestination(for card: Card) -> BisleyPile? {
        for i in 0..<4 where canPlace(card, on: .ace(i)) { return .ace(i) }
        for i in 0..<4 where canPlace(card, on: .king(i)) { return .king(i) }
        return nil
    }

    func legalDestinations(from src: BisleyPile) -> [BisleyPile] {
        guard isMovableSource(src), let card = topCard(src) else { return [] }
        var dests: [BisleyPile] = []
        for i in 0..<4 where canPlace(card, on: .ace(i)) { dests.append(.ace(i)) }
        for i in 0..<4 where canPlace(card, on: .king(i)) { dests.append(.king(i)) }
        for i in 0..<13 {
            if case .column(let si) = src, si == i { continue }
            if canPlace(card, on: .column(i)) { dests.append(.column(i)) }
        }
        return dests
    }

    @discardableResult
    func move(from src: BisleyPile, to dest: BisleyPile) -> Bool {
        guard isMovableSource(src), let card = topCard(src), canPlace(card, on: dest) else { return false }
        pushHistory()
        removeTop(src)
        append(card, to: dest)
        state.moves += 1
        return true
    }

    @discardableResult
    func sendToFoundation(from src: BisleyPile) -> BisleyPile? {
        guard isMovableSource(src), let card = topCard(src),
              let dest = foundationDestination(for: card) else { return nil }
        _ = move(from: src, to: dest)
        return dest
    }

    func undo() {
        guard let prev = history.popLast() else { return }
        state = prev
    }

    private func pushHistory() {
        history.append(state)
        if history.count > 500 { history.removeFirst() }
    }

    private func removeTop(_ pile: BisleyPile) {
        switch pile {
        case .ace(let i): state.ace[i].removeLast()
        case .king(let i): state.king[i].removeLast()
        case .column(let i): state.columns[i].removeLast()
        }
    }

    private func append(_ card: Card, to pile: BisleyPile) {
        switch pile {
        case .ace(let i): state.ace[i].append(card)
        case .king(let i): state.king[i].append(card)
        case .column(let i): state.columns[i].append(card)
        }
    }
}

import Foundation

extension Rank {

    var lowAceValue: Int {
        self == .ace ? 1 : rawValue
    }
}

enum SolitairePile: Equatable, Hashable {
    case stock
    case waste
    case ace(Int)
    case king(Int)
    case reserve(Int)
    case tableau(Int)
}

struct SolitaireState {
    var stock: [Card] = []
    var waste: [Card] = []
    var ace: [[Card]] = [[], [], [], []]
    var king: [[Card]] = [[], [], [], []]
    var reserve: [[Card]] = [[], []]
    var tableau: [[Card]] = [[], [], [], []]
    var moves: Int = 0

    var foundationCount: Int {
        ace.reduce(0) { $0 + $1.count } + king.reduce(0) { $0 + $1.count }
    }
    var isWon: Bool { foundationCount == 52 }
}

final class SolitaireEngine {

    private(set) var state = SolitaireState()
    private var history: [SolitaireState] = []

    var canUndo: Bool { !history.isEmpty }
    var stockEmpty: Bool { state.stock.isEmpty }

    func newGame() {
        var deck: [Card] = []
        for suit in Suit.allCases {
            for rank in Rank.allCases { deck.append(Card(suit: suit, rank: rank)) }
        }
        let aces = deck.filter { $0.rank == .ace }
        let kings = deck.filter { $0.rank == .king }
        var rest = deck.filter { $0.rank != .ace && $0.rank != .king }
        rest.shuffle()

        var s = SolitaireState()
        s.ace = aces.map { [$0] }
        s.king = kings.map { [$0] }
        s.reserve[0] = Array(rest[0..<13])
        s.reserve[1] = Array(rest[13..<26])
        for i in 0..<4 { s.tableau[i] = [rest[26 + i]] }
        s.stock = Array(rest[30..<44])
        s.waste = []
        state = s
        history = []
    }

    func topCard(_ pile: SolitairePile) -> Card? {
        switch pile {
        case .stock: return state.stock.last
        case .waste: return state.waste.last
        case .ace(let i): return state.ace[i].last
        case .king(let i): return state.king[i].last
        case .reserve(let i): return state.reserve[i].last
        case .tableau(let i): return state.tableau[i].last
        }
    }

    func isMovableSource(_ pile: SolitairePile) -> Bool {
        switch pile {
        case .waste: return !state.waste.isEmpty
        case .reserve(let i): return !state.reserve[i].isEmpty
        case .tableau(let i): return !state.tableau[i].isEmpty
        default: return false
        }
    }

    func canPlace(_ card: Card, on dest: SolitairePile) -> Bool {
        switch dest {
        case .ace(let i):
            guard let top = state.ace[i].last else { return false }
            return card.rank.lowAceValue == top.rank.lowAceValue + 1
        case .king(let i):
            guard let top = state.king[i].last else { return false }
            return card.rank.lowAceValue == top.rank.lowAceValue - 1
        case .tableau(let i):
            return state.tableau[i].isEmpty
        case .stock, .waste, .reserve:
            return false
        }
    }

    func foundationDestination(for card: Card) -> SolitairePile? {
        for i in 0..<4 where canPlace(card, on: .ace(i)) { return .ace(i) }
        for i in 0..<4 where canPlace(card, on: .king(i)) { return .king(i) }
        return nil
    }

    func legalDestinations(from src: SolitairePile) -> [SolitairePile] {
        guard isMovableSource(src), let card = topCard(src) else { return [] }
        var dests: [SolitairePile] = []
        for i in 0..<4 where canPlace(card, on: .ace(i)) { dests.append(.ace(i)) }
        for i in 0..<4 where canPlace(card, on: .king(i)) { dests.append(.king(i)) }
        for i in 0..<4 where canPlace(card, on: .tableau(i)) {

            if case .tableau = src { continue }
            dests.append(.tableau(i))
        }
        return dests
    }

    @discardableResult
    func dealStock() -> Bool {
        guard !state.stock.isEmpty else { return false }
        pushHistory()
        state.waste.append(state.stock.removeLast())
        state.moves += 1
        return true
    }

    @discardableResult
    func move(from src: SolitairePile, to dest: SolitairePile) -> Bool {
        guard isMovableSource(src), let card = topCard(src), canPlace(card, on: dest) else {
            return false
        }
        pushHistory()
        removeTop(src)
        append(card, to: dest)
        state.moves += 1
        return true
    }

    @discardableResult
    func sendToFoundation(from src: SolitairePile) -> SolitairePile? {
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
        if history.count > 400 { history.removeFirst() }
    }

    private func removeTop(_ pile: SolitairePile) {
        switch pile {
        case .waste: state.waste.removeLast()
        case .reserve(let i): state.reserve[i].removeLast()
        case .tableau(let i): state.tableau[i].removeLast()
        case .ace(let i): state.ace[i].removeLast()
        case .king(let i): state.king[i].removeLast()
        case .stock: state.stock.removeLast()
        }
    }

    private func append(_ card: Card, to pile: SolitairePile) {
        switch pile {
        case .ace(let i): state.ace[i].append(card)
        case .king(let i): state.king[i].append(card)
        case .tableau(let i): state.tableau[i].append(card)
        case .reserve(let i): state.reserve[i].append(card)
        case .waste: state.waste.append(card)
        case .stock: state.stock.append(card)
        }
    }
}

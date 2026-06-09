import UIKit

enum Suit: Int, CaseIterable {
    case spades, hearts, diamonds, clubs

    var symbol: String {
        switch self {
        case .spades: return "♠"
        case .hearts: return "♥"
        case .diamonds: return "♦"
        case .clubs: return "♣"
        }
    }

    var isRed: Bool { self == .hearts || self == .diamonds }

    var color: UIColor {
        isRed
            ? UIColor(red: 0.82, green: 0.10, blue: 0.16, alpha: 1)
            : UIColor(red: 0.10, green: 0.10, blue: 0.16, alpha: 1)
    }

    var labelColor: UIColor {
        isRed
            ? UIColor(red: 1.0, green: 0.45, blue: 0.45, alpha: 1)
            : UIColor(red: 0.80, green: 0.88, blue: 1.0, alpha: 1)
    }

    var name: String {
        switch self {
        case .spades: return "Spades"
        case .hearts: return "Hearts"
        case .diamonds: return "Diamonds"
        case .clubs: return "Clubs"
        }
    }
}

enum Rank: Int, CaseIterable {
    case two = 2, three, four, five, six, seven, eight, nine, ten, jack, queen, king, ace

    var display: String {
        switch self {
        case .ace: return "A"
        case .king: return "K"
        case .queen: return "Q"
        case .jack: return "J"
        default: return "\(rawValue)"
        }
    }

    var power: Int {
        switch self {
        case .ace: return 14
        case .king: return 13
        case .queen: return 12
        case .jack: return 11
        default: return rawValue
        }
    }

    var isFace: Bool { self == .jack || self == .queen || self == .king }
}

struct Card: Equatable {
    let suit: Suit
    let rank: Rank

    var isTen: Bool { rank == .ten }

    var label: String { "\(rank.display)\(suit.symbol)" }

    static func == (lhs: Card, rhs: Card) -> Bool {
        lhs.suit == rhs.suit && lhs.rank == rhs.rank
    }
}

enum GamePhase {
    case dealing
    case hidingTrump
    case playing
    case roundOver
}

enum Seat {
    case you, cpu

    var opponent: Seat { self == .you ? .cpu : .you }
    var isPlayer: Bool { self == .you }
}

struct Trick {
    var leader: Seat
    var youCard: Card?
    var cpuCard: Card?

    var ledSuit: Suit? {
        switch leader {
        case .you: return youCard?.suit
        case .cpu: return cpuCard?.suit
        }
    }

    func card(for seat: Seat) -> Card? {
        seat == .you ? youCard : cpuCard
    }

    var isComplete: Bool { youCard != nil && cpuCard != nil }
}

struct TrickOutcome {
    let winner: Seat
    let youCard: Card
    let cpuCard: Card
    var capturedTens: Int
}

struct GameState {
    var youHand: [Card] = []
    var cpuHand: [Card] = []

    var youCaptured: [Card] = []
    var cpuCaptured: [Card] = []

    var trick: Trick = Trick(leader: .you)

    var trumpSuit: Suit? = nil
    var hiddenTrumpCard: Card? = nil
    var trumpRevealed: Bool = false

    var phase: GamePhase = .dealing
    var turn: Seat = .you

    var youScore: Int = 0
    var cpuScore: Int = 0
    var roundNumber: Int = 1

    var youTricks: Int = 0
    var cpuTricks: Int = 0

    var statusMessage: String = ""
    var lastWinner: Seat? = nil

    var youTens: Int { youCaptured.filter { $0.isTen }.count }
    var cpuTens: Int { cpuCaptured.filter { $0.isTen }.count }

    var activeTrump: Suit? { trumpRevealed ? trumpSuit : nil }
}

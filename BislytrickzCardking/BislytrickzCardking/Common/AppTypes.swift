import Foundation

enum GameKind: CaseIterable {
    case mendikot, acesKings, bisley

    var title: String {
        switch self {
        case .mendikot:  return K.Title.mendikot
        case .acesKings: return K.Title.acesKings
        case .bisley:    return K.Title.bisley
        }
    }

    var canonicalName: String {
        switch self {
        case .mendikot:  return K.Game.mendikot
        case .acesKings: return K.Game.acesKings
        case .bisley:    return K.Game.bisley
        }
    }

    var tag: String {
        switch self {
        case .mendikot:  return "Trick-Taking Duel\nYou vs CPU"
        case .acesKings: return "Patience\nAces up · Kings down"
        case .bisley:    return "Open Solitaire\n13 columns"
        }
    }

    var signatureSuit: Suit {
        switch self {
        case .mendikot:  return .spades
        case .acesKings: return .hearts
        case .bisley:    return .clubs
        }
    }

    var signatureRank: Rank {
        switch self {
        case .mendikot:  return .ace
        case .acesKings: return .king
        case .bisley:    return .queen
        }
    }

    var suitSymbol: String { signatureSuit.symbol }
}

enum SettingsDestination {
    case dashboard, history, about, privacy, rating
}

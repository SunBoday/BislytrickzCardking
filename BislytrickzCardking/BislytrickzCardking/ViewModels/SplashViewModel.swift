import Foundation

struct SplashViewModel {
    let title = K.App.name
    let tagline = K.App.tagline
    let startButtonTitle = K.Button.letsGetStart

    struct FanCard { let rank: Rank; let suit: Suit }
    let fanCards: [FanCard] = [
        FanCard(rank: .ace,   suit: .spades),
        FanCard(rank: .king,  suit: .hearts),
        FanCard(rank: .queen, suit: .clubs),
    ]
}

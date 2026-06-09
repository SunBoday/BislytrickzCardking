import Foundation

struct HomeViewModel {
    let title = K.Title.home
    let subtitle = K.Subtitle.home
    let games: [GameKind] = GameKind.allCases
}

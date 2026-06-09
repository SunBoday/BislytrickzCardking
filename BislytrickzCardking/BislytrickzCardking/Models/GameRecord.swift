import Foundation

struct GameRecord: Codable {
    let game: String
    let date: Date
    let duration: TimeInterval
    let outcome: String
    let won: Bool

    var endDate: Date { date.addingTimeInterval(duration) }
}

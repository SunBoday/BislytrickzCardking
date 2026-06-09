import Foundation

final class GameStats {

    static let shared = GameStats()

    private let key = "card_master_game_records_v1"
    private(set) var records: [GameRecord]

    private init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([GameRecord].self, from: data) {
            records = decoded
        } else {
            records = []
        }
    }

    func add(_ record: GameRecord) {
        records.append(record)
        persist()
    }

    func clearAll() {
        records.removeAll()
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func recent(limit: Int? = nil) -> [GameRecord] {
        let sorted = records.sorted { $0.date > $1.date }
        if let limit = limit { return Array(sorted.prefix(limit)) }
        return sorted
    }

    var totalPlays: Int { records.count }
    var totalWins: Int { records.filter { $0.won }.count }
    var totalTime: TimeInterval { records.reduce(0) { $0 + $1.duration } }

    var winRate: Double {
        guard totalPlays > 0 else { return 0 }
        return Double(totalWins) / Double(totalPlays)
    }

    func plays(for game: String) -> Int { records.filter { $0.game == game }.count }
    func wins(for game: String) -> Int { records.filter { $0.game == game && $0.won }.count }

    static func formatDuration(_ t: TimeInterval) -> String {
        let total = max(0, Int(t.rounded()))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 { return String(format: "%dh %02dm", h, m) }
        if m > 0 { return String(format: "%dm %02ds", m, s) }
        return "\(s)s"
    }

    static func formatDate(_ d: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, h:mm a"
        return f.string(from: d)
    }
}

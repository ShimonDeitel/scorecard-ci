import Foundation

/// A single day's self-rating.
struct DailyScore: Identifiable, Codable, Equatable {
    let id: UUID
    var date: Date
    var score: Int          // 1...10
    var note: String?

    init(id: UUID = UUID(), date: Date = Date(), score: Int, note: String? = nil) {
        self.id = id
        self.date = date
        self.score = score
        self.note = (note?.isEmpty == true) ? nil : note
    }

    /// Calendar day this entry belongs to, for "already logged today" checks and grouping.
    var day: Date { Calendar.current.startOfDay(for: date) }
}

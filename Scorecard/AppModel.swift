import Foundation
import Combine

/// Owns the array of DailyScore entries, persisted as JSON in a Documents file.
/// Provides add/edit/delete plus computed streak & monthly-average stats.
@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var entries: [DailyScore] = []

    /// Wired in from ScorecardApp so gated stats can check Pro status.
    weak var store: Store?

    private let calendar = Calendar.current
    private let fileURL: URL = {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("scorecard_entries.json")
    }()

    init() {
        load()
    }

    // MARK: - Persistence

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        if let decoded = try? JSONDecoder().decode([DailyScore].self, from: data) {
            entries = decoded.sorted { $0.date > $1.date }
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    // MARK: - CRUD

    /// Today's entry, if one already exists.
    var todayEntry: DailyScore? {
        let today = calendar.startOfDay(for: Date())
        return entries.first { $0.day == today }
    }

    func addOrUpdateToday(score: Int, note: String?) {
        let today = calendar.startOfDay(for: Date())
        if let idx = entries.firstIndex(where: { $0.day == today }) {
            entries[idx].score = score
            entries[idx].note = (note?.isEmpty == true) ? nil : note
        } else {
            entries.append(DailyScore(date: Date(), score: score, note: note))
        }
        entries.sort { $0.date > $1.date }
        save()
    }

    func delete(_ entry: DailyScore) {
        entries.removeAll { $0.id == entry.id }
        save()
    }

    func delete(at offsets: IndexSet) {
        entries.remove(atOffsets: offsets)
        save()
    }

    // MARK: - Derived data

    /// Most recent N entries in chronological (oldest-first) order, for charting.
    func recent(days: Int) -> [DailyScore] {
        Array(entries.prefix(days)).sorted { $0.date < $1.date }
    }

    /// Current consecutive-day logging streak (counting back from today or yesterday).
    var currentStreak: Int {
        guard !entries.isEmpty else { return 0 }
        let sortedDays = Set(entries.map { $0.day })
        var streak = 0
        var cursor = calendar.startOfDay(for: Date())
        // Allow the streak to still count if today isn't logged yet but yesterday was.
        if !sortedDays.contains(cursor) {
            cursor = calendar.date(byAdding: .day, value: -1, to: cursor) ?? cursor
        }
        while sortedDays.contains(cursor) {
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return streak
    }

    /// Longest streak ever recorded.
    var bestStreak: Int {
        guard !entries.isEmpty else { return 0 }
        let days = Set(entries.map { $0.day }).sorted()
        var best = 0
        var current = 0
        var previous: Date?
        for day in days {
            if let prev = previous, let expected = calendar.date(byAdding: .day, value: 1, to: prev), expected == day {
                current += 1
            } else {
                current = 1
            }
            best = max(best, current)
            previous = day
        }
        return best
    }

    /// Average score for the current calendar month.
    var monthlyAverage: Double? {
        let now = Date()
        let comps = calendar.dateComponents([.year, .month], from: now)
        let monthEntries = entries.filter {
            let c = calendar.dateComponents([.year, .month], from: $0.date)
            return c.year == comps.year && c.month == comps.month
        }
        guard !monthEntries.isEmpty else { return nil }
        let total = monthEntries.reduce(0) { $0 + $1.score }
        return Double(total) / Double(monthEntries.count)
    }

    /// Average score per calendar month for the last N months, oldest first.
    func monthlyAverages(months: Int) -> [(label: String, average: Double)] {
        var result: [(String, Double)] = []
        let df = DateFormatter()
        df.dateFormat = "MMM"
        for offset in stride(from: months - 1, through: 0, by: -1) {
            guard let monthDate = calendar.date(byAdding: .month, value: -offset, to: Date()) else { continue }
            let comps = calendar.dateComponents([.year, .month], from: monthDate)
            let monthEntries = entries.filter {
                let c = calendar.dateComponents([.year, .month], from: $0.date)
                return c.year == comps.year && c.month == comps.month
            }
            guard !monthEntries.isEmpty else { continue }
            let avg = Double(monthEntries.reduce(0) { $0 + $1.score }) / Double(monthEntries.count)
            result.append((df.string(from: monthDate), avg))
        }
        return result
    }

    var overallAverage: Double? {
        guard !entries.isEmpty else { return nil }
        let total = entries.reduce(0) { $0 + $1.score }
        return Double(total) / Double(entries.count)
    }
}

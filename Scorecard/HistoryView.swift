import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var appModel: AppModel

    private var dateFormatter: DateFormatter {
        let df = DateFormatter()
        df.dateStyle = .medium
        return df
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ScorecardBackground()
                if appModel.entries.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(appModel.entries) { entry in
                            row(for: entry)
                        }
                        .onDelete(perform: appModel.delete)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("History")
        }
    }

    private func row(for entry: DailyScore) -> some View {
        HStack(spacing: 14) {
            Text("\(entry.score)")
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(ScoreColor.color(for: entry.score), in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(dateFormatter.string(from: entry.date))
                    .font(.subheadline.weight(.medium))
                if let note = entry.note, !note.isEmpty {
                    Text(note)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            Spacer()
        }
        .padding(.vertical, 4)
        .listRowBackground(Color.scorecardCard)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "list.bullet.clipboard")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("No entries yet")
                .font(.headline)
            Text("Log today's score from the Today tab to start your history.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

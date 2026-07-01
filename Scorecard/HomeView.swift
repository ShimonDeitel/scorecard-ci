import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appModel: AppModel
    @State private var score: Double = 7
    @State private var note: String = ""
    @State private var didSaveToday = false
    @FocusState private var noteFocused: Bool

    private var todayFormatted: String {
        let df = DateFormatter()
        df.dateStyle = .full
        return df.string(from: Date())
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ScorecardBackground()
                ScrollView {
                    VStack(spacing: 24) {
                        header

                        VStack(spacing: 20) {
                            scoreDial
                            slider
                        }
                        .scorecardCard(cornerRadius: 24)

                        noteField

                        saveButton
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Scorecard")
            .onAppear(perform: loadTodayIfPresent)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(todayFormatted)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(appModel.todayEntry == nil ? "How was today?" : "Today's entry")
                .font(.title2.weight(.bold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var scoreDial: some View {
        VStack(spacing: 6) {
            Text("\(Int(score))")
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .foregroundStyle(ScoreColor.color(for: Int(score)))
                .contentTransition(.numericText())
                .animation(.easeOut(duration: 0.15), value: score)
            Text("out of 10")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    private var slider: some View {
        VStack(spacing: 10) {
            Slider(value: $score, in: 1...10, step: 1) { editing in
                if !editing { Haptics.tap() }
            }
            .tint(Color.scorecardAccent)

            HStack {
                Text("1").font(.caption).foregroundStyle(.secondary)
                Spacer()
                Text("10").font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private var noteField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Note (optional)")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            TextField("What happened today?", text: $note, axis: .vertical)
                .focused($noteFocused)
                .lineLimit(3...5)
                .padding(12)
                .background(Color.scorecardField, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private var saveButton: some View {
        Button {
            noteFocused = false
            appModel.addOrUpdateToday(score: Int(score), note: note)
            Haptics.success()
            withAnimation { didSaveToday = true }
        } label: {
            Label(appModel.todayEntry == nil ? "Save today's score" : "Update today's score",
                  systemImage: "checkmark")
        }
        .prominentButton()
    }

    private func loadTodayIfPresent() {
        if let existing = appModel.todayEntry {
            score = Double(existing.score)
            note = existing.note ?? ""
            didSaveToday = true
        }
    }
}

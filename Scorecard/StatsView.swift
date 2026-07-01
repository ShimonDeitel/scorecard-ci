import SwiftUI
import Charts

struct StatsView: View {
    @EnvironmentObject var appModel: AppModel
    @EnvironmentObject var store: Store
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            ZStack {
                ScorecardBackground()
                ScrollView {
                    VStack(spacing: 24) {
                        if appModel.entries.isEmpty {
                            emptyState
                        } else {
                            trendChart
                            averageSummary
                            proSection
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Stats")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private var trendChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Last 30 days")
                .font(.headline)

            Chart(appModel.recent(days: 30)) { entry in
                LineMark(
                    x: .value("Date", entry.date, unit: .day),
                    y: .value("Score", entry.score)
                )
                .foregroundStyle(Color.scorecardAccent)
                .interpolationMethod(.monotone)

                PointMark(
                    x: .value("Date", entry.date, unit: .day),
                    y: .value("Score", entry.score)
                )
                .foregroundStyle(Color.scorecardAccent)
            }
            .chartYScale(domain: 1...10)
            .frame(height: 200)
        }
        .scorecardCard(cornerRadius: 20)
    }

    private var averageSummary: some View {
        HStack(spacing: 12) {
            statTile(title: "Overall Avg", value: formatted(appModel.overallAverage))
            statTile(title: "This Month", value: formatted(appModel.monthlyAverage))
            statTile(title: "Entries", value: "\(appModel.entries.count)")
        }
    }

    private func statTile(title: String, value: String) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.title3.weight(.bold))
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.scorecardCard, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    @ViewBuilder
    private var proSection: some View {
        if store.isPro {
            advancedStats
        } else {
            lockedStats
        }
    }

    private var advancedStats: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Advanced Stats", systemImage: "star.fill")
                .font(.headline)
                .foregroundStyle(Color.scorecardAccent)

            HStack(spacing: 12) {
                statTile(title: "Current Streak", value: "\(appModel.currentStreak)d")
                statTile(title: "Best Streak", value: "\(appModel.bestStreak)d")
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Monthly Averages")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)

                let monthly = appModel.monthlyAverages(months: 6)
                if monthly.isEmpty {
                    Text("Not enough data yet.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    Chart(monthly, id: \.label) { item in
                        BarMark(
                            x: .value("Month", item.label),
                            y: .value("Average", item.average)
                        )
                        .foregroundStyle(Color.scorecardAccent)
                        .cornerRadius(6)
                    }
                    .chartYScale(domain: 0...10)
                    .frame(height: 160)
                }
            }
        }
        .scorecardCard(cornerRadius: 20)
    }

    private var lockedStats: some View {
        VStack(spacing: 14) {
            Image(systemName: "lock.fill")
                .font(.system(size: 30))
                .foregroundStyle(Color.scorecardAccent)
            Text("Unlock Advanced Stats")
                .font(.headline)
            Text("Streaks and monthly averages are part of Scorecard Pro.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Unlock for \(store.displayPrice)") {
                showPaywall = true
            }
            .prominentButton()
        }
        .padding(.vertical, 10)
        .scorecardCard(cornerRadius: 20)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("No data yet")
                .font(.headline)
            Text("Log a few days to see your trend.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 80)
    }

    private func formatted(_ value: Double?) -> String {
        guard let value else { return "—" }
        return String(format: "%.1f", value)
    }
}

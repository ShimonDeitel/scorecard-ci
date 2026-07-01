import SwiftUI

struct PaywallView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var isPurchasing = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ZStack {
                ScorecardBackground()
                VStack(spacing: 28) {
                    Image(systemName: "chart.bar.xaxis")
                        .font(.system(size: 48))
                        .foregroundStyle(Color.scorecardAccent)
                        .padding(.top, 20)

                    VStack(spacing: 8) {
                        Text("Scorecard Pro")
                            .font(.title.weight(.bold))
                        Text("Unlock deeper insight into your trends.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        featureRow(icon: "flame.fill", title: "Streaks", detail: "Track your current and best logging streaks.")
                        featureRow(icon: "calendar", title: "Monthly Averages", detail: "See how each month compares at a glance.")
                        featureRow(icon: "infinity", title: "One-time purchase", detail: "Pay once, unlocked forever.")
                    }
                    .padding(.horizontal, 8)

                    Spacer()

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }

                    Button {
                        Task { await purchase() }
                    } label: {
                        if isPurchasing {
                            ProgressView().tint(.white)
                        } else {
                            Text("Unlock for \(store.displayPrice)")
                        }
                    }
                    .prominentButton()
                    .disabled(isPurchasing)

                    Button("Restore Purchases") {
                        Task {
                            await store.restore()
                            if store.isPro { dismiss() }
                        }
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }
                .padding(24)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .onChange(of: store.isPro) { _, newValue in
            if newValue { dismiss() }
        }
    }

    private func featureRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Color.scorecardAccent)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.semibold))
                Text(detail).font(.footnote).foregroundStyle(.secondary)
            }
        }
    }

    private func purchase() async {
        errorMessage = nil
        isPurchasing = true
        let success = await store.purchase()
        isPurchasing = false
        if !success && !store.isPro {
            errorMessage = "Purchase could not be completed."
        }
    }
}

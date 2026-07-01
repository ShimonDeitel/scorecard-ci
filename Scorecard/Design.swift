import SwiftUI
import UIKit

// MARK: - Minimalist, Apple-native color system
// Flat surfaces, system semantic colors (so Light AND Dark both look right),
// a single Apple-blue accent. No gradients.

extension Color {
    static let scorecardAccent = Color(red: 0/255, green: 122/255, blue: 255/255)  // #007AFF
    static let scorecardCard = Color(uiColor: .secondarySystemBackground)
    static let scorecardCard2 = Color(uiColor: .tertiarySystemBackground)
    static let scorecardField = Color(uiColor: .tertiarySystemFill)
    static let scorecardHair = Color(uiColor: .separator)
}

extension View {
    func scorecardCard(cornerRadius: CGFloat = 20) -> some View {
        self.padding(16)
            .background(Color.scorecardCard, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    func scorecardPill() -> some View {
        self.padding(.horizontal, 14).padding(.vertical, 8)
            .background(Color.scorecardCard, in: Capsule())
    }

    /// Primary action — a clean, flat Apple-blue filled capsule.
    func prominentButton() -> some View { self.buttonStyle(FilledAccentButtonStyle()) }
    /// Secondary action — flat tinted capsule.
    func softButton() -> some View { self.buttonStyle(SoftButtonStyle()) }
}

struct FilledAccentButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(Color.scorecardAccent, in: Capsule())
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct SoftButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.medium))
            .foregroundStyle(Color.scorecardAccent)
            .padding(.vertical, 12)
            .padding(.horizontal, 18)
            .background(Color.scorecardCard, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct ScorecardBackground: View {
    var body: some View { Color(uiColor: .systemBackground).ignoresSafeArea() }
}

enum Haptics {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func soft() { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func medium() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
}

/// Maps a 1-10 score to a shade of the accent color so the UI stays monochrome + blue only.
enum ScoreColor {
    static func color(for score: Int) -> Color {
        let clamped = max(1, min(10, score))
        let opacity = 0.35 + (Double(clamped) / 10.0) * 0.65
        return Color.scorecardAccent.opacity(opacity)
    }
}

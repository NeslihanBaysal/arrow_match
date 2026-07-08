import SwiftUI
import UIKit

private enum RewardStage {
    case choice
    case minigame
    case claimed(amount: Int)
}

struct WinOverlay: View {
    let levelNumber: Int
    let baseReward: Int
    let adManager: RewardedAdManager
    let onClaim: (Int) -> Void
    let onNext: () -> Void

    @State private var stage: RewardStage = .choice

    var body: some View {
        OverlayCard {
            switch stage {
            case .choice:
                choiceStage
            case .minigame:
                MultiplierGameView(baseReward: baseReward) { multiplier in
                    let amount = baseReward * multiplier
                    onClaim(amount)
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        stage = .claimed(amount: amount)
                    }
                }
            case .claimed(let amount):
                claimedStage(amount: amount)
            }
        }
        .onAppear {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }

    private var choiceStage: some View {
        VStack(spacing: 18) {
            OverlayBadge(
                emoji: "🎉",
                colors: [Color(red: 1.0, green: 0.82, blue: 0.25), Color(red: 1.0, green: 0.55, blue: 0.15)]
            )

            VStack(spacing: 6) {
                Text("Level \(levelNumber) Tamamlandı!")
                    .font(.title2.bold())
                    .foregroundColor(.primary)
                Text("+\(baseReward) Altın kazandın!")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 10) {
                OverlayButton(
                    title: "Al",
                    systemImage: "checkmark",
                    colors: [Color(red: 0.55, green: 0.6, blue: 0.68), Color(red: 0.35, green: 0.4, blue: 0.48)],
                    action: {
                        onClaim(baseReward)
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            stage = .claimed(amount: baseReward)
                        }
                    }
                )

                OverlayButton(
                    title: "Katla",
                    systemImage: "play.rectangle.fill",
                    colors: [Color(red: 1.0, green: 0.75, blue: 0.2), Color(red: 0.95, green: 0.55, blue: 0.1)],
                    action: startDoubleFlow
                )
            }
        }
    }

    private func claimedStage(amount: Int) -> some View {
        VStack(spacing: 18) {
            OverlayBadge(colors: [Color(red: 1.0, green: 0.85, blue: 0.3), Color(red: 1.0, green: 0.65, blue: 0.1)]) {
                CoinIcon(size: 52)
            }

            VStack(spacing: 6) {
                Text("+\(amount) Altın!")
                    .font(.title2.bold())
                    .foregroundColor(.primary)
                Text("Cüzdanına eklendi.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            OverlayButton(
                title: "Sonraki Level",
                systemImage: "arrow.right",
                colors: [Color(red: 0.3, green: 0.78, blue: 0.42), Color(red: 0.14, green: 0.58, blue: 0.3)],
                action: onNext
            )
        }
    }

    private func startDoubleFlow() {
        guard adManager.isReady else {
            // No ad available right now — don't block the reward flow on ad fill.
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                stage = .minigame
            }
            return
        }
        adManager.show {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                stage = .minigame
            }
        }
    }
}

/// The "stop the bar" reward-multiplier mini-game: a pointer sweeps back and forth over a
/// row of multiplier zones and the player taps to freeze it, banking whichever zone it lands on.
private struct MultiplierGameView: View {
    let baseReward: Int
    let onStopped: (Int) -> Void

    private static let multipliers = [1, 2, 3, 5, 3, 2, 1]
    private static let cycleDuration: Double = 1.3

    @State private var startDate = Date()
    @State private var stopped = false
    @State private var frozenProgress: CGFloat = 0

    var body: some View {
        VStack(spacing: 18) {
            Text("Ödülü Katla!")
                .font(.title2.bold())
                .foregroundColor(.primary)
            Text("Tam zamanında durdur, çarpanı kap!")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            TimelineView(.animation(paused: stopped)) { timeline in
                let progress = stopped ? frozenProgress : Self.progress(at: timeline.date, since: startDate)
                let hitIndex = zoneIndex(for: progress)
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        HStack(spacing: 3) {
                            ForEach(Self.multipliers.indices, id: \.self) { index in
                                zoneView(index, isHit: stopped && hitIndex == index)
                            }
                        }

                        Capsule()
                            .fill(Color.white)
                            .frame(width: 5, height: proxy.size.height + 12)
                            .shadow(color: .black.opacity(0.35), radius: 3)
                            .offset(x: progress * (proxy.size.width - 5), y: -6)
                    }
                }
            }
            .frame(height: 56)
            .padding(.horizontal, 2)

            OverlayButton(
                title: stopped ? "..." : "DUR!",
                systemImage: "hand.tap.fill",
                colors: stopped
                    ? [Color(red: 0.6, green: 0.6, blue: 0.6), Color(red: 0.45, green: 0.45, blue: 0.45)]
                    : [Color(red: 0.92, green: 0.35, blue: 0.35), Color(red: 0.75, green: 0.15, blue: 0.15)],
                action: stop
            )
            .disabled(stopped)
        }
    }

    private func zoneView(_ index: Int, isHit: Bool) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(zoneColor(index))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(Color.white.opacity(isHit ? 1 : 0.3), lineWidth: isHit ? 3 : 1)
                )
                .scaleEffect(isHit ? 1.15 : 1)
            Text("\(Self.multipliers[index])x")
                .font(.caption.bold())
                .foregroundColor(.white)
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isHit)
    }

    private func zoneColor(_ index: Int) -> Color {
        switch Self.multipliers[index] {
        case 5: return Color(red: 0.85, green: 0.3, blue: 0.75)
        case 3: return Color(red: 0.3, green: 0.55, blue: 0.9)
        case 2: return Color(red: 0.35, green: 0.75, blue: 0.4)
        default: return Color(red: 0.55, green: 0.6, blue: 0.68)
        }
    }

    private func zoneIndex(for progress: CGFloat) -> Int {
        min(Self.multipliers.count - 1, max(0, Int(progress * CGFloat(Self.multipliers.count))))
    }

    private func stop() {
        guard !stopped else { return }
        frozenProgress = Self.progress(at: Date(), since: startDate)
        stopped = true
        let multiplier = Self.multipliers[zoneIndex(for: frozenProgress)]
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            onStopped(multiplier)
        }
    }

    /// Triangle wave (0 → 1 → 0) driving the pointer back and forth across the bar.
    private static func progress(at date: Date, since start: Date) -> CGFloat {
        let elapsed = date.timeIntervalSince(start)
        let t = elapsed.truncatingRemainder(dividingBy: cycleDuration) / cycleDuration
        return CGFloat(t < 0.5 ? t * 2 : (1 - t) * 2)
    }
}

/// Shown before a gold-gated boost (shuffle, undo, extra bay slot) runs: the player picks
/// paying with gold or watching a rewarded ad. Spending gold is validated on the spot —
/// insufficient funds keeps the popup open with a message instead of silently failing.
struct SpendOrWatchOverlay: View {
    let actionTitle: String
    let cost: Int
    let goldBalance: Int
    let onSpendGold: () -> Void
    let onWatchAd: () -> Void
    let onCancel: () -> Void

    @State private var insufficientFunds = false

    var body: some View {
        OverlayCard(onClose: onCancel) {
            VStack(spacing: 16) {
                OverlayBadge(colors: [Color(red: 1.0, green: 0.85, blue: 0.3), Color(red: 1.0, green: 0.65, blue: 0.1)]) {
                    CoinIcon(size: 52)
                }

                VStack(spacing: 6) {
                    Text(actionTitle)
                        .font(.title2.bold())
                        .foregroundColor(.primary)
                    Text("Altınla mı, video izleyerek mi yapmak istersin?")
                        .font(.subheadline)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                }

                if insufficientFunds {
                    Text("Yeterli altının yok!")
                        .font(.footnote.bold())
                        .foregroundColor(Color(red: 0.85, green: 0.25, blue: 0.25))
                        .transition(.opacity)
                }

                HStack(spacing: 10) {
                    OverlayButton(
                        title: "\(cost) Altın",
                        systemImage: "checkmark",
                        colors: [Color(red: 1.0, green: 0.75, blue: 0.2), Color(red: 0.95, green: 0.55, blue: 0.1)],
                        action: trySpendGold
                    )

                    OverlayButton(
                        title: "İzle",
                        systemImage: "play.rectangle.fill",
                        colors: [Color(red: 0.3, green: 0.55, blue: 0.9), Color(red: 0.2, green: 0.4, blue: 0.75)],
                        action: onWatchAd
                    )
                }
            }
        }
    }

    private func trySpendGold() {
        if goldBalance >= cost {
            onSpendGold()
        } else {
            withAnimation { insufficientFunds = true }
        }
    }
}

/// Shown when the player taps the pause button: resume, restart the level, or leave to
/// the home screen. Blocks the board underneath like the win/lose overlays.
struct PauseMenuOverlay: View {
    let levelNumber: Int
    let onResume: () -> Void
    let onRestart: () -> Void
    let onHome: () -> Void

    var body: some View {
        OverlayCard {
            VStack(spacing: 18) {
                OverlayBadge(
                    emoji: "⏸️",
                    colors: [Color(red: 0.42, green: 0.58, blue: 0.88), Color(red: 0.22, green: 0.35, blue: 0.68)]
                )

                Text("Level \(levelNumber)")
                    .font(.title2.bold())
                    .foregroundColor(.primary)

                VStack(spacing: 10) {
                    OverlayButton(
                        title: "Devam Et",
                        systemImage: "play.fill",
                        colors: [Color(red: 0.3, green: 0.78, blue: 0.42), Color(red: 0.14, green: 0.58, blue: 0.3)],
                        action: onResume
                    )
                    OverlayButton(
                        title: "Baştan Başla",
                        systemImage: "arrow.clockwise",
                        colors: [Color(red: 0.3, green: 0.55, blue: 0.9), Color(red: 0.2, green: 0.4, blue: 0.75)],
                        action: onRestart
                    )
                    OverlayButton(
                        title: "Ana Menü",
                        systemImage: "house.fill",
                        colors: [Color(red: 0.55, green: 0.6, blue: 0.68), Color(red: 0.35, green: 0.4, blue: 0.48)],
                        action: onHome
                    )
                }
            }
        }
    }
}

struct LoseOverlay: View {
    let onRetry: () -> Void

    var body: some View {
        OverlayCard {
            VStack(spacing: 18) {
                OverlayBadge(
                    emoji: "🚧",
                    colors: [Color(red: 1.0, green: 0.55, blue: 0.4), Color(red: 0.85, green: 0.25, blue: 0.25)]
                )

                VStack(spacing: 6) {
                    Text("Peron Doldu!")
                        .font(.title2.bold())
                        .foregroundColor(.primary)
                    Text("Bekleme alanı doldu, hamle yapılamıyor.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }

                OverlayButton(
                    title: "Tekrar Dene",
                    systemImage: "arrow.clockwise",
                    colors: [Color(red: 0.92, green: 0.35, blue: 0.35), Color(red: 0.75, green: 0.15, blue: 0.15)],
                    action: onRetry
                )
            }
        }
        .onAppear {
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        }
    }
}

/// Gradient circular badge with a subtle ring and drop shadow, framing the overlay's icon.
private struct OverlayBadge<Content: View>: View {
    let colors: [Color]
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 92, height: 92)
                .shadow(color: colors.last!.opacity(0.45), radius: 14, y: 6)
            Circle()
                .strokeBorder(Color.white.opacity(0.6), lineWidth: 3)
                .frame(width: 92, height: 92)
            content
        }
    }
}

private extension OverlayBadge where Content == Text {
    init(emoji: String, colors: [Color]) {
        self.colors = colors
        self.content = Text(emoji).font(.system(size: 44))
    }
}

/// Full-width gradient capsule CTA shared by the win/lose overlays.
private struct OverlayButton: View {
    let title: String
    let systemImage: String
    let colors: [Color]
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title)
                    .font(.headline)
                Image(systemName: systemImage)
                    .font(.headline.bold())
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                Capsule().fill(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom))
            )
            .shadow(color: colors.last!.opacity(0.4), radius: 10, y: 5)
        }
        .buttonStyle(.plain)
    }
}

private struct OverlayCard<Content: View>: View {
    var onClose: (() -> Void)? = nil
    @ViewBuilder let content: Content
    @State private var appeared = false

    var body: some View {
        ZStack {
            Color.black.opacity(appeared ? 0.55 : 0).ignoresSafeArea()

            content
                .padding(.horizontal, 28)
                .padding(.vertical, 32)
                .frame(maxWidth: 340)
                .background(RoundedRectangle(cornerRadius: 26).fill(Color(red: 0.98, green: 0.96, blue: 0.91)))
                .overlay(
                    RoundedRectangle(cornerRadius: 26)
                        .strokeBorder(Color.black.opacity(0.08), lineWidth: 1)
                )
                .overlay(alignment: .topTrailing) {
                    if let onClose {
                        Button(action: onClose) {
                            Image(systemName: "xmark")
                                .font(.subheadline.bold())
                                .foregroundColor(Color.black.opacity(0.45))
                                .padding(9)
                                .background(Circle().fill(Color.black.opacity(0.06)))
                        }
                        .buttonStyle(.plain)
                        .padding(12)
                    }
                }
                .shadow(color: Color.black.opacity(0.25), radius: 24, y: 12)
                .padding(40)
                .scaleEffect(appeared ? 1 : 0.85)
                .opacity(appeared ? 1 : 0)
        }
        // The card is always drawn on a white background, but .primary/.secondary
        // follow the system appearance — force light so text stays readable in Dark Mode.
        .colorScheme(.light)
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                appeared = true
            }
        }
    }
}

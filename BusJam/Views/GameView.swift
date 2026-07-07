import SwiftUI

/// A grid/bay boost gated behind a gold-or-ad choice popup.
private enum BoostAction {
    case shuffle
    case undo
    case unlockBay

    var title: String {
        switch self {
        case .shuffle: return "Karıştır"
        case .undo: return "Geri Al"
        case .unlockBay: return "Peron Aç"
        }
    }

    var cost: Int {
        switch self {
        case .shuffle: return GameViewModel.shuffleGoldCost
        case .undo: return GameViewModel.undoGoldCost
        case .unlockBay: return GameViewModel.unlockBayGoldCost
        }
    }
}

struct GameView: View {
    @StateObject private var game: GameViewModel
    @StateObject private var adManager = RewardedAdManager()
    @State private var pendingBoost: BoostAction?
    @State private var isPaused = false
    let onHome: () -> Void

    init(levelNumber: Int = 1, onHome: @escaping () -> Void) {
        _game = StateObject(wrappedValue: GameViewModel(levelNumber: levelNumber))
        self.onHome = onHome
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.35, green: 0.55, blue: 0.85), Color(red: 0.55, green: 0.7, blue: 0.9)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 10) {
                TopBarView(levelNumber: game.levelNumber, remaining: game.remainingOnGrid, goldBalance: game.goldBalance, onPause: { isPaused = true })
                BusQueueView(buses: game.busQueue)

                GridView(game: game)
                    .padding(.horizontal)
                    .frame(maxHeight: .infinity)

                WaitingBayView(bay: game.bay, unlockedCount: game.unlockedBaySlots) {
                    pendingBoost = .unlockBay
                }

                HStack(spacing: 24) {
                    bottomButton(icon: "shuffle", label: "Karıştır") {
                        pendingBoost = .shuffle
                    }
                    bottomButton(icon: "arrow.uturn.backward", label: "Geri Al") {
                        pendingBoost = .undo
                    }
                }
                .padding(.bottom, 8)

                BannerAdView(adUnitID: AdUnitIDs.banner)
                    .frame(width: 320, height: 50)
                    .padding(.bottom, 8)
            }
            .padding(.top, 8)

            if game.isWon {
                WinOverlay(
                    levelNumber: game.levelNumber,
                    baseReward: GameViewModel.levelCompletionReward,
                    adManager: adManager,
                    onClaim: { amount in game.creditGold(amount) },
                    onNext: game.nextLevel
                )
            } else if game.isLost {
                LoseOverlay(onRetry: game.restart)
            }

            if let boost = pendingBoost {
                SpendOrWatchOverlay(
                    actionTitle: boost.title,
                    cost: boost.cost,
                    goldBalance: game.goldBalance,
                    onSpendGold: {
                        if game.spendGold(boost.cost) {
                            perform(boost)
                            pendingBoost = nil
                        }
                    },
                    onWatchAd: {
                        pendingBoost = nil
                        if adManager.isReady {
                            adManager.show { perform(boost) }
                        } else {
                            // No ad available right now — don't leave the player stuck
                            // with nothing happening; just perform the boost for free.
                            perform(boost)
                        }
                    },
                    onCancel: { pendingBoost = nil }
                )
            }

            if isPaused {
                PauseMenuOverlay(
                    levelNumber: game.levelNumber,
                    onResume: { isPaused = false },
                    onRestart: {
                        isPaused = false
                        game.restart()
                    },
                    onHome: {
                        isPaused = false
                        onHome()
                    }
                )
            }

            if let theme = game.justUnlockedTheme {
                ThemeUnlockOverlay(theme: theme, onClose: game.dismissThemeUnlock)
            }
        }
        .onAppear { adManager.preload() }
    }

    private func perform(_ boost: BoostAction) {
        switch boost {
        case .shuffle: game.shuffleGridAnimated()
        case .undo: game.undoLastMove()
        case .unlockBay: game.unlockNextBaySlot()
        }
    }

    private func bottomButton(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title2.bold())
                Text(label)
                    .font(.caption2.bold())
            }
            .foregroundColor(.white)
            .frame(width: 84, height: 56)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.black.opacity(0.25)))
        }
    }
}

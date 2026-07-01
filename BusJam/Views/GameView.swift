import SwiftUI

struct GameView: View {
    @StateObject private var game: GameViewModel
    @StateObject private var adManager = RewardedAdManager()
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
                TopBarView(levelNumber: game.levelNumber, difficulty: game.difficulty, remaining: game.remainingOnGrid, onHome: onHome, onRestart: game.restart)
                BusQueueView(buses: game.busQueue)

                GridView(game: game)
                    .padding(.horizontal)
                    .frame(maxHeight: .infinity)

                WaitingBayView(bay: game.bay, unlockedCount: game.unlockedBaySlots) {
                    adManager.show { game.unlockNextBaySlot() }
                }

                HStack(spacing: 24) {
                    bottomButton(icon: "shuffle", label: "Karıştır") {
                        adManager.show { game.shuffleGrid() }
                    }
                    bottomButton(icon: "arrow.uturn.backward", label: "Geri Al") {
                        adManager.show { game.undoLastMove() }
                    }
                }
                .padding(.bottom, 8)

                BannerAdView(adUnitID: AdUnitIDs.banner)
                    .frame(width: 320, height: 50)
                    .padding(.bottom, 8)
            }
            .padding(.top, 8)

            if game.isWon {
                WinOverlay(levelNumber: game.levelNumber, onNext: game.nextLevel)
            } else if game.isLost {
                LoseOverlay(onRetry: game.restart)
            }
        }
        .onAppear { adManager.preload() }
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
            .overlay(alignment: .topTrailing) {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(.white, .red)
                    .background(Circle().fill(Color.white))
                    .offset(x: 6, y: -6)
            }
        }
    }
}

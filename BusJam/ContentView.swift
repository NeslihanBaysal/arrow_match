import SwiftUI

private enum Screen {
    case loading, onboarding, home, levelSelect, game
}

struct ContentView: View {
    @State private var screen: Screen = .loading
    @State private var levelToPlay: Int = LevelProgressStore.load()
    @State private var hasFinishedLoading = false

    var body: some View {
        ZStack {
            switch screen {
            case .loading:
                LoadingView()
                    .transition(.opacity)
            case .onboarding:
                OnboardingView(
                    onFinish: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            screen = .home
                        }
                    }
                )
                .transition(.opacity)
            case .home:
                HomeView(
                    startingLevel: LevelProgressStore.load(),
                    onStart: {
                        levelToPlay = LevelProgressStore.load()
                        withAnimation(.easeInOut(duration: 0.3)) {
                            screen = .game
                        }
                    },
                    onShowLevels: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            screen = .levelSelect
                        }
                    }
                )
                .transition(.opacity)
            case .levelSelect:
                LevelSelectView(
                    highestUnlocked: LevelProgressStore.load(),
                    onBack: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            screen = .home
                        }
                    },
                    onSelect: { level in
                        levelToPlay = level
                        withAnimation(.easeInOut(duration: 0.3)) {
                            screen = .game
                        }
                    }
                )
                .transition(.opacity)
            case .game:
                GameView(levelNumber: levelToPlay) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        screen = .home
                    }
                }
                .transition(.opacity)
            }
        }
        .statusBarHidden(false)
        .onAppear {
            guard !hasFinishedLoading else { return }
            hasFinishedLoading = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.easeInOut(duration: 0.35)) {
                    screen = OnboardingStore.hasCompleted() ? .home : .onboarding
                }
            }
        }
    }
}

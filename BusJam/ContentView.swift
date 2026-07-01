import SwiftUI

private enum Screen {
    case loading, home, game
}

struct ContentView: View {
    @State private var screen: Screen = .loading

    var body: some View {
        ZStack {
            switch screen {
            case .loading:
                LoadingView()
                    .transition(.opacity)
            case .home:
                HomeView(startingLevel: LevelProgressStore.load()) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        screen = .game
                    }
                }
                .transition(.opacity)
            case .game:
                GameView(levelNumber: LevelProgressStore.load()) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        screen = .home
                    }
                }
                .transition(.opacity)
            }
        }
        .statusBarHidden(false)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.easeInOut(duration: 0.35)) {
                    screen = .home
                }
            }
        }
    }
}

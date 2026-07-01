import SwiftUI

struct ContentView: View {
    @State private var isReady = false

    var body: some View {
        ZStack {
            if isReady {
                GameView(levelNumber: 1)
                    .transition(.opacity)
            } else {
                LoadingView()
                    .transition(.opacity)
            }
        }
        .statusBarHidden(false)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.easeInOut(duration: 0.35)) {
                    isReady = true
                }
            }
        }
    }
}

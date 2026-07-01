import SwiftUI

struct WinOverlay: View {
    let levelNumber: Int
    let onNext: () -> Void

    var body: some View {
        OverlayCard {
            VStack(spacing: 16) {
                Text("🎉")
                    .font(.system(size: 60))
                Text("Level \(levelNumber) Tamamlandı!")
                    .font(.title2.bold())
                Button(action: onNext) {
                    Text("Sonraki Level")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.green))
                }
            }
        }
    }
}

struct LoseOverlay: View {
    let onRetry: () -> Void

    var body: some View {
        OverlayCard {
            VStack(spacing: 16) {
                Text("🚧")
                    .font(.system(size: 60))
                Text("Peron Doldu!")
                    .font(.title2.bold())
                Text("Bekleme alanı doldu, hamle yapılamıyor.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                Button(action: onRetry) {
                    Text("Tekrar Dene")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.red))
                }
            }
        }
    }
}

private struct OverlayCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            Color.black.opacity(0.5).ignoresSafeArea()
            content
                .padding(28)
                .background(RoundedRectangle(cornerRadius: 22).fill(Color.white))
                .padding(40)
        }
    }
}

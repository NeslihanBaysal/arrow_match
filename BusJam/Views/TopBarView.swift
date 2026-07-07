import SwiftUI

struct TopBarView: View {
    let levelNumber: Int
    let remaining: Int
    let goldBalance: Int
    let onPause: () -> Void

    var body: some View {
        HStack(alignment: .top) {
            VStack(spacing: 6) {
                Button(action: onPause) {
                    Image(systemName: "pause.fill")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .shadow(color: .black.opacity(0.3), radius: 3, y: 2)
                }

                VStack(spacing: 0) {
                    Text("Kalan")
                        .font(.caption2.bold())
                        .foregroundColor(.white.opacity(0.85))
                    Text("\(remaining)")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Capsule().fill(Color.black.opacity(0.2)))
            }

            Spacer()

            VStack(spacing: 2) {
                Text("LEVEL \(levelNumber)")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.3), radius: 0, x: 1.5, y: 1.5)

                LevelThemeTrack(levelNumber: levelNumber)
            }
            .padding(.top, 10)

            Spacer()

            GoldBalanceBadge(amount: goldBalance)
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }
}

/// Big coin + pill balance, overlapping like a typical casual-game HUD.
private struct GoldBalanceBadge: View {
    let amount: Int

    var body: some View {
        HStack(spacing: -16) {
            CoinIcon(size: 38)
                .shadow(color: .black.opacity(0.2), radius: 3, y: 2)
                .zIndex(1)

            Text("\(amount)")
                .font(.headline.bold())
                .foregroundColor(Color(red: 0.15, green: 0.25, blue: 0.45))
                .padding(.leading, 22)
                .padding(.trailing, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(Color.white))
                .shadow(color: .black.opacity(0.15), radius: 3, y: 2)
        }
    }
}

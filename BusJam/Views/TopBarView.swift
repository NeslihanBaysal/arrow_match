import SwiftUI

struct TopBarView: View {
    let levelNumber: Int
    let remaining: Int
    let goldBalance: Int
    let onPause: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top) {
                VStack(spacing: 6) {
                    Button(action: onPause) {
                        Image(systemName: "pause.fill")
                            .font(.title3.bold())
                            .foregroundColor(Color(red: 0.2, green: 0.32, blue: 0.55))
                            .frame(width: 44, height: 44)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
                            .shadow(color: .black.opacity(0.2), radius: 3, y: 2)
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

                Text("LEVEL \(levelNumber)")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.3), radius: 0, x: 1.5, y: 1.5)
                    .padding(.top, 10)

                Spacer()

                GoldBalanceBadge(amount: goldBalance)
            }

            LevelThemeTrack(levelNumber: levelNumber)
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }
}

/// Big coin + pill balance + "add gold" button, overlapping like a typical casual-game HUD.
private struct GoldBalanceBadge: View {
    let amount: Int

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            HStack(spacing: -16) {
                CoinIcon(size: 38)
                    .shadow(color: .black.opacity(0.2), radius: 3, y: 2)

                Text("\(amount)")
                    .font(.headline.bold())
                    .foregroundColor(Color(red: 0.15, green: 0.25, blue: 0.45))
                    .padding(.leading, 22)
                    .padding(.trailing, 14)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.white))
                    .shadow(color: .black.opacity(0.15), radius: 3, y: 2)
            }

            Image(systemName: "plus")
                .font(.caption.bold())
                .foregroundColor(.white)
                .frame(width: 22, height: 22)
                .background(Circle().fill(Color(red: 0.25, green: 0.75, blue: 0.35)))
                .overlay(Circle().strokeBorder(Color.white, lineWidth: 2))
                .offset(x: 4, y: 4)
        }
    }
}

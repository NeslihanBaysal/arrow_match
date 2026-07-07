import SwiftUI

/// Small pill showing the player's gold balance, reused on the home screen and in-game top bar.
struct GoldBadge: View {
    let amount: Int

    var body: some View {
        HStack(spacing: 4) {
            CoinIcon(size: 14)
            Text("\(amount)")
                .font(.caption.bold())
                .foregroundColor(.white)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(Color.black.opacity(0.25)))
        .overlay(Capsule().strokeBorder(Color.white.opacity(0.25), lineWidth: 1))
    }
}

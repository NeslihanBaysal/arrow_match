import SwiftUI

/// A drawn gold coin, used instead of the 🪙 emoji (which Apple renders as a dull
/// silver/copper coin rather than gold).
struct CoinIcon: View {
    var size: CGFloat = 16

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 1.0, green: 0.9, blue: 0.45), Color(red: 0.88, green: 0.66, blue: 0.08)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
            Circle()
                .strokeBorder(Color(red: 0.62, green: 0.44, blue: 0.05), lineWidth: max(1, size * 0.06))
                .padding(size * 0.06)
            Text("$")
                .font(.system(size: size * 0.5, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.62, green: 0.44, blue: 0.05))
        }
        .frame(width: size, height: size)
    }
}

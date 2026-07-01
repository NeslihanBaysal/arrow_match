import SwiftUI

struct TopBarView: View {
    let levelNumber: Int
    let difficulty: LevelDifficulty
    let remaining: Int
    let onHome: () -> Void
    let onRestart: () -> Void

    var body: some View {
        HStack {
            HStack(spacing: 6) {
                Text("Level \(levelNumber)")
                    .font(.title2.bold())
                    .foregroundColor(.white)

                if let badge = difficulty.badgeText {
                    Text(badge)
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color.red))
                }
            }

            Spacer()

            VStack(spacing: 0) {
                Text("Kalan")
                    .font(.caption2.bold())
                    .foregroundColor(.white.opacity(0.8))
                Text("\(remaining)")
                    .font(.headline.bold())
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(Capsule().fill(Color.black.opacity(0.25)))

            Spacer()

            Button(action: onHome) {
                Image(systemName: "house.fill")
                    .font(.title3.bold())
                    .foregroundColor(.white)
                    .padding(8)
                    .background(Circle().fill(Color.black.opacity(0.25)))
            }

            Button(action: onRestart) {
                Image(systemName: "arrow.clockwise")
                    .font(.title3.bold())
                    .foregroundColor(.white)
                    .padding(8)
                    .background(Circle().fill(Color.black.opacity(0.25)))
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }
}

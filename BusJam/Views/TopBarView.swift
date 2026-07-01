import SwiftUI

struct TopBarView: View {
    let levelNumber: Int
    let remaining: Int
    let onRestart: () -> Void

    var body: some View {
        HStack {
            Text("Level \(levelNumber)")
                .font(.title2.bold())
                .foregroundColor(.white)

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

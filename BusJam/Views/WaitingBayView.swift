import SwiftUI

struct WaitingBayView: View {
    let bay: [CarTile?]
    let unlockedCount: Int
    let onUnlockTapped: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Array(bay.enumerated()), id: \.offset) { index, slot in
                if index < unlockedCount {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white.opacity(0.25))
                        .frame(width: 36, height: 36)
                        .overlay(
                            Group {
                                if let tile = slot {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(tile.color.color)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(Color.black.opacity(0.25), lineWidth: 1)
                                        )
                                }
                            }
                        )
                } else {
                    Button(action: onUnlockTapped) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.black.opacity(0.3))
                            .frame(width: 36, height: 36)
                            .overlay(
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.85))
                            )
                            .overlay(alignment: .topTrailing) {
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 14))
                                    .foregroundStyle(.white, .red)
                                    .background(Circle().fill(Color.white))
                                    .offset(x: 5, y: -5)
                            }
                    }
                }
            }
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color.black.opacity(0.15)))
        .padding(.horizontal)
    }
}

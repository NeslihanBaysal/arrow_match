import SwiftUI

/// Row of 5 themed icons (the current 5-level group) with the player's position highlighted.
struct LevelThemeTrack: View {
    let levelNumber: Int

    private var theme: LevelTheme { LevelTheme.theme(for: levelNumber) }
    private var currentIndex: Int { LevelTheme.position(for: levelNumber) }

    var body: some View {
        HStack(spacing: 8) {
            ForEach(theme.icons.indices, id: \.self) { index in
                let isCurrent = index == currentIndex
                Text(theme.icons[index])
                    .font(.system(size: isCurrent ? 24 : 18))
                    .frame(width: isCurrent ? 42 : 34, height: isCurrent ? 42 : 34)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(isCurrent ? Color.white : Color.white.opacity(0.35))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .strokeBorder(Color.white, lineWidth: isCurrent ? 2 : 0)
                    )
                    .shadow(color: .black.opacity(isCurrent ? 0.25 : 0), radius: 4, y: 2)
                    .scaleEffect(isCurrent ? 1.08 : 1)
            }
        }
    }
}

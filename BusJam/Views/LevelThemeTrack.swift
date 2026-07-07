import SwiftUI

/// Row of 5 themed icons (the current 5-level group) with the player's position highlighted.
/// When the player crosses into a new 5-level group, the whole row does a staggered 3D
/// card-flip and a brief "new theme" badge pops up to call out the change.
struct LevelThemeTrack: View {
    let levelNumber: Int

    @State private var lastGroupIndex: Int?
    @State private var spinCount: Double = 0
    @State private var showAnnouncement = false

    private var groupIndex: Int { (max(levelNumber, 1) - 1) / LevelTheme.groupSize }
    private var theme: LevelTheme { LevelTheme.theme(for: levelNumber) }
    private var currentIndex: Int { LevelTheme.position(for: levelNumber) }

    var body: some View {
        HStack(spacing: 5) {
            ForEach(theme.icons.indices, id: \.self) { index in
                let isCurrent = index == currentIndex
                Text(theme.icons[index])
                    .font(.system(size: isCurrent ? 17 : 13))
                    .frame(width: isCurrent ? 28 : 22, height: isCurrent ? 28 : 22)
                    .background(
                        RoundedRectangle(cornerRadius: 7)
                            .fill(isCurrent ? Color.white : Color.white.opacity(0.35))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 7)
                            .strokeBorder(Color.white, lineWidth: isCurrent ? 1.5 : 0)
                    )
                    .shadow(color: .black.opacity(isCurrent ? 0.25 : 0), radius: 3, y: 1.5)
                    .scaleEffect(isCurrent ? 1.08 : 1)
                    .rotation3DEffect(.degrees(spinCount * 360), axis: (x: 0, y: 1, z: 0))
                    .animation(.easeInOut(duration: 0.55).delay(Double(index) * 0.09), value: spinCount)
            }
        }
        .overlay {
            if showAnnouncement {
                Text("✨ \(theme.name)!")
                    .font(.caption.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color.black.opacity(0.8)))
                    .fixedSize()
                    .transition(.opacity.combined(with: .scale(scale: 0.7)))
            }
        }
        .onAppear { lastGroupIndex = groupIndex }
        .onChange(of: groupIndex) { newValue in
            if let last = lastGroupIndex, last != newValue {
                spinCount += 1
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    showAnnouncement = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                    withAnimation(.easeOut(duration: 0.4)) {
                        showAnnouncement = false
                    }
                }
            }
            lastGroupIndex = newValue
        }
    }
}

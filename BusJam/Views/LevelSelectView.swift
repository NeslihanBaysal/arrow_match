import SwiftUI

struct LevelSelectView: View {
    let highestUnlocked: Int
    let onBack: () -> Void
    let onSelect: (Int) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 5)

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.35, green: 0.55, blue: 0.85), Color(red: 0.55, green: 0.7, blue: 0.9)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                ZStack {
                    Text("Levels")
                        .font(.title2.bold())
                        .foregroundColor(.white)

                    HStack {
                        Button(action: onBack) {
                            Image(systemName: "chevron.left")
                                .font(.title3.bold())
                                .foregroundColor(.white)
                                .padding(8)
                                .background(Circle().fill(Color.black.opacity(0.25)))
                        }
                        Spacer()
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 12)

                ScrollView {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(1...LevelGenerator.totalLevels, id: \.self) { level in
                            levelCell(level)
                        }
                    }
                    .padding(16)
                }
            }
        }
    }

    private func levelCell(_ level: Int) -> some View {
        let isUnlocked = level <= highestUnlocked
        let isFrontier = level == highestUnlocked

        return Button {
            onSelect(level)
        } label: {
            RoundedRectangle(cornerRadius: 14)
                .fill(isFrontier ? Color.white : (isUnlocked ? Color.white.opacity(0.3) : Color.black.opacity(0.25)))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.white.opacity(isFrontier ? 1 : 0.3), lineWidth: isFrontier ? 3 : 1)
                )
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    if isUnlocked {
                        Text("\(level)")
                            .font(.headline.bold())
                            .foregroundColor(isFrontier ? Color(red: 0.2, green: 0.4, blue: 0.75) : .white)
                    } else {
                        Image(systemName: "lock.fill")
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
        }
        .disabled(!isUnlocked)
    }
}

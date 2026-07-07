import SwiftUI

struct GridView: View {
    @ObservedObject var game: GameViewModel

    var body: some View {
        GeometryReader { proxy in
            let spacing: CGFloat = 4
            let tileSize = min(
                (proxy.size.width - spacing * CGFloat(game.cols - 1)) / CGFloat(game.cols),
                (proxy.size.height - spacing * CGFloat(game.rows - 1)) / CGFloat(game.rows)
            )
            VStack(spacing: spacing) {
                ForEach(0..<game.rows, id: \.self) { row in
                    HStack(spacing: spacing) {
                        ForEach(0..<game.cols, id: \.self) { col in
                            if let returning = game.returningTile(atRow: row, col: col) {
                                ReturningTileView(tile: returning.tile, size: tileSize)
                            } else if let tile = game.tile(atRow: row, col: col) {
                                CarTileView(
                                    tile: tile,
                                    isBlocked: game.lastBlockedTileID == tile.id,
                                    size: tileSize
                                )
                                .onTapGesture { game.tap(tile) }
                                .animation(.easeInOut(duration: 0.15), value: game.lastBlockedTileID)
                            } else if let exiting = game.exitingTile(atRow: row, col: col) {
                                ExitingTileView(tile: exiting.tile, size: tileSize)
                            } else {
                                Color.clear.frame(width: tileSize, height: tileSize)
                            }
                        }
                    }
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .overlay {
                if game.isShuffling {
                    ShuffleCoverView()
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.5), value: game.isShuffling)
        }
    }
}

/// Hides the board behind a glowing cover while it reshuffles, so the swap itself never
/// flashes into view — it fades in, the tiles change underneath, then it fades back out.
private struct ShuffleCoverView: View {
    @State private var pulse = false

    var body: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(
                LinearGradient(
                    colors: [Color.white.opacity(0.97), Color(red: 0.72, green: 0.84, blue: 1.0).opacity(0.97)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
            )
            .overlay(
                VStack(spacing: 10) {
                    Image(systemName: "shuffle")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(Color(red: 0.2, green: 0.4, blue: 0.75))
                        .scaleEffect(pulse ? 1.15 : 0.88)
                    Text("Karıştırılıyor...")
                        .font(.headline.bold())
                        .foregroundColor(Color(red: 0.2, green: 0.4, blue: 0.75))
                }
            )
            .shadow(color: .white.opacity(0.7), radius: 20)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
    }
}

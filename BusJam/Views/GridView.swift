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
                            if let tile = game.tile(atRow: row, col: col) {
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
        }
    }
}

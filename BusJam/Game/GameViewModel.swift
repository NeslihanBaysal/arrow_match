import Foundation
import Combine

/// A tile that just left the grid, still rendered mid-flight while it slides off in its
/// arrow direction so the removal doesn't read as an instant vanish.
struct ExitingTile: Identifiable {
    let id = UUID()
    let tile: CarTile
    let row: Int
    let col: Int
}

/// Full board state captured right before a tap, so undo can restore it exactly —
/// including any bus boarding that tap triggered — rather than just moving one tile back.
private struct UndoSnapshot {
    let grid: [CarTile?]
    let bay: [CarTile?]
    let busQueue: [Bus]
    let remainingOnGrid: Int
    let movedTile: CarTile
}

@MainActor
final class GameViewModel: ObservableObject {
    @Published private(set) var levelNumber: Int
    @Published private(set) var difficulty: LevelDifficulty
    @Published private(set) var rows: Int
    @Published private(set) var cols: Int
    @Published private(set) var grid: [CarTile?]
    @Published private(set) var bay: [CarTile?]
    @Published private(set) var busQueue: [Bus]
    @Published private(set) var remainingOnGrid: Int = 0
    @Published private(set) var isWon = false
    @Published private(set) var isLost = false
    @Published private(set) var unlockedBaySlots: Int
    @Published private(set) var exitingTiles: [ExitingTile] = []
    @Published private(set) var returningTiles: [ExitingTile] = []
    @Published var lastBlockedTileID: UUID?
    @Published private(set) var goldBalance: Int = WalletStore.load()
    @Published private(set) var isShuffling = false
    @Published private(set) var justUnlockedTheme: LevelTheme?

    static let exitAnimationDuration: TimeInterval = 0.28
    static let levelCompletionReward = 10
    static let shuffleGoldCost = 15
    static let undoGoldCost = 10
    static let unlockBayGoldCost = 15
    static let shuffleAnimationDuration: TimeInterval = 3.0

    static let defaultUnlockedBaySlots = 3

    private let baySize: Int
    private var undoSnapshot: UndoSnapshot?

    init(levelNumber: Int = 1) {
        let level = LevelGenerator.generate(level: levelNumber)
        self.levelNumber = level.number
        self.difficulty = level.difficulty
        self.rows = level.rows
        self.cols = level.cols
        self.baySize = level.baySize
        self.busQueue = level.buses
        self.bay = Array(repeating: nil, count: level.baySize)
        self.unlockedBaySlots = min(Self.defaultUnlockedBaySlots, level.baySize)
        var g = [CarTile?](repeating: nil, count: level.rows * level.cols)
        for tile in level.tiles {
            g[tile.row * level.cols + tile.col] = tile
        }
        self.grid = g
        self.remainingOnGrid = level.tiles.count
        LevelProgressStore.recordReached(level.number)
        announceThemeIfNeeded(for: level.number)
    }

    func restart() {
        loadLevel(levelNumber)
    }

    func dismissThemeUnlock() {
        justUnlockedTheme = nil
    }

    func nextLevel() {
        loadLevel(min(levelNumber + 1, LevelGenerator.totalLevels))
    }

    private func loadLevel(_ number: Int) {
        let level = LevelGenerator.generate(level: number)
        levelNumber = level.number
        difficulty = level.difficulty
        rows = level.rows
        cols = level.cols
        busQueue = level.buses
        bay = Array(repeating: nil, count: level.baySize)
        unlockedBaySlots = min(Self.defaultUnlockedBaySlots, level.baySize)
        var g = [CarTile?](repeating: nil, count: level.rows * level.cols)
        for tile in level.tiles {
            g[tile.row * level.cols + tile.col] = tile
        }
        grid = g
        remainingOnGrid = level.tiles.count
        LevelProgressStore.recordReached(level.number)
        announceThemeIfNeeded(for: level.number)
        isWon = false
        isLost = false
        undoSnapshot = nil
        exitingTiles = []
        returningTiles = []
    }

    /// Flags a full-screen announcement the first time the player reaches a level whose
    /// themed group hasn't been shown off yet — replaying earlier levels in that group
    /// afterwards stays silent.
    private func announceThemeIfNeeded(for level: Int) {
        let groupIndex = (max(level, 1) - 1) / LevelTheme.groupSize
        guard groupIndex > ThemeUnlockStore.highestAnnounced() else { return }
        ThemeUnlockStore.recordAnnounced(groupIndex)
        justUnlockedTheme = LevelTheme.theme(for: level)
    }

    func tile(atRow row: Int, col: Int) -> CarTile? {
        grid[row * cols + col]
    }

    func exitingTile(atRow row: Int, col: Int) -> ExitingTile? {
        exitingTiles.first { $0.row == row && $0.col == col }
    }

    func returningTile(atRow row: Int, col: Int) -> ExitingTile? {
        returningTiles.first { $0.row == row && $0.col == col }
    }

    func canMove(_ tile: CarTile) -> Bool {
        pathIsClear(for: tile)
    }

    func creditGold(_ amount: Int) {
        goldBalance += amount
        WalletStore.save(goldBalance)
    }

    /// Returns false without deducting anything if the balance is too low.
    @discardableResult
    func spendGold(_ amount: Int) -> Bool {
        guard goldBalance >= amount else { return false }
        goldBalance -= amount
        WalletStore.save(goldBalance)
        return true
    }

    func tap(_ tile: CarTile) {
        guard !isWon, !isLost else { return }
        guard pathIsClear(for: tile) else {
            lastBlockedTileID = tile.id
            return
        }
        guard let emptySlot = bay.indices.first(where: { $0 < unlockedBaySlots && bay[$0] == nil }) else {
            lastBlockedTileID = tile.id
            return
        }

        undoSnapshot = UndoSnapshot(
            grid: grid, bay: bay, busQueue: busQueue, remainingOnGrid: remainingOnGrid, movedTile: tile
        )

        grid[tile.row * cols + tile.col] = nil
        bay[emptySlot] = tile
        remainingOnGrid -= 1

        let exiting = ExitingTile(tile: tile, row: tile.row, col: tile.col)
        exitingTiles.append(exiting)
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.exitAnimationDuration) { [weak self] in
            self?.exitingTiles.removeAll { $0.id == exiting.id }
        }

        // Removing a tile can newly line up two previously-unrelated tiles into a facing
        // pair (or a longer loop) with nothing left between them to block one another.
        resolveGridDeadlocks()
        resolveBoarding()
        evaluateEndState()
    }

    /// One free undo: restores the exact board/bay/bus state from right before the last tap
    /// — including reversing any boarding that tap triggered — then flies the tile back
    /// through the air into its original grid cell.
    func undoLastMove() {
        guard !isWon, !isLost, let snapshot = undoSnapshot else { return }
        let tile = snapshot.movedTile

        grid = snapshot.grid
        bay = snapshot.bay
        busQueue = snapshot.busQueue
        remainingOnGrid = snapshot.remainingOnGrid
        undoSnapshot = nil
        isLost = false

        let returning = ExitingTile(tile: tile, row: tile.row, col: tile.col)
        returningTiles.append(returning)
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.exitAnimationDuration) { [weak self] in
            self?.returningTiles.removeAll { $0.id == returning.id }
        }
    }

    /// Covers the board, reshuffles once fully hidden, then uncovers to reveal the new
    /// layout — so the player sees a deliberate "shuffling" moment rather than an instant swap.
    func shuffleGridAnimated() {
        guard !isWon, !isLost, !isShuffling else { return }
        isShuffling = true
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.shuffleAnimationDuration / 2) { [weak self] in
            self?.shuffleGrid()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.shuffleAnimationDuration) { [weak self] in
            self?.isShuffling = false
        }
    }

    func shuffleGrid() {
        guard !isWon, !isLost else { return }
        var remaining: [CarTile] = grid.compactMap { $0 }
        var positions: [(Int, Int)] = []
        for r in 0..<rows {
            for c in 0..<cols where grid[r * cols + c] != nil {
                positions.append((r, c))
            }
        }
        remaining.shuffle()
        var newGrid = [CarTile?](repeating: nil, count: rows * cols)
        for (index, pos) in positions.enumerated() {
            var moved = remaining[index]
            moved.row = pos.0
            moved.col = pos.1
            newGrid[pos.0 * cols + pos.1] = moved
        }
        grid = newGrid
        resolveGridDeadlocks()
        evaluateEndState()
    }

    /// Re-checks the current grid for tiles that now permanently block one another (e.g. two
    /// tiles left facing each other once the tiles between them are gone) and redirects just
    /// enough of them to keep the board solvable.
    private func resolveGridDeadlocks() {
        var liveTiles = grid.compactMap { $0 }
        guard liveTiles.count > 1 else { return }
        DeadlockResolver.resolve(tiles: &liveTiles, rows: rows, cols: cols)
        for tile in liveTiles {
            grid[tile.row * cols + tile.col] = tile
        }
    }

    /// Unlocks one additional bay slot for the current level. Gated by gold/ad choice in GameView.
    func unlockNextBaySlot() {
        guard !isWon, !isLost, unlockedBaySlots < baySize else { return }
        unlockedBaySlots += 1
        evaluateEndState()
    }

    private func pathIsClear(for tile: CarTile) -> Bool {
        var r = tile.row + tile.direction.rowDelta
        var c = tile.col + tile.direction.colDelta
        while r >= 0, r < rows, c >= 0, c < cols {
            if grid[r * cols + c] != nil { return false }
            r += tile.direction.rowDelta
            c += tile.direction.colDelta
        }
        return true
    }

    private func resolveBoarding() {
        var changed = true
        while changed {
            changed = false
            guard let frontBus = busQueue.first else { break }
            let matchingIndices = bay.indices.filter { bay[$0]?.color == frontBus.color }
            guard !matchingIndices.isEmpty else { break }
            let need = frontBus.remaining
            let takeCount = min(need, matchingIndices.count)
            guard takeCount > 0 else { break }
            for index in matchingIndices.prefix(takeCount) {
                bay[index] = nil
            }
            busQueue[0].filled += takeCount
            changed = true
            if busQueue[0].isFull {
                busQueue.removeFirst()
            }
        }
    }

    private func evaluateEndState() {
        if remainingOnGrid == 0 && bay.allSatisfy({ $0 == nil }) {
            isWon = true
            return
        }
        let unlockedBayFull = bay.prefix(unlockedBaySlots).allSatisfy { $0 != nil }
        if unlockedBayFull && remainingOnGrid > 0 {
            isLost = true
        }
    }
}

import Foundation
import Combine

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
    @Published var lastBlockedTileID: UUID?

    static let defaultUnlockedBaySlots = 3

    private let baySize: Int
    private var lastMovedTile: CarTile?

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
    }

    func restart() {
        loadLevel(levelNumber)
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
        isWon = false
        isLost = false
        lastMovedTile = nil
    }

    func tile(atRow row: Int, col: Int) -> CarTile? {
        grid[row * cols + col]
    }

    func canMove(_ tile: CarTile) -> Bool {
        pathIsClear(for: tile)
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
        grid[tile.row * cols + tile.col] = nil
        bay[emptySlot] = tile
        remainingOnGrid -= 1
        lastMovedTile = tile

        resolveBoarding()
        evaluateEndState()
    }

    /// One free undo: pulls the most recently placed bay tile back onto the grid.
    func undoLastMove() {
        guard !isWon, !isLost, let last = lastMovedTile else { return }
        guard let bayIndex = bay.firstIndex(where: { $0?.id == last.id }) else { return }
        guard grid[last.row * cols + last.col] == nil else { return }
        bay[bayIndex] = nil
        grid[last.row * cols + last.col] = last
        remainingOnGrid += 1
        lastMovedTile = nil
        isLost = false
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
        evaluateEndState()
    }

    /// Unlocks one additional bay slot for the current level. Costs one rewarded ad view.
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

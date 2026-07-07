import Foundation

enum LevelGenerator {
    static let busCapacity = 3
    static let baySize = 5
    static let totalLevels = 1000

    /// Levels repeat a 10-level difficulty pattern: 5 easy, 3 medium, 2 hard.
    static func difficulty(for number: Int) -> LevelDifficulty {
        switch (number - 1) % 10 {
        case 0...4: return .easy
        case 5...7: return .medium
        default: return .hard
        }
    }

    static func generate(level number: Int) -> Level {
        let number = min(max(number, 1), totalLevels)
        let difficulty = difficulty(for: number)

        let rows: Int
        let cols: Int
        let colorCount: Int

        if number <= 3 {
            // Tiny, quick-to-clear boards to ease the player in: 3x3, 4x4, 5x5.
            let size = number + 2
            rows = size
            cols = size
            colorCount = 3
        } else {
            // Overall progression ramps up to the hardest grid/color settings by level 150,
            // then holds there; difficulty tier nudges each level a bit easier or harder.
            let progress = min(Double(number - 1) / 150.0, 1.0)
            let baseRows = 5 + Int((progress * 4).rounded())
            let baseCols = 6 + Int((progress * 3).rounded())
            let baseColorCount = 3 + Int((progress * 4).rounded())

            switch difficulty {
            case .easy:
                rows = max(5, baseRows - 1)
                cols = max(6, baseCols - 1)
                colorCount = max(3, baseColorCount - 1)
            case .medium:
                rows = baseRows
                cols = baseCols
                colorCount = baseColorCount
            case .hard:
                rows = min(9, baseRows + 1)
                cols = min(9, baseCols + 1)
                colorCount = min(CarColor.allCases.count, baseColorCount + 1)
            }
        }
        let colors = CarColor.palette(count: colorCount)

        let totalCells = rows * cols
        let groupsPerColor = max(1, totalCells / (colors.count * busCapacity))
        var colorPool: [CarColor] = []
        for color in colors {
            for _ in 0..<groupsPerColor {
                colorPool.append(contentsOf: Array(repeating: color, count: busCapacity))
            }
        }
        // Pad/trim so the pool exactly fills the grid, always in whole busCapacity groups.
        while colorPool.count + busCapacity <= totalCells {
            colorPool.append(contentsOf: Array(repeating: colors.randomElement()!, count: busCapacity))
        }
        colorPool.shuffle()
        let usedCells = colorPool.count

        var positions = Array(0..<totalCells)
        positions.shuffle()
        let filledPositions = Set(positions.prefix(usedCells))

        var tiles: [CarTile] = []
        var index = 0
        for cellIndex in 0..<totalCells {
            guard filledPositions.contains(cellIndex) else { continue }
            let row = cellIndex / cols
            let col = cellIndex % cols
            let direction = preferredDirection(row: row, col: col, rows: rows, cols: cols)
            tiles.append(CarTile(color: colorPool[index], direction: direction, row: row, col: col))
            index += 1
        }

        DeadlockResolver.resolve(tiles: &tiles, rows: rows, cols: cols)

        // Build the bus queue from the exact color counts placed on the grid, then shuffle.
        var busQueue: [Bus] = []
        for color in colors {
            let count = tiles.filter { $0.color == color }.count
            let busesForColor = count / busCapacity
            for _ in 0..<busesForColor {
                busQueue.append(Bus(color: color, capacity: busCapacity))
            }
        }
        busQueue.shuffle()

        return Level(number: number, difficulty: difficulty, rows: rows, cols: cols, baySize: baySize, busCapacity: busCapacity, tiles: tiles, buses: busQueue)
    }

    /// Bias the arrow toward the nearest edge so early moves are more often already clear.
    private static func preferredDirection(row: Int, col: Int, rows: Int, cols: Int) -> Direction {
        let distances: [(Direction, Int)] = [
            (.up, row),
            (.down, rows - 1 - row),
            (.left, col),
            (.right, cols - 1 - col)
        ]
        if Bool.random() {
            return Direction.allCases.randomElement()!
        }
        return distances.min(by: { $0.1 < $1.1 })!.0
    }
}

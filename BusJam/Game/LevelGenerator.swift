import Foundation

enum LevelGenerator {
    static let busCapacity = 3
    static let baySize = 5

    static func generate(level number: Int) -> Level {
        let rows = min(5 + (number - 1) / 3, 9)
        let cols = min(6 + (number - 1) / 4, 9)
        let colorCount = min(3 + (number - 1) / 2, CarColor.allCases.count)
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

        return Level(number: number, rows: rows, cols: cols, baySize: baySize, busCapacity: busCapacity, tiles: tiles, buses: busQueue)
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

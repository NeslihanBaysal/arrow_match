import Foundation

/// Random or player-driven tile removal can leave two or more tiles pointing head-to-tail
/// in a closed loop — e.g. two tiles facing each other, or four tiles pointing around a
/// square — where every tile in the loop is permanently blocked by the next and none of
/// them can ever move. This finds any such loop (by following each tile's "first tile
/// blocking its path") and redirects one tile per loop to break it.
///
/// Used both at level-generation time (on the full initial layout) and at runtime after
/// every grid mutation (tap/undo/shuffle), since removing tiles can newly line up two
/// previously-unrelated tiles into a facing pair.
enum DeadlockResolver {
    static func resolve(tiles: inout [CarTile], rows: Int, cols: Int) {
        guard tiles.count > 1 else { return }

        let maxAttempts = max(2000, tiles.count * tiles.count)
        for _ in 0..<maxAttempts {
            var positionToIndex: [Int: Int] = [:]
            for (i, tile) in tiles.enumerated() {
                positionToIndex[tile.row * cols + tile.col] = i
            }

            func nearestBlocker(_ index: Int) -> Int? {
                let tile = tiles[index]
                var row = tile.row + tile.direction.rowDelta
                var col = tile.col + tile.direction.colDelta
                while row >= 0, row < rows, col >= 0, col < cols {
                    if let blockerIndex = positionToIndex[row * cols + col] {
                        return blockerIndex
                    }
                    row += tile.direction.rowDelta
                    col += tile.direction.colDelta
                }
                return nil
            }

            var blocker: [Int: Int] = [:]
            for i in tiles.indices {
                if let b = nearestBlocker(i) {
                    blocker[i] = b
                }
            }

            guard let cycleStart = firstCycleNode(blocker: blocker, count: tiles.count) else {
                return
            }

            var cycleMembers = [cycleStart]
            var walker = blocker[cycleStart]!
            while walker != cycleStart {
                cycleMembers.append(walker)
                walker = blocker[walker]!
            }

            // Try every tile in the loop (not just the first one found) since a tile deep
            // inside a dense cluster may have no escape while another tile on the same
            // loop — e.g. one sitting against the board edge — breaks free immediately.
            var fixed = false
            for member in cycleMembers.shuffled() {
                let originalDirection = tiles[member].direction
                for candidate in Direction.allCases.shuffled() where candidate != originalDirection {
                    tiles[member].direction = candidate
                    var trialBlocker = blocker
                    trialBlocker[member] = nearestBlocker(member)
                    if !isOnCycle(member, blocker: trialBlocker, count: tiles.count) {
                        fixed = true
                        break
                    }
                }
                if fixed { break }
                tiles[member].direction = originalDirection
            }

            if !fixed {
                // In a very dense cluster every direction may re-form some loop through
                // this tile; nudge a random member to a random new direction anyway so
                // the board keeps changing shape (rather than oscillating between the
                // same two states) until a later pass finds a real escape.
                let member = cycleMembers.randomElement()!
                let alternatives = Direction.allCases.filter { $0 != tiles[member].direction }
                tiles[member].direction = alternatives.randomElement()!
            }
        }
    }

    /// Whether following blocker pointers from `start` eventually leads back to `start`.
    private static func isOnCycle(_ start: Int, blocker: [Int: Int], count: Int) -> Bool {
        var current = start
        for _ in 0..<count {
            guard let next = blocker[current] else { return false }
            if next == start { return true }
            current = next
        }
        return false
    }

    /// Follows each tile's blocker pointer (functional graph) and returns a tile that sits
    /// on a cycle, if any exists.
    private static func firstCycleNode(blocker: [Int: Int], count: Int) -> Int? {
        var visited = Set<Int>()
        for start in 0..<count {
            if visited.contains(start) { continue }
            var path: [Int] = []
            var pathSet = Set<Int>()
            var current = start
            while !visited.contains(current) {
                if pathSet.contains(current) {
                    return current
                }
                path.append(current)
                pathSet.insert(current)
                guard let next = blocker[current] else { break }
                current = next
            }
            visited.formUnion(path)
        }
        return nil
    }
}

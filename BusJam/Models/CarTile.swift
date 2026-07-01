import Foundation

struct CarTile: Identifiable, Codable, Equatable {
    let id: UUID
    var color: CarColor
    var direction: Direction
    var row: Int
    var col: Int

    init(id: UUID = UUID(), color: CarColor, direction: Direction, row: Int, col: Int) {
        self.id = id
        self.color = color
        self.direction = direction
        self.row = row
        self.col = col
    }
}

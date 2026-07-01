import Foundation

struct Level {
    let number: Int
    let rows: Int
    let cols: Int
    let baySize: Int
    let busCapacity: Int
    var tiles: [CarTile]
    var buses: [Bus]
}

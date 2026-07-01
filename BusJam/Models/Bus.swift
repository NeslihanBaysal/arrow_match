import Foundation

struct Bus: Identifiable, Codable, Equatable {
    let id: UUID
    let color: CarColor
    let capacity: Int
    var filled: Int

    init(id: UUID = UUID(), color: CarColor, capacity: Int, filled: Int = 0) {
        self.id = id
        self.color = color
        self.capacity = capacity
        self.filled = filled
    }

    var isFull: Bool { filled >= capacity }
    var remaining: Int { capacity - filled }
}

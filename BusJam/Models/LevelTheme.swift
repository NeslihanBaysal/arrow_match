import Foundation

/// Every 5 levels form a themed group (animals, city, fruit, ...) shown as a small icon
/// track in the top bar — purely cosmetic, meant to give the level count visual variety
/// and a sense of progress toward the next themed set.
struct LevelTheme {
    let name: String
    let icons: [String]

    static let groupSize = 5

    static let all: [LevelTheme] = [
        LevelTheme(name: "Hayvanlar", icons: ["🐶", "🐱", "🐰", "🦁", "🐻"]),
        LevelTheme(name: "Şehir", icons: ["🚌", "🚗", "🏢", "🚦", "🏗️"]),
        LevelTheme(name: "Meyveler", icons: ["🍎", "🍌", "🍇", "🍓", "🍊"]),
        LevelTheme(name: "Uzay", icons: ["🚀", "🛰️", "🌙", "⭐️", "🪐"]),
        LevelTheme(name: "Deniz", icons: ["🐠", "🐙", "🦈", "🐳", "⚓️"]),
        LevelTheme(name: "Tatlılar", icons: ["🍰", "🍭", "🍩", "🧁", "🍫"]),
    ]

    static func theme(for level: Int) -> LevelTheme {
        let groupIndex = (max(level, 1) - 1) / groupSize
        return all[groupIndex % all.count]
    }

    static func position(for level: Int) -> Int {
        (max(level, 1) - 1) % groupSize
    }
}

import Foundation

enum LevelProgressStore {
    private static let key = "arrowmatch.currentLevel"

    static func load() -> Int {
        let saved = UserDefaults.standard.integer(forKey: key)
        return saved > 0 ? saved : 1
    }

    static func save(_ level: Int) {
        UserDefaults.standard.set(level, forKey: key)
    }
}

import Foundation

enum LevelProgressStore {
    private static let key = "arrowmatch.currentLevel"

    /// The furthest level the player has unlocked (never decreases).
    static func load() -> Int {
        let saved = UserDefaults.standard.integer(forKey: key)
        return saved > 0 ? saved : 1
    }

    /// Call whenever a level is opened. Replaying an already-unlocked level never regresses progress.
    static func recordReached(_ level: Int) {
        if level > load() {
            UserDefaults.standard.set(level, forKey: key)
        }
    }
}

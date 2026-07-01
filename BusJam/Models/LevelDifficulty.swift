import Foundation

enum LevelDifficulty {
    case easy, medium, hard

    var badgeText: String? {
        self == .hard ? "HARD" : nil
    }
}

import Foundation

/// Tracks which themed level group the player has already been shown the "new theme
/// unlocked" announcement for, so replaying an already-seen level never repeats it.
enum ThemeUnlockStore {
    private static let key = "arrowmatch.highestAnnouncedThemeGroup"

    /// Group 0 (the starting theme) never needs an announcement, so the default of 0
    /// already reads as "seen".
    static func highestAnnounced() -> Int {
        UserDefaults.standard.integer(forKey: key)
    }

    static func recordAnnounced(_ groupIndex: Int) {
        if groupIndex > highestAnnounced() {
            UserDefaults.standard.set(groupIndex, forKey: key)
        }
    }
}

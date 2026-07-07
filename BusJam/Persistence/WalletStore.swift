import Foundation

enum WalletStore {
    private static let key = "arrowmatch.goldBalance"

    /// The player's persisted gold balance.
    static func load() -> Int {
        UserDefaults.standard.integer(forKey: key)
    }

    static func save(_ amount: Int) {
        UserDefaults.standard.set(amount, forKey: key)
    }
}

import Foundation

/// Tracks whether the first-run tutorial has already been shown, so it only ever
/// appears once — skipping it or finishing it both count as "seen".
enum OnboardingStore {
    private static let key = "arrowmatch.hasCompletedOnboarding"

    static func hasCompleted() -> Bool {
        UserDefaults.standard.bool(forKey: key)
    }

    static func markCompleted() {
        UserDefaults.standard.set(true, forKey: key)
    }
}

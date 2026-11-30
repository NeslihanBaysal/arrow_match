import Foundation

enum AdUnitIDs {
    static let rewarded = value(for: "GADRewardedAdUnitID")
    static let banner = value(for: "GADBannerAdUnitID")

    private static func value(for key: String) -> String {
        guard let id = Bundle.main.object(forInfoDictionaryKey: key) as? String,
              id.hasPrefix("ca-app-pub-") else {
            assertionFailure("\(key) is missing. Copy Config/Secrets.example.xcconfig to Config/Secrets.xcconfig.")
            return ""
        }
        return id
    }
}

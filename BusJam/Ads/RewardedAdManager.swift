import Foundation
import UIKit
import GoogleMobileAds

/// Wraps a Google AdMob rewarded video ad.
@MainActor
final class RewardedAdManager: NSObject, ObservableObject {
    @Published private(set) var isLoading = false
    @Published private(set) var isReady = false

    private let adUnitID = AdUnitIDs.rewarded
    private var rewardedAd: GADRewardedAd?
    private var onReward: (() -> Void)?

    func preload() {
        guard rewardedAd == nil, !isLoading else { return }
        isLoading = true
        GADRewardedAd.load(withAdUnitID: adUnitID, request: GADRequest()) { [weak self] ad, error in
            guard let self else { return }
            self.isLoading = false
            if let error {
                print("Rewarded ad failed to load: \(error.localizedDescription)")
                return
            }
            self.rewardedAd = ad
            self.rewardedAd?.fullScreenContentDelegate = self
            self.isReady = true
        }
    }

    func show(onReward: @escaping () -> Void) {
        guard let rewardedAd, let root = Self.topViewController() else {
            preload()
            return
        }
        self.onReward = onReward
        rewardedAd.present(fromRootViewController: root) { [weak self] in
            self?.onReward?()
            self?.onReward = nil
        }
    }

    private static func topViewController() -> UIViewController? {
        guard let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
              let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
            return nil
        }
        var top = root
        while let presented = top.presentedViewController {
            top = presented
        }
        return top
    }
}

extension RewardedAdManager: GADFullScreenContentDelegate {
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        rewardedAd = nil
        isReady = false
        preload()
    }

    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        rewardedAd = nil
        isReady = false
        onReward = nil
        preload()
    }
}

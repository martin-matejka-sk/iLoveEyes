import StoreKit
import SwiftUI
import UIKit

/// Presents an in-app native App Store product sheet (`SKStoreProductViewController`)
/// with an anonymous Apple Campaign Token — keeping App Privacy strictly "Data Not Collected".
public struct StoreProductSheet: UIViewControllerRepresentable {
    public static let iLoveReadAppID: Int = 6846890315
    public static let iLoveReadURL = URL(string: "https://apps.apple.com/app/id6846890315")!

    public let appID: Int
    public let campaignToken: String
    @Environment(\.dismiss) private var dismiss

    public init(appID: Int = StoreProductSheet.iLoveReadAppID, campaignToken: String = "ilovereset") {
        self.appID = appID
        self.campaignToken = campaignToken
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator(dismiss: dismiss)
    }

    public func makeUIViewController(context: Context) -> SKStoreProductViewController {
        let controller = SKStoreProductViewController()
        let coordinator = context.coordinator
        controller.delegate = coordinator

        let params: [String: Any] = [
            SKStoreProductParameterITunesItemIdentifier: NSNumber(value: appID),
            SKStoreProductParameterCampaignToken: campaignToken
        ]
        let targetAppID = appID
        controller.loadProduct(withParameters: params) { loaded, _ in
            if !loaded {
                Task { @MainActor in
                    coordinator.dismissSheet()
                    if let fallback = URL(string: "https://apps.apple.com/app/id\(targetAppID)") {
                        await UIApplication.shared.open(fallback)
                    }
                }
            }
        }
        return controller
    }

    public func updateUIViewController(_ uiViewController: SKStoreProductViewController, context: Context) {}

    @MainActor
    public final class Coordinator: NSObject, SKStoreProductViewControllerDelegate {
        private let dismiss: DismissAction

        init(dismiss: DismissAction) {
            self.dismiss = dismiss
        }

        func dismissSheet() {
            dismiss()
        }

        nonisolated public func productViewControllerDidFinish(_ viewController: SKStoreProductViewController) {
            Task { @MainActor in
                self.dismiss()
            }
        }
    }
}

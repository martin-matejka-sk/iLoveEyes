import SwiftUI
import UIKit

/// Subtle, native cross-promotion card for the developer's companion reader (`iLoveRead`).
/// Uses elevated surface contrast + teal hairline border so it stands out cleanly above primary CTAs,
/// and automatically loads the `iLoveReadIcon` asset when present in Assets.xcassets.
public struct ILoveReadPromoCard: View {
    public let language: AppLanguage
    public let compact: Bool

    @State private var showingStoreSheet = false

    public init(language: AppLanguage, compact: Bool = false) {
        self.language = language
        self.compact = compact
    }

    public var body: some View {
        Button {
            showingStoreSheet = true
        } label: {
            HStack(spacing: 14) {
                appIconView

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("iLoveRead")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.textPrimary)

                        Text(L10n.t(.promoMoreFromDev, lang: language))
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(Theme.accent)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Theme.accent.opacity(0.18), in: Capsule())
                    }

                    Text(L10n.t(.promoILoveReadBody, lang: language))
                        .font(.caption)
                        .foregroundStyle(Theme.textPrimary.opacity(0.84))
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                        .minimumScaleFactor(0.9)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 4)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.accent)
            }
            .padding(compact ? 13 : 15)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Theme.accent.opacity(0.42), lineWidth: 1.2)
            )
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showingStoreSheet) {
            StoreProductSheet(appID: StoreProductSheet.iLoveReadAppID, campaignToken: "ilovereset")
                .ignoresSafeArea()
        }
    }

    @ViewBuilder
    private var appIconView: some View {
        let size: CGFloat = compact ? 44 : 50
        if let uiImage = UIImage(named: "iLoveReadIcon") {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        } else {
            ZStack {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(Theme.accent.opacity(0.18))
                    .frame(width: size, height: size)
                Image(systemName: "book.pages.fill")
                    .font(compact ? .body : .title3)
                    .foregroundStyle(Theme.accent)
            }
        }
    }
}
